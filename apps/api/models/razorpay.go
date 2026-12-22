package models

type RazorpayWebhook struct {
	ID              string `json:"id,omitempty"`
	EventType       string `json:"eventType,omitempty"`
	Payload         string `json:"payload,omitempty"`
	RazorpayOrderID string `json:"razorpayOrderId,omitempty"`
	ProcessedStatus string `json:"processedStatus,omitempty"`
	CreatedAt       int64  `json:"createdAt,omitempty"`
	UpdatedAt       int64  `json:"updatedAt,omitempty"`
}
