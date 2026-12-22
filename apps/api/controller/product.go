package controller

import (
	"context"
	"fmt"
	"math"
	"net/http"
	"strings"
	"time"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

// GetProductByID retrieves a product by its ID
func GetProductByID(c *fiber.Ctx) error {
	productID := c.Params("productId")

	objectID, err := primitive.ObjectIDFromHex(productID)
	if err != nil {
		logger.LogError("Invalid product ID format", err)
		return utils.SendResponse(c, false, "Invalid product ID format", nil, http.StatusBadRequest)
	}

	var product models.Product
	err = initializers.ProductCollection().FindOne(c.Context(), bson.M{"_id": objectID}).Decode(&product)
	if err != nil {
		if err == mongo.ErrNoDocuments {
			logger.LogInfo("Product not found", map[string]interface{}{"productId": err})
			return utils.SendResponse(c, false, "Product not found", nil, fiber.StatusNoContent)
		}
		logger.LogError("Error fetching product", err)
		return utils.SendResponse(c, false, "Error fetching product", nil, http.StatusInternalServerError)
	}

	logger.LogInfo("Product fetched successfully", map[string]interface{}{"productId": productID})
	return utils.SendResponse(c, true, "Product fetched successfully", product, http.StatusOK)
}

// GetProductsByIDs retrieves multiple products by their IDs
func GetProductsByIDs(c *fiber.Ctx) error {
	var request struct {
		ProductIDs []string `json:"productIds" binding:"required"`
	}

	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	var objectIDs []primitive.ObjectID
	for _, id := range request.ProductIDs {
		objectID, err := primitive.ObjectIDFromHex(id)
		if err != nil {
			logger.LogError("Invalid product ID format", err)
			return utils.SendResponse(c, false, "Invalid product ID format", nil, http.StatusBadRequest)
		}
		objectIDs = append(objectIDs, objectID)
	}

	var products []models.Product
	cursor, err := initializers.ProductCollection().Find(c.Context(), bson.M{"_id": bson.M{"$in": objectIDs}})
	if err != nil {
		logger.LogError("Error fetching products", err)
		return utils.SendResponse(c, false, "Error fetching products", nil, http.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	if err = cursor.All(c.Context(), &products); err != nil {
		logger.LogError("Error processing products data", err)
		return utils.SendResponse(c, false, "Error processing products data", nil, http.StatusInternalServerError)
	}

	if len(products) == 0 {
		logger.LogInfo("No products found")
		return utils.SendResponse(c, false, "No products found", nil, http.StatusOK)
	}

	logger.LogInfo("Products fetched successfully")
	return utils.SendResponse(c, true, "Products fetched successfully", products, http.StatusOK)
}

// SearchProductsByName searches for products by name
func SearchProductsByName(c *fiber.Ctx) error {
	vendorId := c.Params("vendorId")
	name := c.Params("name")
	if name == "" && vendorId == "" {
		logger.LogError("Name and Vendor Id is required", nil)
		return utils.SendResponse(c, false, "Name and Vendor Id is required", nil, http.StatusBadRequest)
	}

	filter := bson.M{"name": bson.M{"$regex": name, "$options": "i"}, "vendorId": vendorId}
	var products []models.Product
	cursor, err := initializers.ProductCollection().Find(c.Context(), filter)
	if err != nil {
		logger.LogError("Error fetching products by name", err)
		return utils.SendResponse(c, false, "Error fetching products by name", nil, http.StatusBadRequest)
	}
	defer cursor.Close(c.Context())

	if err := cursor.All(c.Context(), &products); err != nil {
		logger.LogError("Error processing products data", err)
		return utils.SendResponse(c, false, "Error processing products data", nil, http.StatusBadRequest)
	}

	if len(products) == 0 {
		logger.LogInfo("No products found for the given name", map[string]interface{}{"name": name})
		return utils.SendResponse(c, false, "No products found", nil, fiber.StatusNoContent)
	}

	logger.LogInfo("Products fetched successfully by name", map[string]interface{}{"name": name})
	return utils.SendResponse(c, true, "Products fetched successfully", products, http.StatusOK)
}

// CreateProduct creates a new product
func CreateProduct(c *fiber.Ctx) error {
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor Id not find", err)
		return utils.SendResponse(c, false, "unable to find userid", nil, fiber.StatusBadRequest)
	}
	var product models.Product
	if err := c.BodyParser(&product); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	// Set the creation and update timestamps for the product
	product.CreatedAt = time.Now().UnixMilli()
	product.UpdatedAt = time.Now().UnixMilli()

	// Set the mainImageUrl to the first image in the images array
	if len(product.Images) > 0 {
		product.MainImageURL = product.Images[0]
	}

	// Generate a unique SKU for the product only if it is not provided
	if product.SKU == "" {
		product.SKU = utils.GenerateSKU(product)
	}
	product.IsActive = true
	product.VendorId = vendorId

	// 🆕 Ensure attributes map exists
	if product.Attributes == nil {
		product.Attributes = make(map[string]string)
	}

	// 🆕 Add Return Policy if missing
	if _, exists := product.Attributes["Return Policy"]; !exists {
		product.Attributes["Return Policy"] = "This item is eligible for return within 24 hours of delivery in case of damage, defect, or incorrect item. Item must be sealed/unopened/unused and in original condition."
	}

	// 🆕 Add Disclaimer if missing
	if _, exists := product.Attributes["Disclaimer"]; !exists {
		product.Attributes["Disclaimer"] = "Product images are for illustration purposes only; actual product may vary. Prices, availability, and offers are subject to change without prior notice. Always check packaging and expiry date before use."
	}


	// Insert the product into the database
	result, err := initializers.ProductCollection().InsertOne(c.Context(), product)
	if err != nil {
		logger.LogError("Error creating product", err)
		return utils.SendResponse(c, false, "Error creating product", nil, http.StatusInternalServerError)
	}

	// Get the inserted product's ObjectID and update the product's ID field
	if objectID, ok := result.InsertedID.(primitive.ObjectID); ok {
		product.ID = objectID.Hex()
	}

	// Filter non-empty fields before sending the response (optional)
	filteredProduct, err := service.FilterNonEmptyFields(product)
	if err != nil {
		logger.LogError("Error filtering product fields", err)
		return utils.SendResponse(c, false, "Error processing product data", nil, http.StatusInternalServerError)
	}

	// Log the successful creation of the product
	logger.LogInfo("Product created successfully", map[string]interface{}{"product": product})

	// Send a success response with the created product data
	return utils.SendResponse(c, true, "Product created successfully", filteredProduct, http.StatusCreated)
}

// AddBulkProduct creates multiple new products in the database
func AddBulkProduct(c *fiber.Ctx) error {

	// Get Vendor ID from token
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, "Unable to find vendor ID", nil, fiber.StatusBadRequest)
	}

	// Parse request body into products slice
	var products []models.Product
	if err := c.BodyParser(&products); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	var insertedProducts []models.Product

	for _, product := range products {
		// Validate required fields
		if product.Name == "" || product.Price == "" || len(product.Images) == 0 {
			logger.LogError("Missing required product fields", nil)
			return utils.SendResponse(c, false, "Missing required product fields", nil, http.StatusBadRequest)
		}

		product.VendorId = vendorId
		// Remove the ID field to allow MongoDB to auto-generate it
		product.ID = ""

		// Generate a unique SKU for the product if it is not provided
		if product.SKU == "" {
			product.SKU = utils.GenerateSKU(product)
		}

		// Set the creation and update timestamps for the product
		product.CreatedAt = time.Now().UnixMilli()
		product.UpdatedAt = time.Now().UnixMilli()

		// Insert the product into the database
		result, err := initializers.ProductCollection().InsertOne(c.Context(), product)
		if err != nil {
			logger.LogError("Error creating product", err)
			return utils.SendResponse(c, false, "Error creating product", nil, http.StatusInternalServerError)
		}

		// Get the inserted product's ObjectID and update the product's ID field
		if objectID, ok := result.InsertedID.(primitive.ObjectID); ok {
			product.ID = objectID.Hex()
		}

		insertedProducts = append(insertedProducts, product)
	}

	logger.LogInfo("Products processed successfully", map[string]any{"products": insertedProducts})
	return utils.SendResponse(c, true, "Products processed successfully", insertedProducts, http.StatusCreated)
}

// UpdateProduct updates an existing product
func UpdateProduct(c *fiber.Ctx) error {
	// Extract vendor ID from the token
	vendorId, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || vendorId == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	// Parse the incoming product data
	var updatedProduct models.Product
	if err := c.BodyParser(&updatedProduct); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	// Validate required fields
	if updatedProduct.Name == "" || updatedProduct.Price == "" || updatedProduct.DiscountPrice == "" || updatedProduct.Description == "" || updatedProduct.Unit == "" ||
		len(updatedProduct.Images) == 0 || len(updatedProduct.CategoryIDs) == 0 {
		logger.LogInfo("Validation failed for product update", map[string]interface{}{
			"name":  updatedProduct.Name,
			"price": updatedProduct.Price,
		})
		return utils.SendResponse(c, false, "Please fill all required details", nil, http.StatusBadRequest)
	}

	// Set update timestamp
	updatedProduct.UpdatedAt = time.Now().UnixMilli()

	// Ensure immutable fields are not updated
	objectID, _ := primitive.ObjectIDFromHex(updatedProduct.ID)
	immutableFields := bson.M{
		"_id":      objectID,
		"vendorId": vendorId,
	}
	updateFields := bson.M{"$set": bson.M{
		"name":          updatedProduct.Name,
		"description":   updatedProduct.Description,
		"categoryIds":   updatedProduct.CategoryIDs,
		"price":         updatedProduct.Price,
		"discountPrice": updatedProduct.DiscountPrice,
		"stock":         updatedProduct.Stock,
		"images":        updatedProduct.Images,
		"taxRate":       updatedProduct.TaxRate,
		"updatedAt":     updatedProduct.UpdatedAt,
		"attributes":    updatedProduct.Attributes,
		"mainImageUrl":  updatedProduct.Images[0],
		"unit":          updatedProduct.Unit,
	}}

	// Perform the update operation
	result, err := initializers.ProductCollection().UpdateOne(
		c.Context(),
		immutableFields,
		updateFields,
	)
	if err != nil {
		logger.LogError("Error updating product", err)
		return utils.SendResponse(c, false, "Error updating product", nil, http.StatusInternalServerError)
	}

	// Check if any document was actually modified
	if result.ModifiedCount == 0 {
		logger.LogInfo("Unauthorized or no product found", map[string]interface{}{

			"vendorId": vendorId,
		})
		return utils.SendResponse(c, false, "Product not found or you don't have permission to update it", nil, http.StatusUnauthorized)
	}

	logger.LogInfo("Product updated successfully", map[string]interface{}{"vendorId": vendorId})

	//Update Dashboard Products
	syncDashboardProducts(updatedProduct)

	// Send a success response with the updated product data
	return utils.SendResponse(c, true, "Product updated successfully", updatedProduct, http.StatusOK)
}

func syncDashboardProducts(updatedProduct models.Product) {
	// Get the current user's dashboard products collection
	dashboardProducts := initializers.DashboardCollection()
	// Filter the products to only include the updated product
	filter := bson.M{"products._id": updatedProduct.ID}
	// Prepare the update operation to set the updated product
	update := bson.M{
		"$set": bson.M{
			"products.$.name":          updatedProduct.Name,
			"products.$.description":   updatedProduct.Description,
			"products.$.price":         updatedProduct.Price,
			"products.$.discountPrice": updatedProduct.DiscountPrice,
			"products.$.stock":         updatedProduct.Stock,
			"products.$.mainImageUrl":  updatedProduct.Images[0],
			"products.$.taxRate":       updatedProduct.TaxRate,
			"products.$.updatedAt":     updatedProduct.UpdatedAt, // Moved inside
			"products.$.isActive":      updatedProduct.IsActive,
			"products.$.unit":          updatedProduct.Unit,
			"products.$.productType":   updatedProduct.ProductType,
		},
	}

	_, err := dashboardProducts.UpdateMany(context.Background(), filter, update)
	if err != nil {
		logger.LogError("Error syncing dashboard products", err)
	}
}

// DeleteProduct deletes a product by its ID
func DeleteProduct(c *fiber.Ctx) error {
	productID := c.Params("id")
	objectID, err := primitive.ObjectIDFromHex(productID)
	if err != nil {
		logger.LogError("Invalid product ID format", err)
		return utils.SendResponse(c, false, "Invalid product ID format", nil, http.StatusBadRequest)
	}

	_, err = initializers.ProductCollection().DeleteOne(c.Context(), bson.M{"_id": objectID})
	if err != nil {
		logger.LogError("Error deleting product", err)
		return utils.SendResponse(c, false, "Error deleting product", nil, http.StatusInternalServerError)
	}

	// Remove product from DashboardProducts array inside Dashboard
	filter := bson.M{"products._id": productID} // Find dashboards containing this product
	update := bson.M{
		"$pull": bson.M{"products": bson.M{"_id": productID}}, // Remove matching product from array
	}

	_, err = initializers.DashboardCollection().UpdateMany(c.Context(), filter, update)
	if err != nil {
		logger.LogError("Error removing product from dashboards", err)
		return utils.SendResponse(c, false, "Error updating dashboards", nil, http.StatusInternalServerError)
	}

	logger.LogInfo("Product deleted successfully", map[string]interface{}{"id": productID})
	return utils.SendResponse(c, true, "Product deleted successfully", nil, http.StatusNoContent)
}

func BulkDeleteProduct(c *fiber.Ctx) error {
	// Initialize a slice to hold product IDs for deletion
	var productIDs []string

	// Parse the request body to get the list of product IDs
	if err := c.BodyParser(&productIDs); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	// Check if the product IDs slice is empty
	if len(productIDs) == 0 {
		return utils.SendResponse(c, false, "No product IDs provided", nil, http.StatusBadRequest)
	}

	// Prepare the filter to delete products by their IDs
	filter := bson.M{"_id": bson.M{"$in": productIDs}}

	// Perform the bulk deletion using the filter
	result, err := initializers.ProductCollection().DeleteMany(c.Context(), filter)
	if err != nil {
		logger.LogError("Error deleting products", err)
		return utils.SendResponse(c, false, "Error deleting products", nil, http.StatusInternalServerError)
	}

	// Log the successful deletion
	logger.LogInfo("Products deleted successfully", map[string]interface{}{"deletedCount": result.DeletedCount})

	// Send a success response with the count of deleted products
	return utils.SendResponse(c, true, fmt.Sprintf("%d products deleted successfully", result.DeletedCount), nil, http.StatusOK)
}

// All product by vendorId
func FetchProductListByVendor(c *fiber.Ctx) error {
	// Get vendor ID from token
	vendorId, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || vendorId == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	// Parse pagination parameters
	page := c.QueryInt("page", 1)
	limit := c.QueryInt("limit", 10)
	sortBy := c.Query("sortBy", "createdAt")
	sortOrder := c.Query("order", "desc")

	// Parse filter parameters
	search := c.Query("search", "")
	categoryIds := c.Query("categoryIds", "") // Can be comma-separated list of category IDs
	minPrice := c.QueryFloat("minPrice", 0)
	maxPrice := c.QueryFloat("maxPrice", 0)
	// isActive := c.QueryBool("isActive", true)

	// Validate pagination parameters
	if page < 1 {
		logger.LogError("Invalid page number", nil)
		return utils.SendResponse(c, false, "Page number must be greater than 0", nil, http.StatusBadRequest)
	}
	if limit < 1 || limit > 100 {
		logger.LogError("Invalid limit value", nil)
		return utils.SendResponse(c, false, "Limit must be between 1 and 100", nil, http.StatusBadRequest)
	}

	// Build filter
	filter := bson.M{"vendorId": vendorId}

	// Add search filter if provided
	if search != "" {
		filter["$or"] = []bson.M{
			{"name": bson.M{"$regex": search, "$options": "i"}},
			{"description": bson.M{"$regex": search, "$options": "i"}},
			{"sku": bson.M{"$regex": search, "$options": "i"}},
		}
	}

	// Add category filter if provided
	if categoryIds != "" {
		categories := strings.Split(categoryIds, ",")
		if len(categories) > 0 {
			filter["categoryIds"] = bson.M{"$in": categories}
		}
	}

	// Add price range filter if provided
	if minPrice > 0 || maxPrice > 0 {
		priceFilter := bson.M{}
		if minPrice > 0 {
			priceFilter["$gte"] = minPrice
		}
		if maxPrice > 0 {
			priceFilter["$lte"] = maxPrice
		}
		filter["price"] = priceFilter
	}

	// Add isActive filter
	// filter["isActive"] = isActive

	// Calculate skip value for pagination
	skip := (page - 1) * limit

	// Validate sort field
	validSortFields := map[string]bool{
		"createdAt": true,
		"name":      true,
		"price":     true,
		"stock":     true,
		"updatedAt": true,
	}
	if !validSortFields[sortBy] {
		sortBy = "createdAt"
	}

	// Set sort order
	sortValue := 1
	if sortOrder == "desc" {
		sortValue = -1
	}

	// Get total count for pagination
	totalCount, err := initializers.ProductCollection().CountDocuments(c.Context(), filter)
	if err != nil {
		logger.LogError("Error counting products", err)
		return utils.SendResponse(c, false, "Error counting products", nil, http.StatusInternalServerError)
	}

	// Execute query with pagination and sorting
	findOptions := options.Find().
		SetSort(bson.D{{Key: sortBy, Value: sortValue}}).
		SetSkip(int64(skip)).
		SetLimit(int64(limit))

	cursor, err := initializers.ProductCollection().Find(c.Context(), filter, findOptions)
	if err != nil {
		logger.LogError("Error fetching products", err)
		return utils.SendResponse(c, false, "Error fetching products", nil, http.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	var products []models.Product
	if err := cursor.All(c.Context(), &products); err != nil {
		logger.LogError("Error processing products data", err)
		return utils.SendResponse(c, false, "Error processing products data", nil, http.StatusInternalServerError)
	}

	// Calculate pagination metadata
	totalPages := int(math.Ceil(float64(totalCount) / float64(limit)))
	hasNextPage := page < totalPages
	hasPrevPage := page > 1

	// Prepare response
	response := fiber.Map{
		"products": products,
		"metadata": fiber.Map{
			"currentPage":  page,
			"totalPages":   totalPages,
			"totalItems":   totalCount,
			"itemsPerPage": limit,
			"hasNextPage":  hasNextPage,
			"hasPrevPage":  hasPrevPage,
		},
		"filters": fiber.Map{
			"search":      search,
			"categoryIds": categoryIds,
			"minPrice":    minPrice,
			"maxPrice":    maxPrice,
			// "isActive":    isActive,
		},
		"sorting": fiber.Map{
			"field": sortBy,
			"order": sortOrder,
		},
	}

	// Log success with metadata
	logger.LogInfo("Products fetched successfully", map[string]interface{}{
		"vendorId":    vendorId,
		"page":        page,
		"limit":       limit,
		"totalItems":  totalCount,
		"totalPages":  totalPages,
		"resultCount": len(products),
	})

	if len(products) == 0 {
		return utils.SendResponse(c, true, "No products found", response, http.StatusOK)
	}

	return utils.SendResponse(c, true, "Products fetched successfully", response, http.StatusOK)
}

// All product by Customer
func FetchProductListByCustomer(c *fiber.Ctx) error {

	// Parse pagination parameters
	page := c.QueryInt("page", 1)
	limit := c.QueryInt("limit", 10)
	sortBy := c.Query("sortBy", "createdAt")
	sortOrder := c.Query("order", "desc")
	vendorId := c.Query("vendorId", "")

	if vendorId == "" {
		logger.LogError("Vendor ID not found", nil)
		return utils.SendResponse(c, false, "Vendor ID is required", nil, http.StatusBadRequest)

	}

	// Parse filter parameters
	search := c.Query("search", "")
	categoryIds := c.Query("categoryIds", "") // Can be comma-separated list of category IDs
	minPrice := c.QueryFloat("minPrice", 0)
	maxPrice := c.QueryFloat("maxPrice", 0)
	isActive := c.QueryBool("isActive", true)

	// Validate pagination parameters
	if page < 1 {
		logger.LogError("Invalid page number", nil)
		return utils.SendResponse(c, false, "Page number must be greater than 0", nil, http.StatusBadRequest)
	}
	if limit < 1 || limit > 100 {
		logger.LogError("Invalid limit value", nil)
		return utils.SendResponse(c, false, "Limit must be between 1 and 100", nil, http.StatusBadRequest)
	}

	// Build filter
	filter := bson.M{"vendorId": vendorId}

	// Add search filter if provided
	if search != "" {
		filter["$or"] = []bson.M{
			{"name": bson.M{"$regex": search, "$options": "i"}},
			{"description": bson.M{"$regex": search, "$options": "i"}},
			{"sku": bson.M{"$regex": search, "$options": "i"}},
		}
	}

	// Add category filter if provided
	if categoryIds != "" {
		categories := strings.Split(categoryIds, ",")
		if len(categories) > 0 {
			filter["categoryIds"] = bson.M{"$in": categories}
		}
	}

	// Add price range filter if provided
	if minPrice > 0 || maxPrice > 0 {
		priceFilter := bson.M{}
		if minPrice > 0 {
			priceFilter["$gte"] = minPrice
		}
		if maxPrice > 0 {
			priceFilter["$lte"] = maxPrice
		}
		filter["price"] = priceFilter
	}

	// Add isActive filter
	filter["isActive"] = isActive

	// Calculate skip value for pagination
	skip := (page - 1) * limit

	// Validate sort field
	validSortFields := map[string]bool{
		"createdAt": true,
		"name":      true,
		"price":     true,
		"stock":     true,
		"updatedAt": true,
	}
	if !validSortFields[sortBy] {
		sortBy = "createdAt"
	}

	// Set sort order
	sortValue := 1
	if sortOrder == "desc" {
		sortValue = -1
	}

	// Get total count for pagination
	totalCount, err := initializers.ProductCollection().CountDocuments(c.Context(), filter)
	if err != nil {
		logger.LogError("Error counting products", err)
		return utils.SendResponse(c, false, "Error counting products", nil, http.StatusInternalServerError)
	}

	// Execute query with pagination and sorting
	findOptions := options.Find().
		SetSort(bson.D{{Key: sortBy, Value: sortValue}}).
		SetSkip(int64(skip)).
		SetLimit(int64(limit))

	cursor, err := initializers.ProductCollection().Find(c.Context(), filter, findOptions)
	if err != nil {
		logger.LogError("Error fetching products", err)
		return utils.SendResponse(c, false, "Error fetching products", nil, http.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	var products []models.Product
	if err := cursor.All(c.Context(), &products); err != nil {
		logger.LogError("Error processing products data", err)
		return utils.SendResponse(c, false, "Error processing products data", nil, http.StatusInternalServerError)
	}

	// Calculate pagination metadata
	totalPages := int(math.Ceil(float64(totalCount) / float64(limit)))
	hasNextPage := page < totalPages
	hasPrevPage := page > 1

	// Prepare response
	response := fiber.Map{
		"products": products,
		"metadata": fiber.Map{
			"currentPage":  page,
			"totalPages":   totalPages,
			"totalItems":   totalCount,
			"itemsPerPage": limit,
			"hasNextPage":  hasNextPage,
			"hasPrevPage":  hasPrevPage,
		},
		"filters": fiber.Map{
			"search":      search,
			"categoryIds": categoryIds,
			"minPrice":    minPrice,
			"maxPrice":    maxPrice,
			"isActive":    isActive,
		},
		"sorting": fiber.Map{
			"field": sortBy,
			"order": sortOrder,
		},
	}

	// Log success with metadata
	logger.LogInfo("Products fetched successfully", map[string]interface{}{
		"vendorId":    vendorId,
		"page":        page,
		"limit":       limit,
		"totalItems":  totalCount,
		"totalPages":  totalPages,
		"resultCount": len(products),
	})

	if len(products) == 0 {
		return utils.SendResponse(c, true, "No products found", response, http.StatusOK)
	}

	return utils.SendResponse(c, true, "Products fetched successfully", response, http.StatusOK)
}

func ModifyProductStatus(c *fiber.Ctx) error {

	vendorId, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || vendorId == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	// Get product ID from URL parameter
	type UpdateProductAvailabilityRequest struct {
		ProductID string `json:"productId" validate:"required"`
		IsActive  bool   `json:"isActive"`
	}

	var request UpdateProductAvailabilityRequest
	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	objectID, err := primitive.ObjectIDFromHex(request.ProductID)
	if err != nil {
		logger.LogError("Invalid product ID format", err)
		return utils.SendResponse(c, false, "Invalid product ID format", nil, fiber.StatusBadRequest)
	}

	update := bson.M{"$set": bson.M{"isActive": request.IsActive, "updatedAt": time.Now().UnixMilli()}}
	result, err := initializers.ProductCollection().UpdateOne(c.Context(), bson.M{"_id": objectID, "vendorId": vendorId}, update)
	if err != nil {
		logger.LogError("Error updating product availability", err)
		return utils.SendResponse(c, false, "Error updating product availability", nil, fiber.StatusInternalServerError)
	}

	if result.ModifiedCount == 0 {
		logger.LogInfo("Product not found or vendor mismatch", map[string]interface{}{"productId": request.ProductID, "vendorId": vendorId})
		return utils.SendResponse(c, false, "Product not found or you don't have permission to update it", nil, fiber.StatusNotFound)
	}

	//Update Dashboard Products
	//get product by product id
	var updatedProduct models.Product
	err = initializers.ProductCollection().FindOne(c.Context(), bson.M{"_id": objectID}).Decode(&updatedProduct)
	if err != nil {
		logger.LogError("Error fetching product", err)
		return utils.SendResponse(c, false, "Error fetching product", nil, fiber.StatusInternalServerError)
	}
	syncDashboardProducts(updatedProduct)

	logger.LogInfo("Product availability updated successfully", map[string]interface{}{"productId": request.ProductID})
	return utils.SendResponse(c, true, "Product availability updated successfully", nil, fiber.StatusOK)
}

func UpdateProductsCategory(c *fiber.Ctx) error {
	// Parse the incoming product data
	var request struct {
		ProductIDs  []string `json:"productIds" binding:"required"`
		CategoryIDs []string `json:"categoryIds" binding:"required"`
	}

	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	var objectIDs []primitive.ObjectID
	for _, id := range request.ProductIDs {
		objectID, err := primitive.ObjectIDFromHex(id)
		if err != nil {
			logger.LogError("Invalid product ID format", err)
			return utils.SendResponse(c, false, "Invalid product ID format", nil, http.StatusBadRequest)
		}
		objectIDs = append(objectIDs, objectID)
	}

	update := bson.M{"$set": bson.M{"categoryIds": request.CategoryIDs, "updatedAt": time.Now().UnixMilli()}}
	result, err := initializers.ProductCollection().UpdateMany(c.Context(), bson.M{"_id": bson.M{"$in": objectIDs}}, update)
	if err != nil {
		logger.LogError("Error updating product category", err)
		return utils.SendResponse(c, false, "Error updating product category", nil, http.StatusInternalServerError)
	}

	if result.ModifiedCount == 0 {
		logger.LogInfo("No products found for the given IDs", map[string]interface{}{"productIds": request.ProductIDs})
		return utils.SendResponse(c, false, "No products found for the given IDs", nil, http.StatusOK)
	}

	logger.LogInfo("Product category updated successfully", map[string]interface{}{"productIds": request.ProductIDs})
	return utils.SendResponse(c, true, "Product category updated successfully", nil, http.StatusOK)
}

func GetAllProducts(c *fiber.Ctx) error {
	// Get all products from the database
	cursor, err := initializers.ProductCollection().Find(c.Context(), bson.M{})
	if err != nil {
		logger.LogError("Error fetching products", err)
		return utils.SendResponse(c, false, "Error fetching products", nil, http.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	var products []models.Product
	if err := cursor.All(c.Context(), &products); err != nil {
		logger.LogError("Error parsing products", err)
		return utils.SendResponse(c, false, "Error parsing products", nil, http.StatusInternalServerError)
	}

	if len(products) == 0 {
		logger.LogInfo("No products found")
		return utils.SendResponse(c, false, "No products found", nil, http.StatusOK)
	}

	logger.LogInfo("Products fetched successfully")
	return utils.SendResponse(c, true, "Products fetched successfully", products, http.StatusOK)
}

func GetAllUniqueProducts(c *fiber.Ctx) error {
	name := c.Query("name", "")
	if name == "" {
		return utils.SendResponse(c, false, "No products found", nil, http.StatusOK)
	}

	pipeline := mongo.Pipeline{
		{{"$match", bson.D{
			{"name", bson.D{
				{"$regex", name},
				{"$options", "i"},
			}},
		}}},
		{{"$group", bson.D{
			{"_id", "$sku"},
			{"product", bson.D{{"$first", "$$ROOT"}}},
		}}},
		{{"$replaceRoot", bson.D{
			{"newRoot", "$product"},
		}}},
		{{"$limit", 10}},
	}

	cursor, err := initializers.ProductCollection().Aggregate(c.Context(), pipeline)
	if err != nil {
		logger.LogError("Error fetching products", err)
		return utils.SendResponse(c, false, "Error fetching products", nil, http.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	var results []bson.M
	if err := cursor.All(c.Context(), &results); err != nil {
		logger.LogError("Error parsing products", err)
		return utils.SendResponse(c, false, "Error parsing products", nil, http.StatusInternalServerError)
	}

	if len(results) == 0 {
		logger.LogInfo("No products found")
		return utils.SendResponse(c, false, "No products found", nil, http.StatusOK)
	}

	logger.LogInfo("Products fetched successfully")
	return utils.SendResponse(c, true, "Products fetched successfully", results, http.StatusOK)
}
