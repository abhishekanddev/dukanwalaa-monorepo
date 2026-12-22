package models


type Payment struct {
	ID                   string  `bson:"_id,omitempty"`
	OrderID              string  `bson:"order_id,json:orderId,omitempty"`
	CustomerID           string  `bson:"customer_id,jsoncustomerId,omitempty"`
	VendorID             string  `bson:"vendor_id,omitempty"`
	PaymentStatus        string  `bson:"payment_status,omitempty"` // Pending, Success, Failed, Refunded
	PaymentMethod        string  `bson:"payment_method,omitempty"` // UPI, Card, etc.
	RazorpayPaymentID    string  `bson:"razorpay_payment_id,omitempty"`
	RazorpayOrderID      string  `bson:"razorpay_order_id,omitempty"`
	Amount               float64 `bson:"amount,omitempty"`
	Currency             string  `bson:"currency,omitempty"`
    Receipt              string  `bson:"receipt,omitempty"`
	PaymentCaptureStatus string  `bson:"payment_capture_status,omitempty"` // Captured / Not Captured
	CreatedAt            int64   `bson:"created_at,omitempty"`
	UpdatedAt            int64   `bson:"updated_at,omitempty"`
}
