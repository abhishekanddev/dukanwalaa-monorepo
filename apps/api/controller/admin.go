package controller

import (
	"time"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

// AdminDashboardSummary provides aggregated data for the admin dashboard
func AdminDashboardSummary(c *fiber.Ctx) error {
	ctx := c.Context()

	// Total orders count
	totalOrders, err := initializers.OrderCollection().CountDocuments(ctx, bson.M{})
	if err != nil {
		logger.LogError("Error counting total orders", err)
		return utils.SendResponse(c, false, "Error counting total orders", nil, fiber.StatusInternalServerError)
	}

	// Total customers count
	totalCustomers, err := initializers.CustomerData().CountDocuments(ctx, bson.M{})
	if err != nil {
		logger.LogError("Error counting total customers", err)
		return utils.SendResponse(c, false, "Error counting total customers", nil, fiber.StatusInternalServerError)
	}

	// Total vendors count
	totalVendors, err := initializers.VendorCollection().CountDocuments(ctx, bson.M{})
	if err != nil {
		logger.LogError("Error counting total vendors", err)
		return utils.SendResponse(c, false, "Error counting total vendors", nil, fiber.StatusInternalServerError)
	}

	// Total unique products by SKU count
	uniqueProductsPipeline := mongo.Pipeline{
		{{"$group", bson.D{{"_id", "$sku"}}}},
		{{"$count", "count"}},
	}
	cursor, err := initializers.ProductCollection().Aggregate(ctx, uniqueProductsPipeline)
	if err != nil {
		logger.LogError("Error aggregating unique products", err)
		return utils.SendResponse(c, false, "Error aggregating unique products", nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(ctx)

	var uniqueProductsResult []bson.M
	if err := cursor.All(ctx, &uniqueProductsResult); err != nil {
		logger.LogError("Error reading unique products aggregation result", err)
		return utils.SendResponse(c, false, "Error reading unique products aggregation result", nil, fiber.StatusInternalServerError)
	}

	totalUniqueProducts := int64(0)
	if len(uniqueProductsResult) > 0 {
		if count, ok := uniqueProductsResult[0]["count"].(int32); ok {
			totalUniqueProducts = int64(count)
		} else if count64, ok := uniqueProductsResult[0]["count"].(int64); ok {
			totalUniqueProducts = count64
		}
	}

	// Calculate total order amount this month
	now := time.Now()
	firstOfMonth := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, now.Location())
	firstOfMonthUnix := firstOfMonth.UnixMilli()

	orderAmountPipeline := mongo.Pipeline{
		{{"$match", bson.D{{"createdAt", bson.D{{"$gte", firstOfMonthUnix}}}}}},
		{{"$group", bson.D{{"_id", nil}, {"totalAmount", bson.D{{"$sum", "$totalAmount"}}}}}},
	}
	cursor2, err := initializers.OrderCollection().Aggregate(ctx, orderAmountPipeline)
	if err != nil {
		logger.LogError("Error aggregating order amount this month", err)
		return utils.SendResponse(c, false, "Error aggregating order amount this month", nil, fiber.StatusInternalServerError)
	}
	defer cursor2.Close(ctx)

	var orderAmountResult []bson.M
	if err := cursor2.All(ctx, &orderAmountResult); err != nil {
		logger.LogError("Error reading order amount aggregation result", err)
		return utils.SendResponse(c, false, "Error reading order amount aggregation result", nil, fiber.StatusInternalServerError)
	}

	totalOrderAmountThisMonth := float64(0)
	if len(orderAmountResult) > 0 {
		if total, ok := orderAmountResult[0]["totalAmount"].(float64); ok {
			totalOrderAmountThisMonth = total
		}
	}

	// Calculate average order value (integer)
	averageOrderValue := int64(0)
	if totalOrders > 0 {
		averageOrderValue = int64(totalOrderAmountThisMonth / float64(totalOrders))
	}

	// Total completed orders count
	completedOrdersCount, err := initializers.OrderCollection().CountDocuments(ctx, bson.M{"orderStatus": "COMPLETED"})
	if err != nil {
		logger.LogError("Error counting completed orders", err)
		return utils.SendResponse(c, false, "Error counting completed orders", nil, fiber.StatusInternalServerError)
	}

	// Prepare response data
	responseData := fiber.Map{
		"totalOrders":               totalOrders,
		"totalCustomers":            totalCustomers,
		"totalVendors":              totalVendors,
		"totalUniqueProducts":       totalUniqueProducts,
		"totalOrderAmountThisMonth": totalOrderAmountThisMonth,
		"averageOrderValue":         averageOrderValue,
		"completedOrdersCount":      completedOrdersCount,
	}

	return utils.SendResponse(c, true, "Admin dashboard summary fetched successfully", responseData, fiber.StatusOK)
}

// FetchAllVendors retrieves all vendors from the database
func FetchAllVendors(c *fiber.Ctx) error {
	var vendors []models.Vendor

	// Query the vendors collection
	cursor, err := initializers.VendorCollection().Find(c.Context(), bson.M{})
	if err != nil {
		logger.LogError("Error fetching vendors", err)
		return utils.SendResponse(c, false, "Error fetching vendors", nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	// Decode the cursor into the vendors slice
	if err := cursor.All(c.Context(), &vendors); err != nil {
		logger.LogError("Error processing vendors data", err)
		return utils.SendResponse(c, false, "Error processing vendors data", nil, fiber.StatusInternalServerError)
	}

	if len(vendors) == 0 {
		logger.LogInfo("No vendors found")
		return utils.SendResponse(c, false, "No vendors found", nil, fiber.StatusNoContent)
	}

	// Create a slice to hold filtered vendor data
	var filteredVendors []interface{}

	// Filter out empty fields for each vendor
	for _, vendor := range vendors {
		filteredVendor, err := service.FilterNonEmptyFields(vendor)
		if err != nil {
			logger.LogError("Error filtering vendor fields", err)
			return utils.SendResponse(c, false, "Error processing vendor data", nil, fiber.StatusInternalServerError)
		}
		filteredVendors = append(filteredVendors, filteredVendor)
	}

	logger.LogInfo("Vendors fetched successfully")
	return utils.SendResponse(c, true, "Vendors fetched successfully", filteredVendors, fiber.StatusOK)
}




func FetchAllCustomers(c *fiber.Ctx) error {

	// Parse pagination parameters
	page := c.QueryInt("page", 1)
	limit := c.QueryInt("limit", 10)
	sortBy := c.Query("sortBy", "createdAt")
	sortOrder := c.Query("order", "desc")
	vendorId := c.Query("vendorId", "")
	// Parse filter parameters
	search := c.Query("search", "")

	// Validate pagination parameters
	if page < 1 {
		logger.LogError("Invalid page number", nil)
		return utils.SendResponse(c, false, "Page number must be greater than 0", nil, fiber.StatusBadRequest)
	}
	if limit < 1 || limit > 100 {
		logger.LogError("Invalid limit value", nil)
		return utils.SendResponse(c, false, "Limit must be between 1 and 100", nil, fiber.StatusBadRequest)
	}

	// vendorID is optional, if provided, filter by vendor ID
	var filter bson.M
	if vendorId != "" {
		filter = bson.M{"vendorId": vendorId}
	} else {
		filter = bson.M{} // No filter, fetch all customers
	}

	// If search query is provided, add it to the filter
	if search != "" {
		filter["$or"] = []bson.M{
			{"name": bson.M{"$regex": search, "$options": "i"}},   // Case-insensitive search in name
			{"mobile": bson.M{"$regex": search, "$options": "i"}}, // Case-insensitive search in mobile
			{"email": bson.M{"$regex": search, "$options": "i"}},  // Case-insensitive search in email
		}
	}

	// Set up sorting
	sort := bson.D{{sortBy, 1}} // Default to ascending order
	if sortOrder == "desc" {
		sort = bson.D{{sortBy, -1}} // Change to descending order if specified
	}

	// Set up pagination
	skip := (page - 1) * limit

	// Set the options for the query
	options := options.Find().
		SetSort(sort).
		SetSkip(int64(skip)).
		SetLimit(int64(limit))

	collection := initializers.CustomerData()

	// Get total count of customers matching the filter
	totalCount, err := collection.CountDocuments(c.Context(), filter)
	if err != nil {
		logger.LogError("Error counting customers", err)
		return utils.SendResponse(c, false, "Error counting customers", nil, fiber.StatusInternalServerError)
	}

	// Query the customers collection with pagination options
	cursor, err := collection.Find(c.Context(), filter, options)
	if err != nil {
		logger.LogError("Error fetching customers", err)
		return utils.SendResponse(c, false, "Error fetching customers", nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	var customers []models.Customer
	// Decode the cursor into the customers slice
	err = cursor.All(c.Context(), &customers)
	if err != nil {
		logger.LogError("Error decoding customers", err)
		return utils.SendResponse(c, false, "Error decoding customers", nil, fiber.StatusInternalServerError)
	}

	// If no customers found, return a no content response
	if len(customers) == 0 {
		logger.LogInfo("No customers found", nil)
		return utils.SendResponse(c, false, "No customers found", nil, fiber.StatusNoContent)
	}

	// Calculate total pages
	totalPages := int(totalCount) / limit
	if int(totalCount)%limit != 0 {
		totalPages++
	}

	// Build pagination metadata
	metadata := models.Metadata{
		CurrentPage:  page,
		TotalPages:   totalPages,
		TotalItems:   totalCount,
		ItemsPerPage: limit,
		HasNextPage:  page < totalPages,
		HasPrevPage:  page > 1,
	}

	// Build filters struct
	filters := models.Filters{
		Search: search,
	}

	// Build sorting struct
	sorting := models.Sorting{
		Field: sortBy,
		Order: sortOrder,
	}

	// Build pagination response
	paginationResponse := models.PaginationResponse{
		Data:     customers,
		Metadata: metadata,
		Filters:  filters,
		Sorting:  sorting,
	}

	// Log the successful retrieval of customers
	logger.LogInfo("Customers retrieved successfully", nil)

	// Return the paginated list of customers
	return utils.SendResponse(c, true, "Customers retrieved successfully", paginationResponse, fiber.StatusOK)
}
