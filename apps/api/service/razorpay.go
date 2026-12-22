package service

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"fmt"

	"github.com/dukannwalaa/customer-api/logger"
	"github.com/razorpay/razorpay-go"
)

type RazorpayService struct {
	Client *razorpay.Client
	KeyID  string
	KeySecret string
	WebhookSecret string
}

func NewRazorpayService(keyID, keySecret ,webhookSecret string) *RazorpayService {
	client := razorpay.NewClient(keyID, keySecret)
	return &RazorpayService{Client: client, KeyID: keyID, KeySecret: keySecret, WebhookSecret: webhookSecret}
}

// Create Razorpay Order
func (r *RazorpayService) CreateOrder(amount float64, currency, receipt string) (map[string]interface{}, error) {
	data := map[string]any{
		"amount":          amount * 100, // Amount in paise
		"currency":        currency,
		"receipt":         receipt,
		"payment_capture": 1,
	}
	order, err := r.Client.Order.Create(data, nil)
	if err != nil {
		logger.LogInfo("failed to create order", map[string]any{"payment": err})
		return nil, fmt.Errorf("failed to create order: %v", err)
	}
	return order, nil
}

// VerifyPayment verifies the Razorpay payment signature
func (r *RazorpayService) VerifyPayment(orderID, paymentID, signature string) (bool, error) {
	// Create the payload for verification
	payload := orderID + "|" + paymentID

	// Get the secret key from environment
	secret :=  r.KeySecret

	// Generate the expected signature
	h := hmac.New(sha256.New, []byte(secret))
	h.Write([]byte(payload))
	expectedSignature := hex.EncodeToString(h.Sum(nil))

	// Compare the signatures
	if expectedSignature == signature {
		return true, nil
	}
	return false, fmt.Errorf("payment verification failed")
}

// VerifyWebhookSignature verifies the Razorpay webhook signature
func (r *RazorpayService) VerifyWebhookSignature(body []byte, signature string) (bool, error) {
	// Get the webhook secret from environment
	webhookSecret := r.WebhookSecret
	if webhookSecret == "" {
		return false, fmt.Errorf("webhook secret not configured")
	}

	// Create HMAC SHA256 hash
	h := hmac.New(sha256.New, []byte(webhookSecret))
	h.Write(body)
	expectedSignature := hex.EncodeToString(h.Sum(nil))

	// Compare signatures using constant time comparison
	if hmac.Equal([]byte(expectedSignature), []byte(signature)) {
		return true, nil
	}
	return false, fmt.Errorf("webhook signature verification failed")
}
