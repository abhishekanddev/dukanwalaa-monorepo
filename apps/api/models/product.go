package models

type Product struct {
	ID            string            `bson:"_id,omitempty" json:"id,omitempty"`                                // Unique product identifier
	VendorId      string            `bson:"vendorId,omitempty" json:"vendorId,omitempty" validate:"required"` // Vendor Id
	SKU           string            `bson:"sku" json:"sku"`                                                   // Stock Keeping Unit (SKU)
	Name          string            `bson:"name" json:"name"`                                                 // Product name
	Description   string            `bson:"description" json:"description"`                                   // Detailed product description
	CategoryIDs   []string          `bson:"categoryIds" json:"categoryIds"`                                   // List of category IDs the product belongs to
	Price         string            `bson:"price" json:"price"`
	DiscountPrice string            `bson:"discountPrice,omitempty" json:"discountPrice,omitempty"` // Discounted price                                               // Base price of the product
	Stock         int               `bson:"stock" json:"stock"`                                     // Stock count
	Images        []string          `bson:"images" json:"images"`                                   // List of product image URLs
	MainImageURL  string            `bson:"mainImageUrl" json:"mainImageUrl"`                       // Main product image URL
	IsActive      bool              `bson:"isActive" json:"isActive"`                               // Indicates if the product is currently active
	TaxRate       int               `bson:"taxRate,omitempty" json:"taxRate,omitempty"`             // Tax rate
	Unit          string            `bson:"unit,omitempty" json:"unit,omitempty"`
	ProductType   string            `bson:"productType,omitempty" json:"productType,omitempty"` // Product type                // Unit of measure
	Attributes    map[string]string `bson:"attributes,omitempty" json:"attributes,omitempty"`   // List of product attributes

	// Variants for the product
	// Variants []Variant `bson:"variants,omitempty" json:"variants,omitempty"`

	CreatedAt int64 `bson:"createdAt,omitempty" json:"createdAt,omitempty"`
	UpdatedAt int64 `bson:"updatedAt,omitempty" json:"updatedAt,omitempty"`
}

// // OptionalFields encapsulates fields that are not always required
// type OptionalFields struct {
// 	Brand        string `bson:"brand" json:"brand"`                                   // Brand name
// 	KeyFeature   string `bson:"keyFeature,omitempty" json:"keyFeature,omitempty"`     // A brief product description
// 	Ingredients  string `bson:"ingredients,omitempty" json:"ingredients,omitempty"`   // Ingredients
// 	ShelfLife    string `bson:"shelfLife,omitempty" json:"shelfLife,omitempty"`       // Shelf life
// 	ReturnPolicy string `bson:"returnPolicy,omitempty" json:"returnPolicy,omitempty"` // Return policy

// 	BulkDiscounts  []BulkDiscount   `bson:"bulkDiscounts,omitempty" json:"bulkDiscounts,omitempty"`   // Bulk discount models
// 	LoyaltyPricing []LoyaltyPricing `bson:"loyaltyPricing,omitempty" json:"loyaltyPricing,omitempty"` // Loyalty pricing

// 	Dimensions string `bson:"dimensions,omitempty" json:"dimensions,omitempty"` // Dimensions
// 	Warranty   string `bson:"warranty,omitempty" json:"warranty,omitempty"`     // Warranty

// }

// Variant represents a variation of a product
// type Variant struct {
// 	ID               string   `bson:"id,omitempty" json:"id,omitempty"`                             // Unique identifier for the variant
// 	Name             string   `bson:"name" json:"name"`                                             // Variant name (e.g., "Red", "Large")
// 	Attributes       []string `bson:"attributes,omitempty" json:"attributes,omitempty"`             // List of attributes (e.g., ["Color: Red", "Size: L"])
// 	Price            string   `bson:"price,omitempty" json:"price,omitempty"`                       // Price for the variant (optional)
// 	Stock            int      `bson:"stock,omitempty" json:"stock,omitempty"`                       // Stock count for the variant
// 	SKU              string   `bson:"sku,omitempty" json:"sku,omitempty"`                           // SKU for the variant (optional)
// 	MainImage        string   `bson:"mainImage,omitempty" json:"mainImage,omitempty"`               // Main image for the variant (optional)
// 	AdditionalImages []string `bson:"additionalImages,omitempty" json:"additionalImages,omitempty"` // Additional images for the variant
// }

// Bulk Discount Model for handling pricing tiers based on quantity
// type BulkDiscount struct {
// 	MinQuantity        int     `bson:"minQuantity" json:"minQuantity"`               // Minimum quantity for the discount
// 	DiscountPercentage float64 `bson:"discountPercentage" json:"discountPercentage"` // Discount percentage for the given quantity
// }

// Loyalty Pricing Model for handling special pricing based on membership
// type LoyaltyPricing struct {
// 	LoyaltyLevel       string  `bson:"loyaltyLevel" json:"loyaltyLevel"`             // Loyalty level (e.g., Bronze, Silver, Gold)
// 	DiscountPercentage float64 `bson:"discountPercentage" json:"discountPercentage"` // Discount percentage for that loyalty level
// 	Price              float64 `bson:"price" json:"price"`                           // Price for the loyalty level
// }
