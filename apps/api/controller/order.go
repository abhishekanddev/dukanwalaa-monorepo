package controller

import (
	"bytes"
	"context"
	"fmt"
	"math"
	"strconv"
	"time"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"github.com/jung-kurt/gofpdf"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

// UpdateCustomerOrderInfo updates the order count and last order date in the Customer model
func UpdateCustomerOrderInfo(customerID string, c *fiber.Ctx) error {
	currentTime := time.Now().UnixMilli()

	// Prepare the update for the customer document
	update := bson.M{
		"$inc": bson.M{"orderCount": 1},              // Increment order count by 1
		"$set": bson.M{"lastOrderDate": currentTime}, // Set last order date to the current time
	}

	// Find the customer and update the fields
	_, err := initializers.CustomerData().UpdateOne(
		c.Context(),
		bson.M{"_id": customerID}, // Filter by customer ID
		update,                    // Update fields
	)

	if err != nil {
		logger.LogError("Error updating customer order info", err)
		return utils.SendResponse(c, false, "Error updating customer info", nil, fiber.StatusInternalServerError)
	}

	return nil
}

// CreateOrder handles the creation of a new order
func CreateOrder(c *fiber.Ctx) error {
	// Get the customer ID from the token (or from params)
	creatorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Customer ID not found", err)
	}

	var order models.Order

	if err := c.BodyParser(&order); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	// Vendor validation
	vendorId := order.VendorID
	vendor, _ := getVendorByID(vendorId)
	if vendor.Status != "ACTIVE" {
		return utils.SendResponse(c, false, fmt.Sprintf("Order cannot be placed as '%s' is currently inactive.", vendor.BusinessName), nil, fiber.StatusBadRequest)
	}

	currentTime := time.Now().UnixMilli()
	order.CreatedAt = currentTime
	order.UpdatedAt = currentTime

	// Calculate SubTotal from products
	var subTotal float64
	for _, p := range order.Products {
		subTotal += p.DiscountPrice * float64(p.Quantity)
	}
	order.SubTotal = subTotal

	// Validate Coupon (if any)
	var discountAmount float64
	if order.Coupon.ID != "" {
		var err error
		order.Coupon, err = service.GetCouponByIDAndVendorID(order.Coupon.ID, order.VendorID)
		if err != nil {
			logger.LogError("Error fetching coupon", err)
			return utils.SendResponse(c, false, "Invalid coupon applied", nil, fiber.StatusBadRequest)
		}

		// Check if coupon is valid
		couponValidation := validateCoupon(c, order.Coupon, order.CustomerID, subTotal)
		if couponValidation != nil {
			logger.LogInfo(couponValidation.Error())
			return utils.SendResponse(c, false, couponValidation.Error(), nil, fiber.StatusBadRequest)
		}

		// Apply coupon logic based on type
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
			// No discount on total amount — just flag the free product in order notes or product list
			freeProductNote := fmt.Sprintf("Free Product Applied: %s", order.Coupon.RewardProductName)
			order.Notes += "\n" + freeProductNote
			discountAmount = 0 // no reduction in subTotal or totalAmount

		default:
			logger.LogError("Unknown coupon type", nil)
			return utils.SendResponse(c, false, "Invalid coupon type", nil, fiber.StatusBadRequest)
		}

		order.Coupon.DiscountAmount = discountAmount

		logger.LogInfo("Coupon applied successfully", map[string]interface{}{
			"coupon123": order.Coupon,
			"discount":  discountAmount,
			"total":     order.TotalAmount,
			"subTotal":  subTotal,
		})
	}

	order.TotalAmount = (order.SubTotal - discountAmount) + order.DeliveryCharge

	// Insert order
	result, err := initializers.OrderCollection().InsertOne(c.Context(), order)
	if err != nil {
		logger.LogError("Error creating order", err)
		return utils.SendResponse(c, false, "Error creating order", nil, fiber.StatusBadRequest)
	}

	// Get the inserted order's ObjectID and update the order's ID field
	if objectID, ok := result.InsertedID.(primitive.ObjectID); ok {
		order.ID = objectID.Hex()
	}

	// Update customer order info
	if err := UpdateCustomerOrderInfo(order.CustomerID, c); err != nil {
		return err
	}

	// Notify Vendor
	notifyVendorOnOrder(order, utils.OrderCreatedTitle, utils.OrderCreatedBody(order.Name, strconv.FormatFloat(order.TotalAmount, 'f', -1, 64)))

	// Notify Admin
	notifyAdminOnOrder(order, utils.OrderCreatedTitle, utils.OrderCreatedBody(order.Name, strconv.FormatFloat(order.TotalAmount, 'f', -1, 64)))

	// Maintain order history
	err = CreateOrderHistory(c.Context(), order, creatorId)
	if err != nil {
		logger.LogError("Error creating order history", err)
	}

	// Track coupon usage
	if order.Coupon.ID != "" {
		service.AddCouponUsage(c.Context(), order.Coupon.ID, order.CustomerID)
	}

	logger.LogInfo("Order created successfully", map[string]interface{}{"order": order})
	return utils.SendResponse(c, true, "Order created successfully", order, fiber.StatusCreated)
}

// GetOrderDetail retrieves the details of a single order
func GetOrderDetail(c *fiber.Ctx) error {
	orderId := c.Params("orderId")
	if orderId == "" {
		logger.LogError("Order ID not found", nil)
		return utils.SendResponse(c, false, "Order ID is required", nil, fiber.StatusBadRequest)
	}

	var order models.Order
	objId, _ := primitive.ObjectIDFromHex(orderId)
	filter := bson.M{"_id": objId}

	err := initializers.OrderCollection().FindOne(c.Context(), filter).Decode(&order)
	if err == mongo.ErrNoDocuments {
		logger.LogError("Order not found", nil)
		return utils.SendResponse(c, false, "Order not found", nil, fiber.StatusNotFound)
	} else if err != nil {
		logger.LogError("Error fetching order", err)
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}

	logger.LogInfo("Order details fetched successfully", map[string]interface{}{"order": order})
	return utils.SendResponse(c, true, "Order details fetched successfully", order, fiber.StatusOK)
}

// UpdateOrderStatusByVendor updates the status of an order
func UpdateOrderStatusByVendor(c *fiber.Ctx) error {
	// Get the vendor ID from the token (or from params)
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, "Unable to find vendor ID", nil, fiber.StatusBadRequest)
	}

	// Parse the request body to get the new status
	var updateData struct {
		OrderID string `json:"orderId"`
		Status  string `json:"orderStatus"`
		Reason  string `json:"reason,omitempty"`
	}
	if err := c.BodyParser(&updateData); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	// Define valid status transitions
	validTransitions := map[string][]string{
		"AWAITING_CONFIRMATION": {"IN_PROGRESS", "REJECTED"},
		"IN_PROGRESS":           {"OUT_FOR_DELIVERY", "CANCELLED", "COMPLETED"},
		"OUT_FOR_DELIVERY":      {"COMPLETED"},
		"COMPLETED":             {},
		"CANCELLED":             {},
		"REJECTED":              {},
	}

	// Check if the order belongs to the vendor
	obj, _ := primitive.ObjectIDFromHex(updateData.OrderID)
	filter := bson.M{
		"_id":      obj,
		"vendorId": vendorId,
	}
	var order models.Order
	err = initializers.OrderCollection().FindOne(c.Context(), filter).Decode(&order)
	if err == mongo.ErrNoDocuments {
		logger.LogError("Order not found", err)
		return utils.SendResponse(c, false, "Order not found or not authorized", nil, fiber.StatusNotFound)
	} else if err != nil {
		logger.LogError("Error fetching order", err)
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}

	// Check if current status has valid transitions
	allowedTransitions, exists := validTransitions[order.OrderStatus]
	if !exists {
		logger.LogError("Invalid current status", nil)
		return utils.SendResponse(c, false, "Invalid current order status", nil, fiber.StatusBadRequest)
	}

	// Check if requested transition is valid
	isValidTransition := false
	for _, validStatus := range allowedTransitions {
		if updateData.Status == validStatus {
			isValidTransition = true
			break
		}
	}

	if !isValidTransition {
		logger.LogError("Invalid status transition", nil)
		return utils.SendResponse(c, false, fmt.Sprintf("Cannot transition from %s to %s", order.OrderStatus, updateData.Status), nil, fiber.StatusBadRequest)
	}

	// If transitioning to REJECTED, reason is required
	if updateData.Status == "REJECTED" && updateData.Reason == "" {
		logger.LogError("Reason required for rejection", nil)
		return utils.SendResponse(c, false, "Reason is required when rejecting an order", nil, fiber.StatusBadRequest)
	}

	// Update the order status and reason if provided
	update := bson.M{
		"$set": bson.M{
			"orderStatus": updateData.Status,
			"reason":      updateData.Reason,
			"updatedAt":   time.Now().UnixMilli(),
		},
	}
	_, err = initializers.OrderCollection().UpdateOne(c.Context(), filter, update)
	if err != nil {
		logger.LogError("Error updating order status", err)
		return utils.SendResponse(c, false, "Error updating order status", nil, fiber.StatusInternalServerError)
	}

	//Notify Customer
	vendor, _ := utils.GetVendorByID(vendorId)
	var title string = ""
	var body string = ""
	switch updateData.Status {
	case "REJECTED":
		title = utils.OrderRejectedTitle
		body = utils.OrderRejectedBody(order.Name, order.ID[:8], strconv.FormatFloat(order.TotalAmount, 'f', -1, 64), vendor.BusinessName)
	case "IN_PROGRESS":
		//Update Balance Amount
		err := utils.AddCommission(order, vendor)
		if err != nil {
			logger.LogError("Error updating vendor balance", err)
			return utils.SendResponse(c, false, "Error updating vendor balance", nil, fiber.StatusInternalServerError)

		}
		title = utils.OrderAcceptedTitle
		body = utils.OrderAcceptedBody(order.Name, order.ID[:8], strconv.FormatFloat(order.TotalAmount, 'f', -1, 64), vendor.BusinessName)
	case "OUT_FOR_DELIVERY":
		title = utils.OrderOutForDeliveryTitle
		body = utils.OrderOutForDeliveryBody(order.Name, order.ID[:8], strconv.FormatFloat(order.TotalAmount, 'f', -1, 64), vendor.BusinessName)
	case "COMPLETED":
		title = utils.OrderCompletedTitle
		body = utils.OrderCompletedBody(order.Name, order.ID[:8], strconv.FormatFloat(order.TotalAmount, 'f', -1, 64), vendor.BusinessName)
	case "CANCELLED":
		title = utils.OrderCancelledTitle
		body = utils.OrderCancelledByVendorBody(order.Name, order.ID[:8], strconv.FormatFloat(order.TotalAmount, 'f', -1, 64), vendor.BusinessName)
	}
	notifyCustomerOnOrder(order, title, body)
	// Notify Admin
	notifyAdminOnOrder(order, title, body)

	// Maintain order history
	err = CreateOrderHistory(c.Context(), order, vendorId)
	if err != nil {
		logger.LogError("Error creating order history", err)
	}

	logger.LogInfo("Order status updated successfully", map[string]interface{}{"orderId": updateData.OrderID, "status": updateData.Status})
	return utils.SendResponse(c, true, "Order status updated successfully", nil, fiber.StatusOK)
}

// UpdateOrderStatusByVendor updates the status of an order
func UpdateOrderStatusByCustomer(c *fiber.Ctx) error {

	// Parse the request body to get the new status
	var updateData struct {
		OrderID  string `json:"orderId"`
		Status   string `json:"orderStatus"`
		VendorId string `json:"vendorId"`
		Reason   string `json:"reason"`
	}

	if err := c.BodyParser(&updateData); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	// Validate the status field
	validStatuses := []string{"CANCELLED"}
	isValid := false
	for _, status := range validStatuses {
		if updateData.Status == status {
			isValid = true
			break
		}
	}
	if !isValid {
		logger.LogError("Invalid status", nil)
		return utils.SendResponse(c, false, "You are not allowed to "+updateData.Status+" this order", nil, fiber.StatusBadRequest)
	}

	// Check if the order belongs to the vendor
	obj, _ := primitive.ObjectIDFromHex(updateData.OrderID)

	// Update the order status
	update := bson.M{
		"$set": bson.M{
			"orderStatus": updateData.Status,
			"reason":      updateData.Reason,
			"updatedAt":   time.Now().UnixMilli(),
		},
	}
	// Update the order status
	var order models.Order
	err := initializers.OrderCollection().FindOneAndUpdate(c.Context(), bson.M{"_id": obj}, update).Decode(&order)
	if err != nil {
		logger.LogError("Error updating order status", err)
		return utils.SendResponse(c, false, "Error updating order status", nil, fiber.StatusInternalServerError)
	}

	//Notify Customer
	order.ID = updateData.OrderID
	order.VendorID = updateData.VendorId

	var title string = ""
	var body string = ""
	if updateData.Status == "CANCELLED" {
		title = utils.OrderCancelledTitle
		body = utils.OrderCancelledByCustomerBody(order.Name, strconv.FormatFloat(order.TotalAmount, 'f', -1, 64))
	} else if updateData.Status == "AwAITING_CONFIRMATION" {
		title = utils.OrderCreatedTitle
		body = utils.OrderCreatedBody(order.Name, strconv.FormatFloat(order.TotalAmount, 'f', -1, 64))
	}
	notifyVendorOnOrder(order, title, body)

	// Maintain order history
	err = CreateOrderHistory(c.Context(), order, order.CustomerID)
	if err != nil {
		logger.LogError("Error creating order history", err)
	}
	logger.LogInfo("Order status updated successfully", map[string]interface{}{"orderId": updateData.OrderID, "status": updateData.Status})
	return utils.SendResponse(c, true, "Order status updated successfully", nil, fiber.StatusOK)
}

// GeneratePDFInvoice generates a PDF invoice for the given order ID
func GeneratePDFInvoice(c *fiber.Ctx) error {
	orderId := c.Params("orderId")
	if orderId == "" {
		logger.LogError("Order ID not found", nil)
		return utils.SendResponse(c, false, "Order ID is required", nil, fiber.StatusBadRequest)
	}

	// Fetch order details
	objectId, err := primitive.ObjectIDFromHex(orderId)
	if err != nil {
		logger.LogError("Invalid Order ID", err)
		return utils.SendResponse(c, false, "Invalid Order ID", nil, fiber.StatusBadRequest)
	}
	var order models.Order
	err = initializers.OrderCollection().FindOne(c.Context(), bson.M{"_id": objectId}).Decode(&order)
	if err != nil {
		logger.LogError("Order not found", err)
		return utils.SendResponse(c, false, "Order not found", nil, fiber.StatusNotFound)
	}

	// Fetch customer details
	customerId, _ := primitive.ObjectIDFromHex(order.CustomerID)
	var customer models.Customer
	err = initializers.CustomerData().FindOne(c.Context(), bson.M{"_id": customerId}).Decode(&customer)
	if err != nil {
		logger.LogError("Error fetching customer", err)
		return utils.SendResponse(c, false, "Error fetching customer", nil, fiber.StatusInternalServerError)
	}

	vendor, _ := getVendorByID(order.VendorID)

	return utils.GenerateInvoice(c, order, customer, vendor)

}

// GeneratePDFReceipt generates a PDF Receipt for the given order ID
func GeneratePDFReceipt(c *fiber.Ctx) error {
	orderId := c.Params("orderId")
	if orderId == "" {
		logger.LogError("Order ID not found", nil)
		return utils.SendResponse(c, false, "Order ID is required", nil, fiber.StatusBadRequest)
	}

	// Fetch order details
	objectId, err := primitive.ObjectIDFromHex(orderId)
	if err != nil {
		logger.LogError("Invalid Order ID", err)
		return utils.SendResponse(c, false, "Invalid Order ID", nil, fiber.StatusBadRequest)
	}

	var order models.Order
	err = initializers.OrderCollection().FindOne(c.Context(), bson.M{"_id": objectId}).Decode(&order)
	if err != nil {
		logger.LogError("Order not found", err)
		return utils.SendResponse(c, false, "Order not found", nil, fiber.StatusNotFound)
	}

	vendor, _ := getVendorByID(order.VendorID)

	return GenerateReceipt(c, order, vendor)

}

// Generate receipt in thermal size
func GenerateReceipt(c *fiber.Ctx, order models.Order, vendor models.Vendor) error {
	// Convert mm to points: 58mm ≈ 165pt, height dynamic (here: 500pt)
	pdf := gofpdf.NewCustom(&gofpdf.InitType{
		UnitStr: "pt",
		Size: gofpdf.SizeType{
			Wd: 165,
			Ht: 500, // Or 0 if you prefer auto-height on Save
		},
	})

	pdf.SetMargins(5, 5, 5)
	pdf.AddPage()

	// Set font
	pdf.SetFont("Arial", "", 10)

	// Vendor Title
	pdf.CellFormat(0, 14, vendor.Name, "", 1, "C", false, 0, "")

	// Order Details
	pdf.CellFormat(0, 12, "Order ID: "+order.ID, "", 1, "L", false, 0, "")
	pdf.CellFormat(0, 12, "Customer: "+order.Name, "", 1, "L", false, 0, "")
	pdf.CellFormat(0, 12, "Date: "+time.UnixMilli(order.CreatedAt).Format("02-Jan-2006 15:04"), "", 1, "L", false, 0, "")

	pdf.Ln(4)

	// Table header
	pdf.CellFormat(80, 12, "Item", "1", 0, "L", false, 0, "")
	pdf.CellFormat(30, 12, "Qty", "1", 0, "C", false, 0, "")
	pdf.CellFormat(55, 12, "Total", "1", 1, "R", false, 0, "")

	// Order Items
	for _, item := range order.Products {
		pdf.CellFormat(80, 12, item.Name, "1", 0, "L", false, 0, "")
		pdf.CellFormat(30, 12, fmt.Sprintf("%v", item.Quantity), "1", 0, "C", false, 0, "")
		pdf.CellFormat(55, 12, fmt.Sprintf("₹%.2f", item.DiscountPrice), "1", 1, "R", false, 0, "")
	}

	pdf.Ln(4)
	pdf.CellFormat(0, 14, fmt.Sprintf("Grand Total: ₹%.2f", order.TotalAmount), "", 1, "R", false, 0, "")

	// Save PDF to buffer
	var buf bytes.Buffer
	err := pdf.Output(&buf)
	if err != nil {
		return err
	}

	c.Set("Content-Type", "application/pdf")
	c.Set("Content-Disposition", "attachment; filename=receipt_"+order.ID+".pdf")
	return c.Send(buf.Bytes())
}

func notifyVendorOnOrder(order models.Order, title string, body string) {
	//Notify Vendor
	vendor, _ := utils.GetVendorByID(order.VendorID)
	notification := models.Notification{
		Title:       title,
		Body:        body,
		Token:       vendor.FcmToken, // Assuming vendor.FcmToken holds the FCM token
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
	//Notify Customer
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
		}}
	if err := FCMService.SendNotification(notificationCustomer); err != nil {
		logger.LogError("Failed to send notification", err)
	}
}

// Notify Admin on Order
func notifyAdminOnOrder(order models.Order, title string, body string) {
	//Notify Admin
	admins, err := utils.GetAllAdmins()
	if err != nil {
		logger.LogError("Error fetching admins", err)
		return
	}
	for _, admin := range admins {
		notificationAdmin := models.Notification{
			Title:       title,
			Body:        body,
			Token:       admin.FcmToken, // Assuming admin.FcmToken holds the FCM token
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
	logger.LogInfo("Admin notified successfully for order", map[string]interface{}{"orderId": order.ID})
}

// All product by Customer
func GetOrderListByCustomer(c *fiber.Ctx) error {

	// Get the customer ID from the token (or from params)
	customerId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, "Unable to find vendor ID", nil, fiber.StatusBadRequest)
	}

	page := c.QueryInt("page", 1)
	limit := c.QueryInt("limit", 10)
	sortBy := c.Query("sortBy", "createdAt")
	sortOrder := c.Query("sortBy", "desc")

	// Parse filter parameters
	search := c.Query("search", "")
	orderStatus := c.Query("orderStatus", "")

	// Validate pagination parameters
	if page < 1 {
		logger.LogError("Invalid page number", nil)
		return utils.SendResponse(c, false, "Page number must be greater than 0", nil, fiber.StatusBadRequest)
	}
	if limit < 1 || limit > 100 {
		logger.LogError("Invalid limit value", nil)
		return utils.SendResponse(c, false, "Limit must be between 1 and 100", nil, fiber.StatusBadRequest)
	}

	// Build filter
	filter := bson.M{"customerId": customerId}
	if orderStatus != "" {
		filter["orderStatus"] = bson.M{"$in": utils.SplitAndTrim(orderStatus, ",")}
	}

	// Add search filter if provided
	if search != "" {
		filter["$or"] = []bson.M{
			{"name": bson.M{"$regex": search, "$options": "i"}},
		}
	}

	// Calculate skip value for pagination
	skip := (page - 1) * limit

	// Validate sort field
	validSortFields := map[string]bool{
		"createdAt": true,
		"name":      true,
		"updatedAt": true,
	}
	if !validSortFields[sortBy] {
		sortBy = "createdAt"
	}

	// Set sort order
	sortValue := 1
	if sortOrder == "desc" {
		sortValue = -1
	}

	// Get total count for pagination
	totalCount, err := initializers.OrderCollection().CountDocuments(c.Context(), filter)
	if err != nil {
		logger.LogError("Error counting order", err)
		return utils.SendResponse(c, false, "Error counting order", nil, fiber.StatusInternalServerError)
	}

	// Execute query with pagination and sorting
	findOptions := options.Find().
		SetSort(bson.D{{Key: sortBy, Value: sortValue}}).
		SetSkip(int64(skip)).
		SetLimit(int64(limit))

	cursor, err := initializers.OrderCollection().Find(c.Context(), filter, findOptions)
	if err != nil {
		logger.LogError("Error fetching order", err)
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	var orders []models.Order = []models.Order{}
	if err := cursor.All(c.Context(), &orders); err != nil {
		logger.LogError("Error processing order data", err)
		return utils.SendResponse(c, false, "Error processing order data", nil, fiber.StatusInternalServerError)
	}

	// Calculate pagination metadata
	totalPages := int(math.Ceil(float64(totalCount) / float64(limit)))
	hasNextPage := page < totalPages
	hasPrevPage := page > 1

	// Prepare response
	response := fiber.Map{
		"metadata": fiber.Map{
			"currentPage":  page,
			"totalPages":   totalPages,
			"totalItems":   totalCount,
			"itemsPerPage": limit,
			"hasNextPage":  hasNextPage,
			"hasPrevPage":  hasPrevPage,
		},
		"filters": fiber.Map{
			"search": search,
		},
		"sorting": fiber.Map{
			"field": sortBy,
			"order": sortOrder,
		},
		"data": orders,
	}

	// Log success with metadata
	logger.LogInfo("Products fetched successfully", map[string]interface{}{
		"page":        page,
		"limit":       limit,
		"totalItems":  totalCount,
		"totalPages":  totalPages,
		"resultCount": len(orders),
	})

	if len(orders) == 0 {
		return utils.SendResponse(c, true, "No products found", response, fiber.StatusOK)
	}

	return utils.SendResponse(c, true, "Products fetched successfully", response, fiber.StatusOK)
}

// All product by Vendor
func GetOrderListByVendor(c *fiber.Ctx) error {
	// Get the vendor ID from the token (or from params)
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, "Unable to find vendor ID", nil, fiber.StatusBadRequest)
	}
	// Parse pagination parameters
	page := c.QueryInt("page", 1)
	limit := c.QueryInt("limit", 10)
	sortBy := c.Query("sortBy", "createdAt")
	sortOrder := c.Query("sortBy", "desc")

	if vendorId == "" {
		logger.LogError("Vendor ID not found", nil)
		return utils.SendResponse(c, false, "Vendor ID is required", nil, fiber.StatusBadRequest)

	}

	// Parse filter parameters
	search := c.Query("search", "")
	orderStatus := c.Query("orderStatus", "")

	// Validate pagination parameters
	if page < 1 {
		logger.LogError("Invalid page number", nil)
		return utils.SendResponse(c, false, "Page number must be greater than 0", nil, fiber.StatusBadRequest)
	}
	if limit < 1 || limit > 100 {
		logger.LogError("Invalid limit value", nil)
		return utils.SendResponse(c, false, "Limit must be between 1 and 100", nil, fiber.StatusBadRequest)
	}

	// Build filter
	filter := bson.M{"vendorId": vendorId}
	if orderStatus != "" {
		filter["orderStatus"] = bson.M{"$in": utils.SplitAndTrim(orderStatus, ",")}
	}

	// Add search filter if provided
	if search != "" {
		filter["$or"] = []bson.M{
			{"name": bson.M{"$regex": search, "$options": "i"}},
		}
	}

	// Calculate skip value for pagination
	skip := (page - 1) * limit

	// Validate sort field
	validSortFields := map[string]bool{
		"createdAt": true,
		"name":      true,
		"updatedAt": true,
	}
	if !validSortFields[sortBy] {
		sortBy = "createdAt"
	}

	// Set sort order
	sortValue := 1
	if sortOrder == "desc" {
		sortValue = -1
	}

	// Get total count for pagination
	totalCount, err := initializers.OrderCollection().CountDocuments(c.Context(), filter)
	if err != nil {
		logger.LogError("Error counting order", err)
		return utils.SendResponse(c, false, "Error counting order", nil, fiber.StatusInternalServerError)
	}

	// Execute query with pagination and sorting
	findOptions := options.Find().
		SetSort(bson.D{{Key: sortBy, Value: sortValue}}).
		SetSkip(int64(skip)).
		SetLimit(int64(limit))

	cursor, err := initializers.OrderCollection().Find(c.Context(), filter, findOptions)
	if err != nil {
		logger.LogError("Error fetching order", err)
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	var orders []models.Order
	if err := cursor.All(c.Context(), &orders); err != nil {
		logger.LogError("Error processing order data", err)
		return utils.SendResponse(c, false, "Error processing order data", nil, fiber.StatusInternalServerError)
	}

	// Calculate pagination metadata
	totalPages := int(math.Ceil(float64(totalCount) / float64(limit)))
	hasNextPage := page < totalPages
	hasPrevPage := page > 1

	// Prepare response
	response := fiber.Map{
		"metadata": fiber.Map{
			"currentPage":  page,
			"totalPages":   totalPages,
			"totalItems":   totalCount,
			"itemsPerPage": limit,
			"hasNextPage":  hasNextPage,
			"hasPrevPage":  hasPrevPage,
		},
		"filters": fiber.Map{
			"search": search,
		},
		"sorting": fiber.Map{
			"field": sortBy,
			"order": sortOrder,
		},
		"data": orders,
	}

	// Log success with metadata
	logger.LogInfo("Orders fetched successfully", map[string]interface{}{
		"vendorId":    vendorId,
		"page":        page,
		"limit":       limit,
		"totalItems":  totalCount,
		"totalPages":  totalPages,
		"resultCount": len(orders),
	})

	if len(orders) == 0 {
		return utils.SendResponse(c, true, "No orders found", response, fiber.StatusOK)
	}

	return utils.SendResponse(c, true, "Order fetched successfully", response, fiber.StatusOK)
}

//Admin

func GetOrderListByAdmin(c *fiber.Ctx) error {
	// Get query parameters
	page := c.QueryInt("page", 1)
	limit := c.QueryInt("limit", 10)
	sortBy := c.Query("sortBy", "createdAt")
	sortOrder := c.Query("sortOrder", "desc")
	orderStatus := c.Query("orderStatus", "")
	vendorId := c.Query("vendorId", "")
	customerId := c.Query("customerId", "")
	// Validate pagination parameters
	if page < 1 {
		logger.LogError("Invalid page number", nil)
		return utils.SendResponse(c, false, "Page number must be greater than 0", nil, fiber.StatusBadRequest)
	}
	if limit < 1 || limit > 100 {
		logger.LogError("Invalid limit value", nil)
		return utils.SendResponse(c, false, "Limit must be between 1 and 100", nil, fiber.StatusBadRequest)
	}
	// Validate sort field
	validSortFields := map[string]bool{
		"createdAt":   true,
		"updatedAt":   true,
		"orderStatus": true,
		"totalAmount": true,
		"vendorId":    true,
		"customerId":  true,
	}
	if !validSortFields[sortBy] {
		logger.LogError("Invalid sort field", nil)
		return utils.SendResponse(c, false, "Invalid sort field", nil, fiber.StatusBadRequest)
	}
	// Set sort order
	sortValue := 1
	if sortOrder == "desc" {
		sortValue = -1
	}
	// Build filter
	filter := bson.M{}
	if orderStatus != "" {
		filter["orderStatus"] = bson.M{"$in": utils.SplitAndTrim(orderStatus, ",")}
	}
	if vendorId != "" {
		filter["vendorId"] = vendorId
	}
	if customerId != "" {
		filter["customerId"] = customerId
	}

	// Calculate skip value for pagination
	skip := (page - 1) * limit
	// Get total count for pagination
	totalCount, err := initializers.OrderCollection().CountDocuments(c.Context(), filter)

	if err != nil {
		logger.LogError("Error counting orders", err)
		return utils.SendResponse(c, false, "Error counting orders", nil, fiber.StatusInternalServerError)
	}
	// Execute query with pagination and sorting
	findOptions := options.Find().
		SetSort(bson.M{"createdAt": sortValue}).
		SetSkip(int64(skip)).
		SetLimit(int64(limit)).
		SetProjection(bson.M{"_id": 0, "createdAt": 0})
	cursor, err := initializers.OrderCollection().Find(c.Context(), filter, findOptions)
	if err != nil {
		logger.LogError("Error finding orders", err)
		return utils.SendResponse(c, false, "Error finding orders", nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())
	var orderList []models.Order
	if err := cursor.All(c.Context(), &orderList); err != nil {
		logger.LogError("Error parsing orders", err)
		return utils.SendResponse(c, false, "Error parsing orders", nil, fiber.StatusInternalServerError)
	}
	// Return response with pagination data
	totalPages := int(math.Ceil(float64(totalCount) / float64(limit)))
	hasNextPage := page < totalPages
	hasPrevPage := page > 1
	response := fiber.Map{
		"metadata": fiber.Map{
			"currentPage":  page,
			"totalPages":   totalPages,
			"totalItems":   totalCount,
			"itemsPerPage": limit,
			"hasNextPage":  hasNextPage,
			"hasPrevPage":  hasPrevPage,
		},
		"filters": fiber.Map{
			"orderStatus": orderStatus,
			"sort":        sortValue,
			"vendorId":    vendorId,

			"customerId": customerId,
		},
		"sorting": fiber.Map{
			"field": sortBy,
			"order": sortOrder,
		},
		"orders": orderList,
	}
	// Log success with metadata

	logger.LogInfo("Orders fetched successfully", map[string]interface{}{
		"page":  page,
		"limit": limit,

		"totalItems":  totalCount,
		"totalPages":  totalPages,
		"resultCount": len(orderList),
	})
	if len(orderList) == 0 {
		return utils.SendResponse(c, false, "No orders found", nil, fiber.StatusNotFound)
	}
	return utils.SendResponse(c, true, "Orders fetched successfully", response, fiber.StatusOK)
}

// GetOrderDetailByAdmin retrieves the details of a single order by admin
func GetOrderDetailByAdmin(c *fiber.Ctx) error {
	orderId := c.Params("orderId")
	if orderId == "" {
		logger.LogError("Order ID not found", nil)
		return utils.SendResponse(c, false, "Order ID is required", nil, fiber.StatusBadRequest)
	}

	var order models.Order
	objId, _ := primitive.ObjectIDFromHex(orderId)
	filter := bson.M{"_id": objId}

	err := initializers.OrderCollection().FindOne(c.Context(), filter).Decode(&order)
	if err == mongo.ErrNoDocuments {
		logger.LogError("Order not found", nil)
		return utils.SendResponse(c, false, "Order not found", nil, fiber.StatusNotFound)
	} else if err != nil {
		logger.LogError("Error fetching order", err)
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}

	logger.LogInfo("Order details fetched successfully", map[string]interface{}{"order": order})
	return utils.SendResponse(c, true, "Order details fetched successfully", order, fiber.StatusOK)
}

// UpdateOrderStatusByVendor updates the status of an order
func UpdateOrderStatusByAdmin(c *fiber.Ctx) error {
	// Get the vendor ID from the token (or from params)
	admin, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, "Unable to find vendor ID", nil, fiber.StatusBadRequest)
	}

	// Parse the request body to get the new status
	var updateData struct {
		OrderID string `json:"orderId"`
		Status  string `json:"orderStatus"`
		Reason  string `json:"reason,omitempty"`
	}
	if err := c.BodyParser(&updateData); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	// Define valid status transitions
	validTransitions := map[string][]string{
		"AWAITING_CONFIRMATION": {"IN_PROGRESS", "REJECTED"},
		"IN_PROGRESS":           {"OUT_FOR_DELIVERY", "CANCELLED", "COMPLETED"},
		"OUT_FOR_DELIVERY":      {"COMPLETED"},
		"COMPLETED":             {},
		"CANCELLED":             {},
		"REJECTED":              {},
	}

	// Check if the order belongs to the vendor
	obj, _ := primitive.ObjectIDFromHex(updateData.OrderID)
	filter := bson.M{
		"_id": obj,
	}
	var order models.Order
	err = initializers.OrderCollection().FindOne(c.Context(), filter).Decode(&order)
	if err == mongo.ErrNoDocuments {
		logger.LogError("Order not found", err)
		return utils.SendResponse(c, false, "Order not found or not authorized", nil, fiber.StatusNotFound)
	} else if err != nil {
		logger.LogError("Error fetching order", err)
		return utils.SendResponse(c, false, "Error fetching order", nil, fiber.StatusInternalServerError)
	}

	// Check if current status has valid transitions
	allowedTransitions, exists := validTransitions[order.OrderStatus]
	if !exists {
		logger.LogError("Invalid current status", nil)
		return utils.SendResponse(c, false, "Invalid current order status", nil, fiber.StatusBadRequest)
	}

	// Check if requested transition is valid
	isValidTransition := false
	for _, validStatus := range allowedTransitions {
		if updateData.Status == validStatus {
			isValidTransition = true
			break
		}
	}

	if !isValidTransition {
		logger.LogError("Invalid status transition", nil)
		return utils.SendResponse(c, false, fmt.Sprintf("Cannot transition from %s to %s", order.OrderStatus, updateData.Status), nil, fiber.StatusBadRequest)
	}

	// If transitioning to REJECTED, reason is required
	if updateData.Status == "REJECTED" && updateData.Reason == "" {
		logger.LogError("Reason required for rejection", nil)
		return utils.SendResponse(c, false, "Reason is required when rejecting an order", nil, fiber.StatusBadRequest)
	}

	// Update the order status and reason if provided
	update := bson.M{
		"$set": bson.M{
			"orderStatus": updateData.Status,
			"reason":      updateData.Reason,
			"updatedAt":   time.Now().UnixMilli(),
		},
	}
	_, err = initializers.OrderCollection().UpdateOne(c.Context(), filter, update)
	if err != nil {
		logger.LogError("Error updating order status", err)
		return utils.SendResponse(c, false, "Error updating order status", nil, fiber.StatusInternalServerError)
	}

	vendor, _ := utils.GetVendorByID(order.VendorID)
	var title string = ""
	var body string = ""
	switch updateData.Status {
	case "REJECTED":
		title = utils.OrderRejectedTitle
		body = utils.OrderRejectedBody(order.Name, order.ID[:8], strconv.FormatFloat(order.TotalAmount, 'f', -1, 64), vendor.BusinessName)
	case "IN_PROGRESS":
		//Update Balance Amount
		err := utils.AddCommission(order, vendor)
		if err != nil {
			logger.LogError("Error updating vendor balance", err)
			return utils.SendResponse(c, false, "Error updating vendor balance", nil, fiber.StatusInternalServerError)

		}
		title = utils.OrderAcceptedTitle
		body = utils.OrderAcceptedBody(order.Name, order.ID[:8], strconv.FormatFloat(order.TotalAmount, 'f', -1, 64), vendor.BusinessName)
	case "OUT_FOR_DELIVERY":
		title = utils.OrderOutForDeliveryTitle
		body = utils.OrderOutForDeliveryBody(order.Name, order.ID[:8], strconv.FormatFloat(order.TotalAmount, 'f', -1, 64), vendor.BusinessName)
	case "COMPLETED":
		title = utils.OrderCompletedTitle
		body = utils.OrderCompletedBody(order.Name, order.ID[:8], strconv.FormatFloat(order.TotalAmount, 'f', -1, 64), vendor.BusinessName)
	case "CANCELLED":
		title = utils.OrderCancelledTitle
		body = utils.OrderCancelledByVendorBody(order.Name, order.ID[:8], strconv.FormatFloat(order.TotalAmount, 'f', -1, 64), vendor.BusinessName)
	}

	// Notify Customer
	notifyCustomerOnOrder(order, title, body)

	// Maintain order history
	err = CreateOrderHistory(c.Context(), order, admin)
	if err != nil {
		logger.LogError("Error creating order history", err)
	}

	logger.LogInfo("Order status updated successfully", map[string]interface{}{"orderId": updateData.OrderID, "status": updateData.Status})
	return utils.SendResponse(c, true, "Order status updated successfully", nil, fiber.StatusOK)
}

// Mantain history of order
func CreateOrderHistory(ctx context.Context, order models.Order, userId string) error {
	// Create a new order history entry
	orderHistory := models.OrderHistory{
		Status:    order.OrderStatus,
		UpdateBy:  userId,
		CreatedAt: time.Now().UnixMilli(),
	}

	order.OrderHistory = append(order.OrderHistory, orderHistory)

	// Iupdate the order with the new history entry
	filter := bson.M{"_id": order.ID}
	update := bson.M{
		"$set": bson.M{
			"orderHistory": order.OrderHistory,
			"updatedAt":    time.Now().UnixMilli(),
		},
	}
	_, err := initializers.OrderCollection().UpdateOne(ctx, filter, update)

	if err != nil {
		logger.LogError("Error creating order history", err)
		return err
	}

	return nil
}
