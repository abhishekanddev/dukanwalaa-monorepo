package models

type Banner struct {
	ID        string `bson:"_id,omitempty" json:"id,omitempty"`
	VendorID  string `bson:"vendorId" json:"vendorId"` // Vendor ID associated with the dashboard
	Name      string `json:"name" bson:"name"`
	ImageUrl  string `json:"imageUrl" bson:"imageUrl"`
	Type      string `json:"type" bson:"type"`
	Data      string `json:"data" bson:"data"`
	CreatedAt int64  `bson:"createdAt" json:"createdAt"` // Timestamp when the entry was created
	UpdatedAt int64  `bson:"updatedAt" json:"updatedAt"`
}
