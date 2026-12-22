package controller

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"strconv"
	"time"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type PaymentController struct {
	RazorpayService *service.RazorpayService
	DB              *pgxpool.Pool
}

func NewPaymentController(razorpayService *service.RazorpayService, pool *pgxpool.Pool) *PaymentController {
	return &PaymentController{
		RazorpayService: razorpayService,
		DB:              pool,
	}
}

func (pc *PaymentController) pool() *pgxpool.Pool {
	if pc.DB != nil {
		return pc.DB
	}
	return initializers.GetDB()
}

// CreateOrderHandler creates a Razorpay order and stores the payment record
func (pc *PaymentController) CreateOrderHandler(c *fiber.Ctx) error {
	userId, _ := utils.GetUserIdFromToken(c)
	if userId == "" {
		return utils.SendResponse(c, false, "Invalid user", nil, http.StatusUnauthorized)
	}

	var payment models.Payment
	payment.ID = initializers.NewID()
	payment.CustomerID = userId
	payment.CreatedAt = time.Now().Unix()

	if err := c.BodyParser(&payment); err != nil {
		logger.LogInfo("Invalid request data", map[string]interface{}{"payment": err})
		return utils.SendResponse(c, false, "Invalid request data", err.Error(), http.StatusBadRequest)
	}

	order, err := pc.RazorpayService.CreateOrder(payment.Amount, payment.Currency, payment.Receipt)
	if err != nil {
		logger.LogInfo("Error", map[string]interface{}{"payment": err})
		return utils.SendResponse(c, false, "Error fetching payment", err.Error(), http.StatusInternalServerError)
	}

	payment.RazorpayOrderID = order["id"].(string)

	pool := pc.pool()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	_, err = pool.Exec(context.Background(),
		`INSERT INTO payments (
			id, order_id, customer_id, vendor_id, payment_status, payment_method,
			razorpay_payment_id, razorpay_order_id, amount, currency, receipt,
			payment_capture_status, created_at, updated_at
		) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)`,
		payment.ID, payment.OrderID, payment.CustomerID, payment.VendorID, payment.PaymentStatus, payment.PaymentMethod,
		payment.RazorpayPaymentID, payment.RazorpayOrderID, payment.Amount, payment.Currency, payment.Receipt,
		payment.PaymentCaptureStatus, payment.CreatedAt, payment.UpdatedAt,
	)
	if err != nil {
		logger.LogInfo("Failed to store payment details", map[string]interface{}{"Failed to store payment details": err})
		return utils.SendResponse(c, false, "Failed to store payment details", err.Error(), http.StatusInternalServerError)
	}

	logger.LogInfo("order created successfully", map[string]interface{}{"order": order})
	return utils.SendResponse(c, true, "order fetched successfully", order, http.StatusOK)
}

// VerifyPaymentHandler verifies Razorpay payment signature and updates the payment record
func (pc *PaymentController) VerifyPaymentHandler(c *fiber.Ctx) error {
	type VerifyRequest struct {
		OrderID   string `json:"order_id"`
		PaymentID string `json:"payment_id"`
		Signature string `json:"signature"`
	}

	var request VerifyRequest
	if err := c.BodyParser(&request); err != nil {
		logger.LogInfo("Invalid request data", map[string]interface{}{"Verify Payment": err})
		return utils.SendResponse(c, false, "Invalid request data", err.Error(), http.StatusBadRequest)
	}

	if request.OrderID == "" || request.PaymentID == "" || request.Signature == "" {
		logger.LogInfo("Missing required fields", nil)
		return utils.SendResponse(c, false, "Missing required fields", nil, http.StatusBadRequest)
	}

	verified, err := pc.RazorpayService.VerifyPayment(request.OrderID, request.PaymentID, request.Signature)
	if err != nil {
		logger.LogInfo("Error verifying payment", map[string]interface{}{"error": err})
		return utils.SendResponse(c, false, "Error verifying payment", err.Error(), http.StatusInternalServerError)
	}
	if !verified {
		logger.LogInfo("Payment verification failed", map[string]interface{}{"order_id": request.OrderID})
		return utils.SendResponse(c, false, "Payment verification failed", nil, http.StatusBadRequest)
	}

	pool := pc.pool()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	query := `UPDATE payments
		SET payment_status = 'SUCCESS', payment_capture_status = 'CAPTURED', razorpay_payment_id = $1, updated_at = $2
		WHERE razorpay_order_id = $3
		RETURNING ` + db.PaymentColumns
	payment, err := db.ScanPayment(pool.QueryRow(context.Background(), query, request.PaymentID, time.Now().Unix(), request.OrderID))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			logger.LogInfo("Payment document not found", map[string]interface{}{"order_id": request.OrderID})
			return utils.SendResponse(c, false, "Payment document not found", nil, http.StatusNotFound)
		}
		logger.LogInfo("Error updating payment", map[string]interface{}{"error": err})
		return utils.SendResponse(c, false, "Error updating payment", err.Error(), http.StatusInternalServerError)
	}

	logger.LogInfo("Payment verified and updated successfully", map[string]interface{}{"payment": payment})
	return utils.SendResponse(c, true, "Payment verified successfully", payment, http.StatusOK)
}

// GetPaymentsHandler returns paginated list of payments
func (pc *PaymentController) GetPaymentsHandler(c *fiber.Ctx) error {
	page, _ := strconv.Atoi(c.Query("page", "1"))
	limit, _ := strconv.Atoi(c.Query("limit", "10"))
	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 10
	}
	offset := (page - 1) * limit

	pool := pc.pool()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	rows, err := pool.Query(context.Background(),
		`SELECT `+db.PaymentColumns+` FROM payments ORDER BY created_at DESC LIMIT $1 OFFSET $2`,
		limit, offset,
	)
	if err != nil {
		logger.LogInfo("Error fetching payment", map[string]interface{}{"payment": err})
		return utils.SendResponse(c, false, "Error fetching payment", err.Error(), http.StatusNotFound)
	}
	defer rows.Close()

	var payments []models.Payment
	for rows.Next() {
		p, err := db.ScanPayment(rows)
		if err != nil {
			logger.LogError("Error fetching payment", err)
			return utils.SendResponse(c, false, "Error fetching payment", err.Error(), http.StatusBadRequest)
		}
		payments = append(payments, p)
	}

	if len(payments) == 0 {
		logger.LogInfo("No payments found", nil)
		return utils.SendResponse(c, false, "No payments found", nil, http.StatusNotFound)
	}
	return utils.SendResponse(c, true, "Payments fetched successfully", payments, http.StatusOK)
}

// GetPaymentByIDHandler returns payment details by ID
func (pc *PaymentController) GetPaymentByIDHandler(c *fiber.Ctx) error {
	paymentID := c.Params("id")
	if paymentID == "" {
		return utils.SendResponse(c, false, "Invalid payment ID", nil, http.StatusBadRequest)
	}

	pool := pc.pool()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	payment, err := db.ScanPayment(pool.QueryRow(context.Background(), `SELECT `+db.PaymentColumns+` FROM payments WHERE id = $1`, paymentID))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			logger.LogInfo("Error fetching payment", map[string]interface{}{"payment": err})
			return utils.SendResponse(c, false, "Error fetching payment", err.Error(), http.StatusNotFound)
		}
		logger.LogError("Error fetching payment", err)
		return utils.SendResponse(c, false, "Error fetching payment", err.Error(), http.StatusBadRequest)
	}
	return utils.SendResponse(c, true, "Payment fetched successfully", payment, http.StatusOK)
}

func (pc *PaymentController) RazorpayWebhook(c *fiber.Ctx) error {
	logger.LogInfo("Received webhook request")

	var payload map[string]interface{}
	if err := c.BodyParser(&payload); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid webhook payload"})
	}

	eventType, ok := payload["event"].(string)
	if !ok {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid event type"})
	}

	paymentData, ok := payload["payload"].(map[string]any)["payment"].(map[string]any)
	if !ok {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid payment data"})
	}

	razorOrderID, ok := paymentData["entity"].(map[string]any)["order_id"].(string)
	if !ok {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid razorOrderID"})
	}

	paymentStatus, ok := paymentData["entity"].(map[string]any)["status"].(string)
	if !ok {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid payment status"})
	}

	var amount float64
	switch v := paymentData["entity"].(map[string]any)["amount"].(type) {
	case float64:
		amount = v
	case int:
		amount = float64(v)
	case int64:
		amount = float64(v)
	default:
		return c.Status(400).JSON(fiber.Map{"error": "Invalid amount type"})
	}

	pool := pc.pool()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	now := time.Now().Unix()
	webhookID := initializers.NewID()
	_, err := pool.Exec(context.Background(),
		`INSERT INTO webhooks (id, event_type, payload, razorpay_order_id, processed_status, created_at, updated_at)
		 VALUES ($1, $2, $3, $4, $5, $6, $7)`,
		webhookID, eventType, string(c.Body()), razorOrderID, paymentStatus, now, now,
	)
	if err != nil {
		logger.LogError("Failed to log webhook data", err)
		return utils.SendResponse(c, false, "Failed to log webhook data", err.Error(), http.StatusInternalServerError)
	}

	switch eventType {
	case "payment.captured":
		query := `UPDATE payments
			SET payment_status = 'SUCCESS', payment_capture_status = 'CAPTURED', updated_at = $1
			WHERE razorpay_order_id = $2 RETURNING ` + db.PaymentColumns
		if payment, err := db.ScanPayment(pool.QueryRow(context.Background(), query, time.Now().Unix(), razorOrderID)); err == nil {
			customer, _ := utils.GetCustomerByID(payment.CustomerID)
			notification := models.Notification{
				Title:       "Payment Confirmed!",
				Body:        fmt.Sprintf("Your payment of ₹%.2f has been successfully received.", amount),
				Token:       customer.FcmToken,
				Status:      "pending",
				RecipientID: payment.CustomerID,
				CreatedAt:   time.Now().Unix(),
				UpdatedAt:   time.Now().Unix(),
				Data: map[string]string{
					"deepLink":      "dukanwalaa://app/order?vendorId=" + payment.VendorID,
					"orderID":       razorOrderID,
					"paymentStatus": "SUCCESS",
					"order_id":      payment.RazorpayOrderID,
				},
			}
			if err := FCMService.SendNotification(notification); err != nil {
				logger.LogError("Failed to send notification", err)
				return utils.SendResponse(c, false, "Failed to send notification", err.Error(), http.StatusInternalServerError)
			}
		}

	case "payment.failed":
		query := `UPDATE payments
			SET payment_status = 'FAILED', payment_capture_status = 'NOT_CAPTURED', updated_at = $1
			WHERE razorpay_order_id = $2 RETURNING ` + db.PaymentColumns
		if payment, err := db.ScanPayment(pool.QueryRow(context.Background(), query, time.Now().Unix(), razorOrderID)); err == nil {
			customer, _ := utils.GetCustomerByID(payment.CustomerID)
			notification := models.Notification{
				Title:       "Payment Failed",
				Body:        fmt.Sprintf("Your payment of ₹%.2f has been failed.", amount),
				Token:       customer.FcmToken,
				Status:      "pending",
				RecipientID: payment.CustomerID,
				CreatedAt:   time.Now().Unix(),
				UpdatedAt:   time.Now().Unix(),
				Data: map[string]string{
					"deepLink":      "dukanwalaa://app/order?vendorId=" + payment.VendorID,
					"orderID":       razorOrderID,
					"paymentStatus": "FAILED",
					"order_id":      payment.RazorpayOrderID,
				},
			}
			if err := FCMService.SendNotification(notification); err != nil {
				logger.LogError("Failed to send notification", err)
				return utils.SendResponse(c, false, "Failed to send notification", err.Error(), http.StatusInternalServerError)
			}
		}

	default:
		logger.LogInfo("Unhandled webhook event", map[string]interface{}{"event": eventType})
	}

	return c.SendString("success")
}

func (pc *PaymentController) CheckWebhookStatus(c *fiber.Ctx) error {
	orderID := c.Params("orderId")
	if orderID == "" {
		return c.Status(400).JSON(fiber.Map{"error": "Order ID is required"})
	}

	pool := pc.pool()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	var createdAt int64
	err := pool.QueryRow(context.Background(),
		`SELECT created_at FROM webhooks
		 WHERE payload ILIKE $1 AND event_type = 'payment.captured' AND processed_status = 'CAPTURED'
		 ORDER BY created_at DESC LIMIT 1`,
		"%"+orderID+"%",
	).Scan(&createdAt)

	if err == nil {
		fiveMinutesAgo := time.Now().Unix() - 300
		if createdAt > fiveMinutesAgo {
			return utils.SendResponse(c, true, "Webhook received", nil, http.StatusNotFound)
		}
	}

	return utils.SendResponse(c, false, "No recent webhook found", nil, http.StatusNotFound)
}
