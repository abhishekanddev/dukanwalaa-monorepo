package models

type Payment struct {
	ID                   string  `json:"id,omitempty"`
	OrderID              string  `json:"orderId,omitempty"`
	CustomerID           string  `json:"customerId,omitempty"`
	VendorID             string  `json:"vendorId,omitempty"`
	PaymentStatus        string  `json:"paymentStatus,omitempty"`
	PaymentMethod        string  `json:"paymentMethod,omitempty"`
	RazorpayPaymentID    string  `json:"razorpayPaymentId,omitempty"`
	RazorpayOrderID      string  `json:"razorpayOrderId,omitempty"`
	Amount               float64 `json:"amount,omitempty"`
	Currency             string  `json:"currency,omitempty"`
	Receipt              string  `json:"receipt,omitempty"`
	PaymentCaptureStatus string  `json:"paymentCaptureStatus,omitempty"`
	CreatedAt            int64   `json:"createdAt,omitempty"`
	UpdatedAt            int64   `json:"updatedAt,omitempty"`
}
