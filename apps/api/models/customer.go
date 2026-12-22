package models

type Customer struct {
	ID          string    `bson:"_id,omitempty" json:"id,omitempty"`
	FirstName   string    `bson:"first_name" json:"firstName"`
	LastName    string    `bson:"last_name" json:"lastName"`
	DisplayName string    `bson:"display_name" json:"displayName"`
	Mobile      string    `bson:"mobile" json:"mobile,omitempty"`
	Email       string    `bson:"email" json:"email"`
	Reference   string    `bson:"reference" json:"reference"`
	Status      string    `bson:"status" json:"status"`
	OrderCount  int       `bson:"order_count" json:"orderCount"`
	AddressList []Address `bson:"address_list" json:"addressList,omitempty"`
	Vendors     []string  `bson:"vendors,omitempty" json:"vendors,omitempty"`
	WishList    []string  `bson:"wishList,omitempty" json:"wishList,omitempty"`
	FcmToken    string    `bson:"fcmToken" json:"fcmToken"`
	AuthMethod  string    `bson:"auth_method" json:"authMethod,omitempty"` // "otp" or "google"
	GoogleID    string    `bson:"google_id" json:"googleId,omitempty"`     // Google user ID
	CreatedAt   int64     `bson:"created_at" json:"createdAt"`
	UpdatedAt   int64     `bson:"updated_at" json:"updatedAt"`
	DeletedAt   int64     `bson:"deleted_at,omitempty" json:"deletedAt,omitempty"`
}

type Address struct {
	ID         string  `bson:"_id,omitempty" json:"id,omitempty"`
	CustomerID string  `bson:"customerId" json:"customerId"` // Link to Customer
	Line1      string  `bson:"line1" json:"line1"`           // Street address
	Line2      string  `bson:"line2,omitempty" json:"line2,omitempty"`
	City       string  `bson:"city" json:"city"`
	State      string  `bson:"state" json:"state"`
	Country    string  `bson:"country" json:"country"`
	PostalCode string  `bson:"postalCode" json:"postalCode"`
	Latitude   float64 `bson:"latitude,omitempty" json:"latitude,omitempty"`
	Longitude  float64 `bson:"longitude,omitempty" json:"longitude,omitempty"`
	IsDefault  bool    `bson:"isDefault" json:"isDefault"` // Marks default address
	CreatedAt  int64   `bson:"createdAt" json:"createdAt"`
	UpdatedAt  int64   `bson:"updatedAt" json:"updatedAt"`
}
