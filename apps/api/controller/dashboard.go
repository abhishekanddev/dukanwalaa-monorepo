package controller

import (
	"time"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
)

// CreateDashboard handles the creation of a new dashboard entry
func CreateDashboard(c *fiber.Ctx) error {
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusBadRequest)
	}

	var dashboard models.Dashboard

	// Parse the request body
	if err := c.BodyParser(&dashboard); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, utils.InvalidInputFormat, nil, fiber.StatusBadRequest)
	}

	// Set timestamps and vendor ID
	now := time.Now().UnixMilli()
	dashboard.CreatedAt = now
	dashboard.UpdatedAt = now
	dashboard.VendorID = vendorId

	// Create new dashboard entry
	_, err = initializers.DashboardCollection().InsertOne(c.Context(), dashboard)
	if err != nil {
		logger.LogError("Error creating dashboard", err)
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}

	logger.LogInfo("Dashboard created successfully", map[string]interface{}{"dashboard": dashboard})
	return utils.SendResponse(c, true, utils.DashboardCreatedSuccess, dashboard, fiber.StatusCreated)
}

// UpdateDashboard handles updating an existing dashboard entry
func UpdateDashboard(c *fiber.Ctx) error {

	var dashboard models.Dashboard

	// Parse the request body
	if err := c.BodyParser(&dashboard); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, utils.InvalidInputFormat, nil, fiber.StatusBadRequest)
	}
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusUnauthorized)
	}

	objID, _ := primitive.ObjectIDFromHex(dashboard.ID)
	filter := bson.M{
		"_id":      objID,
		"vendorId": vendorId,
	}

	// Update the dashboard
	updateFields := bson.M{"$set": bson.M{
		"title":     dashboard.Title,
		"products":  dashboard.Products,
		"updatedAt": time.Now().UnixMilli(),
	}}
	_, err = initializers.DashboardCollection().UpdateOne(c.Context(), filter, updateFields)
	if err != nil {
		logger.LogError("Error updating dashboard", err)
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}

	logger.LogInfo("Dashboard updated successfully", map[string]interface{}{"dashboard": dashboard})
	return utils.SendResponse(c, true, utils.DashboardUpdatedSuccess, nil, fiber.StatusOK)
}

// GetDashboard retrieves the dashboard data
func GetDashboard(c *fiber.Ctx) error {
	vendorId := c.Params("vendorId")
	if vendorId == "" {
		logger.LogError("Vendor ID not found", nil)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusBadRequest)
	}

	var dashboards []models.Dashboard
	filter := bson.M{"vendorId": vendorId}

	// Query the dashboards collection
	cursor, err := initializers.DashboardCollection().Find(c.Context(), filter)
	if err != nil {
		logger.LogError("Error fetching dashboards", err)
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	// Decode the cursor into the dashboards slice
	if err := cursor.All(c.Context(), &dashboards); err != nil {
		logger.LogError("Error processing dashboards data", err)
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}

	// Check if there are no dashboards
	if len(dashboards) == 0 {
		logger.LogInfo("No dashboards found")
		return utils.SendResponse(c, false, utils.DashboardNotFound, []models.Dashboard{}, fiber.StatusOK)
	}

	logger.LogInfo("Dashboards fetched successfully", map[string]interface{}{
		"count": len(dashboards),
	})

	//remove products from dashboard which are not active
	for i, dashboard := range dashboards {
		var products []models.DashboardProduct
		for _, product := range dashboard.Products {
			if product.IsActive {
				products = append(products, product)
			}
		}
		dashboards[i].Products = products
	}

	return utils.SendResponse(c, true, utils.DashboardFetchSuccess, dashboards, fiber.StatusOK)
}

// DeleteDashboard deletes a dashboard by vendor ID
func DeleteDashboard(c *fiber.Ctx) error {
	dashbboardId := c.Params("dashbboardId")

	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusUnauthorized)
	}

	objID, _ := primitive.ObjectIDFromHex(dashbboardId)
	filter := bson.M{
		"_id":      objID,
		"vendorId": vendorId,
	}

	result, err := initializers.DashboardCollection().DeleteOne(c.Context(), filter)
	if err != nil {
		logger.LogError("Error deleting dashboard", err)
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}

	if result.DeletedCount == 0 {
		logger.LogError("Dashboard not found", nil)
		return utils.SendResponse(c, false, utils.DashboardNotFound, nil, fiber.StatusNotFound)
	}

	logger.LogInfo("Dashboard deleted successfully")
	return utils.SendResponse(c, true, utils.DashboardDeletedSuccess, nil, fiber.StatusOK)
}
