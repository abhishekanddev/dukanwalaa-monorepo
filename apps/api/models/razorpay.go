package models

import (
	"go.mongodb.org/mongo-driver/bson/primitive"
)

type RazorpayWebhook struct {
	ID              primitive.ObjectID `bson:"_id,omitempty"`
	EventType       string             `bson:"event_type,omitempty"`
	Payload         string             `bson:"payload,omitempty"`
	RazorpayOrderID string             `bson:"razorpay_order_id,omitempty"`
	ProcessedStatus string             `bson:"processed_status,omitempty"` // Processed, Pending
	CreatedAt       int64              `bson:"created_at,omitempty"`
	UpdatedAt       int64              `bson:"updated_at,omitempty"`
}
