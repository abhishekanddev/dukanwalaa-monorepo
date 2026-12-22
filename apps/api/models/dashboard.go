package models

// Dashboard represents the dashboard model
type Dashboard struct {
	ID        string                 `bson:"_id,omitempty" json:"id,omitempty"` // Unique identifier for the dashboard
	Title     string                 `bson:"title" json:"title"`                // Title of the dashboard
	VendorID  string                 `bson:"vendorId" json:"vendorId"`          // Vendor ID associated with the dashboard
	Products  []DashboardProduct     `bson:"products" json:"products"`          // List of products in the dashboard
	Metadata  map[string]interface{} `bson:"metadata" json:"metadata"`          // Additional metadata
	CreatedAt int64                  `bson:"createdAt" json:"createdAt"`        // Timestamp when the entry was created
	UpdatedAt int64                  `bson:"updatedAt" json:"updatedAt"`
}

// DashboardProduct represents a product in the dashboard response
type DashboardProduct struct {
	ID            string `bson:"_id" json:"id"`      // Product ID
	Name          string `bson:"name" json:"name"`   // Product Name
	Price         string `bson:"price" json:"price"` // Product Price
	DiscountPrice string `bson:"discountPrice,omitempty" json:"discountPrice,omitempty"`
	Unit          string `bson:"unit,omitempty" json:"unit,omitempty"`
	Stock         int    `bson:"stock" json:"stock"`                                 // Stock Count
	MainImageURL  string `bson:"mainImageUrl" json:"mainImageUrl"`                   // Main Image URL
	TaxRate       int    `bson:"taxRate" json:"taxRate"`                             // Main Image URL
	ProductType   string `bson:"productType,omitempty" json:"productType,omitempty"` // Product type
	IsActive      bool   `bson:"isActive" json:"isActive"`                           // Indicates if the product is currently active
}
