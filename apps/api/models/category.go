package models

type Category struct {
	ID             string `bson:"_id,omitempty" json:"id,omitempty"`
	VendorID       string `bson:"vendorId" json:"vendorId"` // Vendor ID associated with the dashboard
	Name           string `json:"name" bson:"name"`
	ImageUrl       string `json:"imageUrl" bson:"imageUrl"`
	CreatedAt      int64  `bson:"createdAt" json:"createdAt"` // Timestamp when the entry was created
	UpdatedAt      int64  `bson:"updatedAt" json:"updatedAt"`
	ProductCount   int    `bson:"productCount" json:"productCount"` // Count of products in category
	IsActive       bool   `bson:"isActive" json:"isActive"`         // Indicates if the category is active
	Position       int32    `bson:"position" json:"position"`         // Position of the category
}
