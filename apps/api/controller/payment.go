package controller

import (
	"context"
	"fmt"
	"net/http"
	"strconv"
	"time"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

type PaymentController struct {
	RazorpayService *service.RazorpayService
	DB              *mongo.Client
}

func NewPaymentController(razorpayService *service.RazorpayService, db *mongo.Client) *PaymentController {
	return &PaymentController{
		RazorpayService: razorpayService,
		DB:              db,
	}
}

// Create Razorpay Order
func (pc *PaymentController) CreateOrderHandler(c *fiber.Ctx) error {

	userId, _ := utils.GetUserIdFromToken(c)
	if userId == "" {
		return utils.SendResponse(c, false, "Invalid user", nil, http.StatusUnauthorized)
	}
	var payment models.Payment
	payment.CustomerID = userId
	payment.CreatedAt = time.Now().Unix()

	if err := c.BodyParser(&payment); err != nil {
		logger.LogInfo("Invalid request data", map[string]interface{}{"payment": err})
		return utils.SendResponse(c, false, "Invalid request data", err.Error(), http.StatusBadRequest)
	}

	logger.LogInfo("payment ", map[string]interface{}{"payment": payment})

	order, err := pc.RazorpayService.CreateOrder(payment.Amount, payment.Currency, payment.Receipt)
	if err != nil {
		logger.LogInfo("Error", map[string]interface{}{"payment": err})
		return utils.SendResponse(c, false, "Error fetching payment", err.Error(), http.StatusInternalServerError)

	}

	payment.RazorpayOrderID = order["id"].(string)

	if _, err := initializers.PaymentCollection().InsertOne(context.Background(), payment); err != nil {
		logger.LogInfo("Failed to store payment details", map[string]interface{}{"Failed to store payment details": err})
		return utils.SendResponse(c, false, "Failed to store payment details", err.Error(), http.StatusInternalServerError)
	}

	logger.LogInfo("order created successfully", map[string]interface{}{"order": order})
	logger.LogInfo("payment inserted successfully", map[string]interface{}{"payment": payment})
	return utils.SendResponse(c, true, "order fetched successfully", order, http.StatusOK)
}

// VerifyPaymentHandler handles payment verification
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

	// Validate required fields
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

	// Optional: Get user ID from token and verify ownership
	// userId, err := utils.GetUserIdFromToken(c)
	// if err != nil {
	//     logger.LogInfo("Error getting user ID from token", map[string]interface{}{"error": err})
	//     return utils.SendResponse(c, false, "Error getting user ID from token", err.Error(), http.StatusUnauthorized)
	// }

	// Update payment details in database
	update := bson.M{
		"$set": bson.M{
			"payment_status":         "SUCCESS",
			"payment_capture_status": "CAPTURED",
			"razorpay_payment_id":    request.PaymentID, // Save payment ID if not already saved
			"updated_at":             time.Now().Unix(),
		},
	}

	opts := options.FindOneAndUpdate().SetReturnDocument(options.After)
	result := initializers.PaymentCollection().FindOneAndUpdate(
		context.TODO(),
		bson.M{"razorpay_order_id": request.OrderID},
		update,
		opts,
	)

	var payment models.Payment
	if err := result.Decode(&payment); err != nil {
		if err == mongo.ErrNoDocuments {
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
	skip := (page - 1) * limit

	collection := pc.DB.Database("dw-database").Collection("payments")
	cursor, err := collection.Find(context.Background(), bson.M{}, options.Find().SetSkip(int64(skip)).SetLimit(int64(limit)))
	if err != nil {
		logger.LogInfo("Error fetching payment", map[string]interface{}{"payment": err})
		return utils.SendResponse(c, false, "Error fetching payment", err.Error(), http.StatusNotFound)
	}
	defer cursor.Close(context.Background())

	var payments []models.Payment
	if err := cursor.All(context.Background(), &payments); err != nil {
		logger.LogError("Error fetching payment", err)
		return utils.SendResponse(c, false, "Error fetching payment", err.Error(), http.StatusBadRequest)
	}

	logger.LogInfo("fetching payment", map[string]interface{}{"payment": payments})
	if len(payments) == 0 {
		logger.LogInfo("No payments found", nil)
		return utils.SendResponse(c, false, "No payments found", nil, http.StatusNotFound)
	}
	return utils.SendResponse(c, true, "Payments fetched successfully", payments, http.StatusOK)
}

// GetPaymentByIDHandler returns payment details by ID
func (pc *PaymentController) GetPaymentByIDHandler(c *fiber.Ctx) error {
	paymentID := c.Params("id")

	collection := initializers.PaymentCollection()
	var payment models.Payment
	obj, err := primitive.ObjectIDFromHex(paymentID)
	if err != nil {
		logger.LogInfo("Invalid payment ID", map[string]interface{}{"paymentID": paymentID})
		return utils.SendResponse(c, false, "Invalid payment ID", err.Error(), http.StatusBadRequest)
	}
	err = collection.FindOne(context.Background(), bson.M{"_id": obj}).Decode(&payment)
	if err != nil {
		if err == mongo.ErrNoDocuments {
			logger.LogInfo("Error fetching payment", map[string]interface{}{"payment": err})
			return utils.SendResponse(c, false, "Error fetching payment", err.Error(), http.StatusNotFound)
		}
		logger.LogError("Error fetching payment", err)
		return utils.SendResponse(c, false, "Error fetching payment", err.Error(), http.StatusBadRequest)
	}
	logger.LogInfo("Payment fetched successfully", map[string]interface{}{"payment": payment})
	return utils.SendResponse(c, true, "Payment fetched successfully", payment, http.StatusOK)
}

func (pc *PaymentController) RazorpayWebhook(c *fiber.Ctx) error {
	logger.LogInfo("Received webhook request")

	var payload map[string]interface{}
	if err := c.BodyParser(&payload); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid webhook payload"})
	}

	logger.LogInfo("Webhook Payload", payload)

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

	webhookRecord := models.RazorpayWebhook{
		EventType:       eventType,
		Payload:         string(c.Body()),
		ProcessedStatus: paymentStatus,
		RazorpayOrderID: razorOrderID,
		CreatedAt:       time.Now().Unix(),
		UpdatedAt:       time.Now().Unix(),
	}

	_, err := initializers.WebhookCollection().InsertOne(context.TODO(), webhookRecord)
	if err != nil {
		logger.LogError("Failed to log webhook data", err)
		return utils.SendResponse(c, false, "Failed to log webhook data", err.Error(), http.StatusInternalServerError)
	}

	switch eventType {
	case "payment.captured":
		update := bson.M{
			"$set": bson.M{
				"payment_status":         "SUCCESS",
				"payment_capture_status": "CAPTURED",
				"updated_at":             time.Now().Unix(),
			},
		}

		opts := options.FindOneAndUpdate().SetReturnDocument(options.After)
		result := initializers.PaymentCollection().FindOneAndUpdate(
			context.TODO(),
			bson.M{"razorpay_order_id": razorOrderID},
			update,
			opts,
		)

		if result.Err() == nil {
			var payment models.Payment
			if err := result.Decode(&payment); err == nil {
				customer, _ := utils.GetCustomerByID(payment.CustomerID)
				var notification models.Notification
				notification.Title = "Payment Confirmed!"
				notification.Body = fmt.Sprintf("Your payment of ₹%.2f has been successfully received.", amount)
				notification.Token = customer.FcmToken
				notification.Status = "pending"
				notification.RecipientID = payment.CustomerID
				notification.CreatedAt = time.Now().Unix()
				notification.UpdatedAt = time.Now().Unix()
				notification.Data = map[string]string{
					"deepLink":      "dukanwalaa://app/order?vendorId=" + payment.VendorID,
					"orderID":       razorOrderID,
					"paymentStatus": "SUCCESS",
					"order_id":      payment.RazorpayOrderID,
				}
				if err := FCMService.SendNotification(notification); err != nil {
					logger.LogError("Failed to send notification", err)
					return utils.SendResponse(c, false, "Failed to send notification", err.Error(), http.StatusInternalServerError)
				}
				logger.LogInfo("Payment notification sent successfully", map[string]interface{}{"payment": payment})

			} else {
				logger.LogInfo("payment Error", map[string]interface{}{"paymentError": err})
			}
		}

	case "payment.failed":
		update := bson.M{
			"$set": bson.M{
				"payment_status":         "FAILED",
				"payment_capture_status": "NOT_CAPTURED",
				"updated_at":             time.Now().Unix(),
			},
		}

		opts := options.FindOneAndUpdate().SetReturnDocument(options.After)
		result := initializers.PaymentCollection().FindOneAndUpdate(
			context.TODO(),
			bson.M{"razorpay_order_id": razorOrderID},
			update,
			opts,
		)

		if result.Err() == nil {
			var payment models.Payment
			if err := result.Decode(&payment); err == nil {
				customer, _ := utils.GetCustomerByID(payment.CustomerID)
				var notification models.Notification
				notification.Title = "Payment Failed"
				notification.Body = fmt.Sprintf("Your payment of ₹%.2f has been failed.", amount)
				notification.Token = customer.FcmToken
				notification.Status = "pending"
				notification.RecipientID = payment.CustomerID
				notification.CreatedAt = time.Now().Unix()
				notification.UpdatedAt = time.Now().Unix()
				notification.Data = map[string]string{
					"deepLink":      "dukanwalaa://app/order?vendorId=" + payment.VendorID,
					"orderID":       razorOrderID,
					"paymentStatus": "FAILED",
					"order_id":      payment.RazorpayOrderID,
				}
				if err := FCMService.SendNotification(notification); err != nil {
					logger.LogError("Failed to send notification", err)
					return utils.SendResponse(c, false, "Failed to send notification", err.Error(), http.StatusInternalServerError)
				}
				logger.LogInfo("Payment failed notification sent successfully", map[string]interface{}{"payment": payment})
				// Notify customer about payment failure
			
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

	// Find webhook record for this order
	var webhook models.RazorpayWebhook
	filter := bson.M{
		"payload": bson.M{
			"$regex": orderID, // Simple regex to find order_id in the payload
		},
		"event_type":       "payment.captured",
		"processed_status": "CAPTURED",
	}

	// Sort by created_at descending to get the latest
	opts := options.FindOne().SetSort(bson.M{"created_at": -1})

	err := initializers.WebhookCollection().FindOne(context.TODO(), filter, opts).Decode(&webhook)

	// Check if we found a webhook record
	if err == nil {
		// We found a webhook, check if it's relatively recent (within last 5 minutes)
		currentTime := time.Now().Unix()
		fiveMinutesAgo := currentTime - 300 // 5 minutes in seconds

		if webhook.CreatedAt > fiveMinutesAgo {
			return utils.SendResponse(c, true, "Webhook received", nil, http.StatusNotFound)
		}
	}

	// Either no webhook found or it's too old
	return utils.SendResponse(c, false, "No recent webhook found", nil, http.StatusNotFound)
}
