package utils

import (
	"fmt"
	"strings"
	"time"

	"github.com/dukannwalaa/customer-api/models"
)

// generateSKU generates a unique SKU for the product
func GenerateSKU(product models.Product) string {
	// Example SKU pattern: ProductName-Unit-Timestamp
	// Ensure the product name is URL-safe and uppercase for uniformity

	sku := fmt.Sprintf("%s-%s-%d", sanitizeProductName(product.Name), product.Unit, time.Now().UnixMilli())
	return sku
}

// sanitizeProductName removes non-alphanumeric characters and makes the name uppercase for consistency
func sanitizeProductName(name string) string {
	// Remove spaces, replace with underscores, and convert to uppercase (you can add more sanitization if needed)
	// Example: "Nourish Arhar Dal 1KG" -> "NOURISH_ARHAR_DAL_1KG"
	// You can also customize this function based on your SKU naming conventions.
	sanitized := name
	// Replace spaces with underscores (optional)
	sanitized = strings.ReplaceAll(sanitized, " ", "_")
	// Convert to uppercase
	sanitized = strings.ToUpper(sanitized)
	// Add more sanitization rules as needed
	return sanitized
}
