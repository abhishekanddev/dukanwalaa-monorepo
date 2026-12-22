package controller

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"math"
	"strconv"
	"strings"
	"time"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5"
	"github.com/jung-kurt/gofpdf"
)

// UpdateCustomerOrderInfo increments order_count and updates last_order_date on customer
func UpdateCustomerOrderInfo(customerID string, c *fiber.Ctx) error {
	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error updating customer info", nil, fiber.StatusInternalServerError)
	}

	_, err := pool.Exec(c.Context(),
		`UPDATE customers SET order_count = order_count + 1, last_order_date = $1 WHERE id = $2`,
		time.Now().UnixMilli(), customerID,
	)
	if err != nil {
		logger.LogError("Error updating customer order info", err)
		return utils.SendResponse(c, false, "Error updating customer info", nil, fiber.StatusInternalServerError)
	}
	return nil
}

// CreateOrder handles the creation of a new order
func CreateOrder(c *fiber.Ctx) error {
	creatorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Customer ID not found", err)
	}

	var order models.Order
	if err := c.BodyParser(&order); err != nil {
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	vendor, _ := getVendorByID(order.VendorID)
	if vendor.Status != "ACTIVE" {
		return utils.SendResponse(c, false, fmt.Sprintf("Order cannot be placed as '%s' is currently inactive.", vendor.BusinessName), nil, fiber.StatusBadRequest)
	}

	currentTime := time.Now().UnixMilli()
	order.ID = initializers.NewID()
	order.CreatedAt = currentTime
	order.UpdatedAt = currentTime

	var subTotal float64
	for _, p := range order.Products {
		subTotal += p.DiscountPrice * float64(p.Quantity)
	}
	order.SubTotal = subTotal

	var discountAmount float64
	if order.Coupon.ID != "" {
		order.Coupon, err = service.GetCouponByIDAndVendorID(order.Coupon.ID, order.VendorID)
		if err != nil {
			return utils.SendResponse(c, false, "Invalid coupon applied", nil, fiber.StatusBadRequest)
		}

		if couponValidation := validateCoupon(c, order.Coupon, order.CustomerID, subTotal); couponValidation != nil {
			return utils.SendResponse(c, false, couponValidation.Error(), nil, fiber.StatusBadRequest)
		}

		switch order.Coupon.DiscountType {
		case "percentage":
			calculatedDiscount := (subTotal * order.Coupon.DiscountValue) / 100
			if calculatedDiscount > order.Coupon.MaxDiscount {
				discountAmount = order.Coupon.MaxDiscount
			} else {
				discountAmount = calculatedDiscount
			}
		case "fixed":
			discountAmount = order.Coupon.DiscountValue
		case "free_product":
			freeProductNote := fmt.Sprintf("Free Product Applied: %s", order.Coupon.RewardProductName)
			order.Notes += "\n" + freeProductNote
			discountAmount = 0
		default:
			return utils.SendResponse(c, false, "Invalid coupon type", nil, fiber.StatusBadRequest)
		}
		order.Coupon.DiscountAmount = discountAmount
	}

	order.TotalAmount = (order.SubTotal - discountAmount) + order.DeliveryCharge

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error creating order", nil, fiber.StatusBadRequest)
	}

	_, err = pool.Exec(c.Context(),
		`INSERT INTO orders (
			id, customer_id, vendor_id, coupon, products, sub_total, delivery_charge, discount, total_amount,
			payment_mode, razorpay_order_id, created_at, order_status, address, name, mobile, expected_delivery_date,
			delivery_date, notes, updated_at, platform_fee, reason, latitude, longitude, order_history,
			payment_status, payment_id, payment_status_message
		) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22,$23,$24,$25,$26,$27,$28)`,
		order.ID, order.CustomerID, order.VendorID,
		db.MarshalJSON(order.Coupon, "{}"), db.MarshalJSON(order.Products, "[]"),
		order.SubTotal, order.DeliveryCharge, order.Discount, order.TotalAmount,
		order.PaymentMode, order.RazorpayOrderID, order.CreatedAt, order.OrderStatus, order.Address, order.Name, order.Mobile,
		order.ExpectedDeliveryDate, order.DeliveryDate, order.Notes, order.UpdatedAt, order.PlatformFee, order.Reason,
		order.Latitude, order.Longitude, db.MarshalJSON(order.OrderHistory, "[]"),
		order.PaymentStatus, order.PaymentID, order.PaymentStatusMessage,
	)
	if err != nil {
		logger.LogError("Error creating order", err)
		return utils.SendResponse(c, false, "Error creating order", nil, fiber.StatusBadRequest)
	}

	if err := UpdateCustomerOrderInfo(order.CustomerID, c); err != nil {
		return err
	}

	notifyVendorOnOrder(order, utils.OrderCreatedTitle, utils.OrderCreatedBody(order.Name, strconv.FormatFloat(order.TotalAmount, 'f', -1, 64)))
	notifyAdminOnOrder(order, utils.OrderCreatedTitle, utils.OrderCreatedBody(order.Name, strconv.FormatFloat(order.TotalAmount, 'f', -1, 64)))

	if err := CreateOrderHistory(c.Context(), order, creatorId); err != nil {
		logger.LogError("Error creating order history", err)
	}

	if order.Coupon.ID != "" {
		_ = service.AddCouponUsage(c.Context(), order.Coupon.ID, order.CustomerID)
	}

	return utils.SendResponse(c, true, "Order created successfully", order, fiber.StatusCreated)
}

// GetOrderDetail retrieves the details of a single order
func GetOrderDetail(c *fiber.Ctx) error {
	orderId := c.Params("orderId")
	if orderId == "" {
		return utils.SendResponse(c, false, "Order ID is required", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}

	order, err := db.ScanOrder(pool.QueryRow(c.Context(), `SELECT `+db.OrderColumns+` FROM orders WHERE id = $1`, orderId))
	if errors.Is(err, pgx.ErrNoRows) {
		return utils.SendResponse(c, false, "Order not found", nil, fiber.StatusNotFound)
	}
	if err != nil {
		logger.LogError("Error fetching order", err)
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Order details fetched successfully", order, fiber.StatusOK)
}

var validOrderTransitions = map[string][]string{
	"AWAITING_CONFIRMATION": {"IN_PROGRESS", "REJECTED"},
	"IN_PROGRESS":           {"OUT_FOR_DELIVERY", "CANCELLED", "COMPLETED"},
	"OUT_FOR_DELIVERY":      {"COMPLETED"},
	"COMPLETED":             {},
	"CANCELLED":             {},
	"REJECTED":              {},
}

func isTransitionAllowed(currentStatus, nextStatus string) (bool, bool) {
	allowed, exists := validOrderTransitions[currentStatus]
	if !exists {
		return false, false
	}
	for _, s := range allowed {
		if s == nextStatus {
			return true, true
		}
	}
	return true, false
}

func orderShortID(id string) string {
	if len(id) >= 8 {
		return id[:8]
	}
	return id
}

// UpdateOrderStatusByVendor updates the status of an order
func UpdateOrderStatusByVendor(c *fiber.Ctx) error {
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		return utils.SendResponse(c, false, "Unable to find vendor ID", nil, fiber.StatusBadRequest)
	}

	var updateData struct {
		OrderID string `json:"orderId"`
		Status  string `json:"orderStatus"`
		Reason  string `json:"reason,omitempty"`
	}
	if err := c.BodyParser(&updateData); err != nil {
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}

	order, err := db.ScanOrder(pool.QueryRow(c.Context(), `SELECT `+db.OrderColumns+` FROM orders WHERE id = $1 AND vendor_id = $2`, updateData.OrderID, vendorId))
	if errors.Is(err, pgx.ErrNoRows) {
		return utils.SendResponse(c, false, "Order not found or not authorized", nil, fiber.StatusNotFound)
	}
	if err != nil {
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}

	exists, valid := isTransitionAllowed(order.OrderStatus, updateData.Status)
	if !exists {
		return utils.SendResponse(c, false, "Invalid current order status", nil, fiber.StatusBadRequest)
	}
	if !valid {
		return utils.SendResponse(c, false, fmt.Sprintf("Cannot transition from %s to %s", order.OrderStatus, updateData.Status), nil, fiber.StatusBadRequest)
	}
	if updateData.Status == "REJECTED" && updateData.Reason == "" {
		return utils.SendResponse(c, false, "Reason is required when rejecting an order", nil, fiber.StatusBadRequest)
	}

	if _, err := pool.Exec(c.Context(),
		`UPDATE orders SET order_status = $1, reason = $2, updated_at = $3 WHERE id = $4 AND vendor_id = $5`,
		updateData.Status, updateData.Reason, time.Now().UnixMilli(), updateData.OrderID, vendorId,
	); err != nil {
		return utils.SendResponse(c, false, "Error updating order status", nil, fiber.StatusInternalServerError)
	}

	order.OrderStatus = updateData.Status
	vendor, _ := utils.GetVendorByID(vendorId)
	var title, body string
	shortID := orderShortID(order.ID)
	amt := strconv.FormatFloat(order.TotalAmount, 'f', -1, 64)

	switch updateData.Status {
	case "REJECTED":
		title = utils.OrderRejectedTitle
		body = utils.OrderRejectedBody(order.Name, shortID, amt, vendor.BusinessName)
	case "IN_PROGRESS":
		if err := utils.AddCommission(order, vendor); err != nil {
			return utils.SendResponse(c, false, "Error updating vendor balance", nil, fiber.StatusInternalServerError)
		}
		title = utils.OrderAcceptedTitle
		body = utils.OrderAcceptedBody(order.Name, shortID, amt, vendor.BusinessName)
	case "OUT_FOR_DELIVERY":
		title = utils.OrderOutForDeliveryTitle
		body = utils.OrderOutForDeliveryBody(order.Name, shortID, amt, vendor.BusinessName)
	case "COMPLETED":
		title = utils.OrderCompletedTitle
		body = utils.OrderCompletedBody(order.Name, shortID, amt, vendor.BusinessName)
	case "CANCELLED":
		title = utils.OrderCancelledTitle
		body = utils.OrderCancelledByVendorBody(order.Name, shortID, amt, vendor.BusinessName)
	}
	notifyCustomerOnOrder(order, title, body)
	notifyAdminOnOrder(order, title, body)

	_ = CreateOrderHistory(c.Context(), order, vendorId)
	return utils.SendResponse(c, true, "Order status updated successfully", nil, fiber.StatusOK)
}

// UpdateOrderStatusByCustomer allows a customer to cancel an order
func UpdateOrderStatusByCustomer(c *fiber.Ctx) error {
	var updateData struct {
		OrderID  string `json:"orderId"`
		Status   string `json:"orderStatus"`
		VendorId string `json:"vendorId"`
		Reason   string `json:"reason"`
	}
	if err := c.BodyParser(&updateData); err != nil {
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}
	if updateData.Status != "CANCELLED" {
		return utils.SendResponse(c, false, "You are not allowed to "+updateData.Status+" this order", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error updating order status", nil, fiber.StatusInternalServerError)
	}

	query := `UPDATE orders SET order_status = $1, reason = $2, updated_at = $3 WHERE id = $4 RETURNING ` + db.OrderColumns
	order, err := db.ScanOrder(pool.QueryRow(c.Context(), query, updateData.Status, updateData.Reason, time.Now().UnixMilli(), updateData.OrderID))
	if err != nil {
		logger.LogError("Error updating order status", err)
		return utils.SendResponse(c, false, "Error updating order status", nil, fiber.StatusInternalServerError)
	}

	order.ID = updateData.OrderID
	if updateData.VendorId != "" {
		order.VendorID = updateData.VendorId
	}

	var title, body string
	if updateData.Status == "CANCELLED" {
		title = utils.OrderCancelledTitle
		body = utils.OrderCancelledByCustomerBody(order.Name, strconv.FormatFloat(order.TotalAmount, 'f', -1, 64))
	} else if updateData.Status == "AwAITING_CONFIRMATION" {
		title = utils.OrderCreatedTitle
		body = utils.OrderCreatedBody(order.Name, strconv.FormatFloat(order.TotalAmount, 'f', -1, 64))
	}
	notifyVendorOnOrder(order, title, body)
	_ = CreateOrderHistory(c.Context(), order, order.CustomerID)

	return utils.SendResponse(c, true, "Order status updated successfully", nil, fiber.StatusOK)
}

// GeneratePDFInvoice generates a PDF invoice for the given order ID
func GeneratePDFInvoice(c *fiber.Ctx) error {
	orderId := c.Params("orderId")
	if orderId == "" {
		return utils.SendResponse(c, false, "Order ID is required", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	order, err := db.ScanOrder(pool.QueryRow(c.Context(), `SELECT `+db.OrderColumns+` FROM orders WHERE id = $1`, orderId))
	if err != nil {
		return utils.SendResponse(c, false, "Order not found", nil, fiber.StatusNotFound)
	}

	customer, err := db.ScanCustomer(pool.QueryRow(c.Context(), `SELECT `+db.CustomerColumns+` FROM customers WHERE id = $1`, order.CustomerID))
	if err != nil {
		return utils.SendResponse(c, false, "Error fetching customer", nil, fiber.StatusInternalServerError)
	}

	vendor, _ := getVendorByID(order.VendorID)
	return utils.GenerateInvoice(c, order, customer, vendor)
}

// GeneratePDFReceipt generates a PDF Receipt for the given order ID
func GeneratePDFReceipt(c *fiber.Ctx) error {
	orderId := c.Params("orderId")
	if orderId == "" {
		return utils.SendResponse(c, false, "Order ID is required", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	order, err := db.ScanOrder(pool.QueryRow(c.Context(), `SELECT `+db.OrderColumns+` FROM orders WHERE id = $1`, orderId))
	if err != nil {
		return utils.SendResponse(c, false, "Order not found", nil, fiber.StatusNotFound)
	}

	vendor, _ := getVendorByID(order.VendorID)
	return GenerateReceipt(c, order, vendor)
}

// GenerateReceipt renders a thermal receipt PDF
func GenerateReceipt(c *fiber.Ctx, order models.Order, vendor models.Vendor) error {
	pdf := gofpdf.NewCustom(&gofpdf.InitType{
		UnitStr: "pt",
		Size:    gofpdf.SizeType{Wd: 165, Ht: 500},
	})
	pdf.SetMargins(5, 5, 5)
	pdf.AddPage()
	pdf.SetFont("Arial", "", 10)

	pdf.CellFormat(0, 14, vendor.Name, "", 1, "C", false, 0, "")
	pdf.CellFormat(0, 12, "Order ID: "+order.ID, "", 1, "L", false, 0, "")
	pdf.CellFormat(0, 12, "Customer: "+order.Name, "", 1, "L", false, 0, "")
	pdf.CellFormat(0, 12, "Date: "+time.UnixMilli(order.CreatedAt).Format("02-Jan-2006 15:04"), "", 1, "L", false, 0, "")
	pdf.Ln(4)

	pdf.CellFormat(80, 12, "Item", "1", 0, "L", false, 0, "")
	pdf.CellFormat(30, 12, "Qty", "1", 0, "C", false, 0, "")
	pdf.CellFormat(55, 12, "Total", "1", 1, "R", false, 0, "")

	for _, item := range order.Products {
		pdf.CellFormat(80, 12, item.Name, "1", 0, "L", false, 0, "")
		pdf.CellFormat(30, 12, fmt.Sprintf("%v", item.Quantity), "1", 0, "C", false, 0, "")
		pdf.CellFormat(55, 12, fmt.Sprintf("₹%.2f", item.DiscountPrice), "1", 1, "R", false, 0, "")
	}

	pdf.Ln(4)
	pdf.CellFormat(0, 14, fmt.Sprintf("Grand Total: ₹%.2f", order.TotalAmount), "", 1, "R", false, 0, "")

	var buf bytes.Buffer
	if err := pdf.Output(&buf); err != nil {
		return err
	}

	c.Set("Content-Type", "application/pdf")
	c.Set("Content-Disposition", "attachment; filename=receipt_"+order.ID+".pdf")
	return c.Send(buf.Bytes())
}

func notifyVendorOnOrder(order models.Order, title string, body string) {
	vendor, _ := utils.GetVendorByID(order.VendorID)
	notification := models.Notification{
		Title:       title,
		Body:        body,
		Token:       vendor.FcmToken,
		RecipientID: order.VendorID,
		CreatedAt:   utils.GetCurrentTimestamp(),
		UpdatedAt:   utils.GetCurrentTimestamp(),
		Data: map[string]string{
			"deepLink":     "dukanwalaa://app/order/" + order.ID,
			"click_action": "FLUTTER_NOTIFICATION_CLICK",
		},
	}
	if err := FCMService.SendNotification(notification); err != nil {
		logger.LogError("Failed to send notification", err)
	}
}

func notifyCustomerOnOrder(order models.Order, title string, body string) {
	customer, _ := utils.GetCustomerByID(order.CustomerID)
	notificationCustomer := models.Notification{
		Title:       title,
		Body:        body,
		Token:       customer.FcmToken,
		RecipientID: order.CustomerID,
		CreatedAt:   utils.GetCurrentTimestamp(),
		UpdatedAt:   utils.GetCurrentTimestamp(),
		Data: map[string]string{
			"deepLink":     "dukanwalaa://app/order/" + order.ID,
			"click_action": "FLUTTER_NOTIFICATION_CLICK",
		},
	}
	if err := FCMService.SendNotification(notificationCustomer); err != nil {
		logger.LogError("Failed to send notification", err)
	}
}

func notifyAdminOnOrder(order models.Order, title string, body string) {
	admins, err := utils.GetAllAdmins()
	if err != nil {
		logger.LogError("Error fetching admins", err)
		return
	}
	for _, admin := range admins {
		notificationAdmin := models.Notification{
			Title:       title,
			Body:        body,
			Token:       admin.FcmToken,
			RecipientID: admin.ID,
			CreatedAt:   utils.GetCurrentTimestamp(),
			UpdatedAt:   utils.GetCurrentTimestamp(),
			Data: map[string]string{
				"deepLink":     "dukanwalaa://app/order/" + order.ID,
				"click_action": "FLUTTER_NOTIFICATION_CLICK",
			},
		}
		if err := FCMService.SendNotification(notificationAdmin); err != nil {
			logger.LogError("Failed to send notification to admin", err)
		}
	}
}

func fetchOrderList(c *fiber.Ctx, ownerCol, ownerID, emptyMsg, successMsg string) error {
	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error counting order", nil, fiber.StatusInternalServerError)
	}

	page := c.QueryInt("page", 1)
	limit := c.QueryInt("limit", 10)
	sortBy := c.Query("sortBy", "createdAt")
	sortOrder := c.Query("order", c.Query("sortOrder", "desc"))
	search := c.Query("search", "")
	orderStatus := c.Query("orderStatus", "")

	if page < 1 {
		return utils.SendResponse(c, false, "Page number must be greater than 0", nil, fiber.StatusBadRequest)
	}
	if limit < 1 || limit > 100 {
		return utils.SendResponse(c, false, "Limit must be between 1 and 100", nil, fiber.StatusBadRequest)
	}

	conditions := []string{ownerCol + " = $1"}
	args := []interface{}{ownerID}
	argIdx := 2

	if orderStatus != "" {
		statuses := utils.SplitAndTrim(orderStatus, ",")
		if len(statuses) > 0 {
			conditions = append(conditions, fmt.Sprintf("order_status = ANY($%d)", argIdx))
			args = append(args, statuses)
			argIdx++
		}
	}
	if search != "" {
		conditions = append(conditions, fmt.Sprintf("name ILIKE $%d", argIdx))
		args = append(args, "%"+search+"%")
		argIdx++
	}

	whereClause := " WHERE " + strings.Join(conditions, " AND ")

	sortColumnMap := map[string]string{
		"createdAt": "created_at",
		"name":      "name",
		"updatedAt": "updated_at",
	}
	sortCol, ok := sortColumnMap[sortBy]
	if !ok {
		sortBy = "createdAt"
		sortCol = "created_at"
	}
	dir := "ASC"
	if strings.ToLower(sortOrder) == "desc" {
		dir = "DESC"
	}

	var totalCount int64
	if err := pool.QueryRow(c.Context(), `SELECT COUNT(*) FROM orders`+whereClause, args...).Scan(&totalCount); err != nil {
		return utils.SendResponse(c, false, "Error counting order", nil, fiber.StatusInternalServerError)
	}

	offset := (page - 1) * limit
	dataQuery := fmt.Sprintf(
		`SELECT %s FROM orders%s ORDER BY %s %s LIMIT $%d OFFSET $%d`,
		db.OrderColumns, whereClause, sortCol, dir, argIdx, argIdx+1,
	)
	dataArgs := append(append([]interface{}{}, args...), limit, offset)

	rows, err := pool.Query(c.Context(), dataQuery, dataArgs...)
	if err != nil {
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	orders := []models.Order{}
	for rows.Next() {
		o, err := db.ScanOrder(rows)
		if err != nil {
			return utils.SendResponse(c, false, "Error processing order data", nil, fiber.StatusInternalServerError)
		}
		orders = append(orders, o)
	}

	totalPages := int(math.Ceil(float64(totalCount) / float64(limit)))
	response := fiber.Map{
		"metadata": fiber.Map{
			"currentPage":  page,
			"totalPages":   totalPages,
			"totalItems":   totalCount,
			"itemsPerPage": limit,
			"hasNextPage":  page < totalPages,
			"hasPrevPage":  page > 1,
		},
		"filters": fiber.Map{"search": search},
		"sorting": fiber.Map{"field": sortBy, "order": sortOrder},
		"data":    orders,
	}

	if len(orders) == 0 {
		return utils.SendResponse(c, true, emptyMsg, response, fiber.StatusOK)
	}
	return utils.SendResponse(c, true, successMsg, response, fiber.StatusOK)
}

func GetOrderListByCustomer(c *fiber.Ctx) error {
	customerId, err := utils.GetUserIdFromToken(c)
	if err != nil || customerId == "" {
		return utils.SendResponse(c, false, "Unable to find vendor ID", nil, fiber.StatusBadRequest)
	}
	return fetchOrderList(c, "customer_id", customerId, "No products found", "Products fetched successfully")
}

func GetOrderListByVendor(c *fiber.Ctx) error {
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil || vendorId == "" {
		return utils.SendResponse(c, false, "Vendor ID is required", nil, fiber.StatusBadRequest)
	}
	return fetchOrderList(c, "vendor_id", vendorId, "No orders found", "Order fetched successfully")
}

// Admin
func GetOrderListByAdmin(c *fiber.Ctx) error {
	page := c.QueryInt("page", 1)
	limit := c.QueryInt("limit", 10)
	sortBy := c.Query("sortBy", "createdAt")
	sortOrder := c.Query("sortOrder", "desc")
	orderStatus := c.Query("orderStatus", "")
	vendorId := c.Query("vendorId", "")
	customerId := c.Query("customerId", "")

	if page < 1 {
		return utils.SendResponse(c, false, "Page number must be greater than 0", nil, fiber.StatusBadRequest)
	}
	if limit < 1 || limit > 100 {
		return utils.SendResponse(c, false, "Limit must be between 1 and 100", nil, fiber.StatusBadRequest)
	}

	sortColumnMap := map[string]string{
		"createdAt":   "created_at",
		"updatedAt":   "updated_at",
		"orderStatus": "order_status",
		"totalAmount": "total_amount",
		"vendorId":    "vendor_id",
		"customerId":  "customer_id",
	}
	sortCol, valid := sortColumnMap[sortBy]
	if !valid {
		return utils.SendResponse(c, false, "Invalid sort field", nil, fiber.StatusBadRequest)
	}
	dir := "ASC"
	sortValue := 1
	if strings.ToLower(sortOrder) == "desc" {
		dir = "DESC"
		sortValue = -1
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error counting orders", nil, fiber.StatusInternalServerError)
	}

	var conditions []string
	var args []interface{}
	argIdx := 1

	if orderStatus != "" {
		statuses := utils.SplitAndTrim(orderStatus, ",")
		if len(statuses) > 0 {
			conditions = append(conditions, fmt.Sprintf("order_status = ANY($%d)", argIdx))
			args = append(args, statuses)
			argIdx++
		}
	}
	if vendorId != "" {
		conditions = append(conditions, fmt.Sprintf("vendor_id = $%d", argIdx))
		args = append(args, vendorId)
		argIdx++
	}
	if customerId != "" {
		conditions = append(conditions, fmt.Sprintf("customer_id = $%d", argIdx))
		args = append(args, customerId)
		argIdx++
	}

	whereClause := ""
	if len(conditions) > 0 {
		whereClause = " WHERE " + strings.Join(conditions, " AND ")
	}

	var totalCount int64
	if err := pool.QueryRow(c.Context(), `SELECT COUNT(*) FROM orders`+whereClause, args...).Scan(&totalCount); err != nil {
		return utils.SendResponse(c, false, "Error counting orders", nil, fiber.StatusInternalServerError)
	}

	offset := (page - 1) * limit
	dataQuery := fmt.Sprintf(
		`SELECT %s FROM orders%s ORDER BY %s %s LIMIT $%d OFFSET $%d`,
		db.OrderColumns, whereClause, sortCol, dir, argIdx, argIdx+1,
	)
	dataArgs := append(append([]interface{}{}, args...), limit, offset)

	rows, err := pool.Query(c.Context(), dataQuery, dataArgs...)
	if err != nil {
		return utils.SendResponse(c, false, "Error finding orders", nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	var orderList []models.Order
	for rows.Next() {
		o, err := db.ScanOrder(rows)
		if err != nil {
			return utils.SendResponse(c, false, "Error parsing orders", nil, fiber.StatusInternalServerError)
		}
		o.ID = ""
		o.CreatedAt = 0
		orderList = append(orderList, o)
	}

	if len(orderList) == 0 {
		return utils.SendResponse(c, false, "No orders found", nil, fiber.StatusNotFound)
	}

	totalPages := int(math.Ceil(float64(totalCount) / float64(limit)))
	response := fiber.Map{
		"metadata": fiber.Map{
			"currentPage":  page,
			"totalPages":   totalPages,
			"totalItems":   totalCount,
			"itemsPerPage": limit,
			"hasNextPage":  page < totalPages,
			"hasPrevPage":  page > 1,
		},
		"filters": fiber.Map{
			"orderStatus": orderStatus,
			"sort":        sortValue,
			"vendorId":    vendorId,
			"customerId":  customerId,
		},
		"sorting": fiber.Map{
			"field": sortBy,
			"order": sortOrder,
		},
		"orders": orderList,
	}
	return utils.SendResponse(c, true, "Orders fetched successfully", response, fiber.StatusOK)
}

// GetOrderDetailByAdmin retrieves the details of a single order by admin
func GetOrderDetailByAdmin(c *fiber.Ctx) error {
	return GetOrderDetail(c)
}

// UpdateOrderStatusByAdmin updates order status on behalf of admin
func UpdateOrderStatusByAdmin(c *fiber.Ctx) error {
	admin, err := utils.GetUserIdFromToken(c)
	if err != nil {
		return utils.SendResponse(c, false, "Unable to find vendor ID", nil, fiber.StatusBadRequest)
	}

	var updateData struct {
		OrderID string `json:"orderId"`
		Status  string `json:"orderStatus"`
		Reason  string `json:"reason,omitempty"`
	}
	if err := c.BodyParser(&updateData); err != nil {
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}

	order, err := db.ScanOrder(pool.QueryRow(c.Context(), `SELECT `+db.OrderColumns+` FROM orders WHERE id = $1`, updateData.OrderID))
	if errors.Is(err, pgx.ErrNoRows) {
		return utils.SendResponse(c, false, "Order not found or not authorized", nil, fiber.StatusNotFound)
	}
	if err != nil {
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}

	exists, valid := isTransitionAllowed(order.OrderStatus, updateData.Status)
	if !exists {
		return utils.SendResponse(c, false, "Invalid current order status", nil, fiber.StatusBadRequest)
	}
	if !valid {
		return utils.SendResponse(c, false, fmt.Sprintf("Cannot transition from %s to %s", order.OrderStatus, updateData.Status), nil, fiber.StatusBadRequest)
	}
	if updateData.Status == "REJECTED" && updateData.Reason == "" {
		return utils.SendResponse(c, false, "Reason is required when rejecting an order", nil, fiber.StatusBadRequest)
	}

	if _, err := pool.Exec(c.Context(),
		`UPDATE orders SET order_status = $1, reason = $2, updated_at = $3 WHERE id = $4`,
		updateData.Status, updateData.Reason, time.Now().UnixMilli(), updateData.OrderID,
	); err != nil {
		return utils.SendResponse(c, false, "Error updating order status", nil, fiber.StatusInternalServerError)
	}

	order.OrderStatus = updateData.Status
	vendor, _ := utils.GetVendorByID(order.VendorID)
	var title, body string
	shortID := orderShortID(order.ID)
	amt := strconv.FormatFloat(order.TotalAmount, 'f', -1, 64)

	switch updateData.Status {
	case "REJECTED":
		title = utils.OrderRejectedTitle
		body = utils.OrderRejectedBody(order.Name, shortID, amt, vendor.BusinessName)
	case "IN_PROGRESS":
		if err := utils.AddCommission(order, vendor); err != nil {
			return utils.SendResponse(c, false, "Error updating vendor balance", nil, fiber.StatusInternalServerError)
		}
		title = utils.OrderAcceptedTitle
		body = utils.OrderAcceptedBody(order.Name, shortID, amt, vendor.BusinessName)
	case "OUT_FOR_DELIVERY":
		title = utils.OrderOutForDeliveryTitle
		body = utils.OrderOutForDeliveryBody(order.Name, shortID, amt, vendor.BusinessName)
	case "COMPLETED":
		title = utils.OrderCompletedTitle
		body = utils.OrderCompletedBody(order.Name, shortID, amt, vendor.BusinessName)
	case "CANCELLED":
		title = utils.OrderCancelledTitle
		body = utils.OrderCancelledByVendorBody(order.Name, shortID, amt, vendor.BusinessName)
	}

	notifyCustomerOnOrder(order, title, body)
	_ = CreateOrderHistory(c.Context(), order, admin)

	return utils.SendResponse(c, true, "Order status updated successfully", nil, fiber.StatusOK)
}

// CreateOrderHistory appends a history entry to the order
func CreateOrderHistory(ctx context.Context, order models.Order, userId string) error {
	pool := initializers.GetDB()
	if pool == nil {
		return errors.New("database not initialized")
	}

	orderHistory := models.OrderHistory{
		Status:    order.OrderStatus,
		UpdateBy:  userId,
		CreatedAt: time.Now().UnixMilli(),
	}
	order.OrderHistory = append(order.OrderHistory, orderHistory)

	_, err := pool.Exec(ctx,
		`UPDATE orders SET order_history = $1, updated_at = $2 WHERE id = $3`,
		db.MarshalJSON(order.OrderHistory, "[]"), time.Now().UnixMilli(), order.ID,
	)
	if err != nil {
		logger.LogError("Error creating order history", err)
		return err
	}
	return nil
}
