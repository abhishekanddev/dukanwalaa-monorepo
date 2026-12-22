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
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

// CreateCategory handles the creation of a new category
func CreateCategory(c *fiber.Ctx) error {
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusBadRequest)
	}

	var category models.Category

	// Parse the request body
	if err := c.BodyParser(&category); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, utils.InvalidInputFormat, nil, fiber.StatusBadRequest)
	}

	// Set timestamps and vendor ID
	now := time.Now().UnixMilli()
	category.CreatedAt = now
	category.UpdatedAt = now
	category.VendorID = vendorId
	category.IsActive = true
	category.Position = 0
	// Get the current highest position for the vendor's categories
	var maxPositionCategory models.Category
	err = initializers.CategoryCollection().FindOne(
		c.Context(),
		bson.M{"vendorId": vendorId},
		options.FindOne().SetSort(bson.D{{Key: "position", Value: -1}}),
	).Decode(&maxPositionCategory)

	if err != nil && err != mongo.ErrNoDocuments {
		logger.LogError("Error fetching max position category", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	if err == mongo.ErrNoDocuments {
		category.Position = 1
	} else {
		category.Position = maxPositionCategory.Position + 1
	}

	// Create new category entry
	result, err := initializers.CategoryCollection().InsertOne(c.Context(), category)
	if err != nil {
		logger.LogError("Error creating category", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	if objectID, ok := result.InsertedID.(primitive.ObjectID); ok {
		category.ID = objectID.Hex()
	}

	logger.LogInfo("Category created successfully", map[string]interface{}{"category": category})
	return utils.SendResponse(c, true, utils.CategoryCreatedSuccess, category, fiber.StatusCreated)
}

func UpdateCategory(c *fiber.Ctx) error {
	categoryId := c.Params("categoryId")
	if categoryId == "" {
		logger.LogError("Category ID not found in request body", nil)
		return utils.SendResponse(c, false, utils.CategoryNotFound, nil, fiber.StatusBadRequest)
	}

	var category models.Category
	if err := c.BodyParser(&category); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, utils.InvalidInputFormat, nil, fiber.StatusBadRequest)
	}
	logger.LogInfo("Request body parsed successfully", map[string]interface{}{
		"categoryName": category.Name,
	})

	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusUnauthorized)
	}

	objID, err := primitive.ObjectIDFromHex(categoryId)
	if err != nil {
		logger.LogError("Invalid category ID format", err)
		return utils.SendResponse(c, false, utils.InvalidInputFormat, nil, fiber.StatusBadRequest)
	}

	filter := bson.M{
		"_id":      objID,
		"vendorId": vendorId,
	}

	var existingCategory models.Category
	err = initializers.CategoryCollection().FindOne(c.Context(), filter).Decode(&existingCategory)
	if err == mongo.ErrNoDocuments {
		logger.LogError("Category not found", err)
		return utils.SendResponse(c, false, utils.CategoryNotFound, nil, fiber.StatusNotFound)
	} else if err != nil {
		logger.LogError("Error checking existing category", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	updates := bson.M{}
	if category.Name != "" {
		updates["name"] = category.Name
	}
	if category.ImageUrl != "" {
		updates["imageUrl"] = category.ImageUrl
	}
	if category.Position != 0 {
		updates["position"] = category.Position
	}
	updates["isActive"] = category.IsActive
	updates["updatedAt"] = time.Now().UnixMilli()

	_, err = initializers.CategoryCollection().UpdateOne(c.Context(), filter, bson.M{"$set": updates})
	if err != nil {
		logger.LogError("Error updating category", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	logger.LogInfo("Category updated successfully", map[string]interface{}{"category": category})
	return utils.SendResponse(c, true, utils.CategoryUpdatedSuccess, category, fiber.StatusOK)
}

// GetCategory retrieves the category data
func GetCategory(c *fiber.Ctx) error {
	vendorId := c.Params("vendorId")
	if vendorId == "" {
		logger.LogError("Vendor ID not found", nil)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusBadRequest)
	}

	var categories []models.Category
	filter := bson.M{"vendorId": vendorId}

	// Query the category collection
	cursor, err := initializers.CategoryCollection().Find(c.Context(), filter)
	if err != nil {
		logger.LogError("Error fetching categories", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	// Decode the cursor into the categories slice
	if err := cursor.All(c.Context(), &categories); err != nil {
		logger.LogError("Error processing categories data", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	// Check if there are no categories
	if len(categories) == 0 {
		logger.LogInfo("No categories found")
		return utils.SendResponse(c, false, utils.CategoryNotFound, nil, fiber.StatusNoContent)
	}

	logger.LogInfo("Categories fetched successfully", map[string]interface{}{"count": len(categories)})

	return utils.SendResponse(c, true, utils.CategoryFetchSuccess, categories, fiber.StatusOK)
}

// DeleteCategory deletes a category by its ID
func DeleteCategory(c *fiber.Ctx) error {
	categoryId := c.Params("categoryId")
	if categoryId == "" {
		logger.LogError("Category ID not found", nil)
		return utils.SendResponse(c, false, utils.CategoryNotFound, nil, fiber.StatusBadRequest)
	}

	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusBadRequest)
	}

	// Check if the category exists and belongs to the vendor
	objID, err := primitive.ObjectIDFromHex(categoryId)
	if err != nil {
		logger.LogError("Invalid category ID format", err)
		return utils.SendResponse(c, false, utils.InvalidInputFormat, nil, fiber.StatusBadRequest)
	}

	filter := bson.M{
		"_id":      objID,
		"vendorId": vendorId,
	}

	result, err := initializers.CategoryCollection().DeleteOne(c.Context(), filter)
	if err != nil {
		logger.LogError("Error deleting category", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	if result.DeletedCount == 0 {
		logger.LogError("Category not found or not authorized", nil)
		return utils.SendResponse(c, false, utils.CategoryNotFound, nil, fiber.StatusNotFound)
	}

	logger.LogInfo("Category deleted successfully", map[string]interface{}{"categoryId": categoryId})
	return utils.SendResponse(c, true, utils.CategoryDeletedSuccess, nil, fiber.StatusOK)
}
