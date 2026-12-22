package controller

import (
	"time"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
)

// UpsertCategory handles the creation or update of a banner entry
func UpsertBanner(c *fiber.Ctx) error {

	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor Id not find", err)
		return utils.SendResponse(c, false, "unable to find userid", nil, fiber.StatusBadRequest)
	}

	var banner models.Banner

	// Parse the request body
	if err := c.BodyParser(&banner); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	// Set timestamps
	now := time.Now().UnixMilli()
	banner.UpdatedAt = now
	banner.VendorID = vendorId

	// Check if the banner entry already exists
	filter := bson.M{"vendorId": vendorId}
	var existingBanner models.Banner

	err = initializers.BannerCollection().FindOne(c.Context(), filter).Decode(&existingBanner)

	if err == mongo.ErrNoDocuments {
		// If it does not exist, create a new entry
		banner.CreatedAt = now
		_, err := initializers.BannerCollection().InsertOne(c.Context(), banner)
		if err != nil {
			logger.LogError("Error creating banner", err)
			return utils.SendResponse(c, false, "Error creating banner", nil, fiber.StatusInternalServerError)
		}
		logger.LogInfo("Banner created successfully", map[string]interface{}{"banner ": banner})
		return utils.SendResponse(c, true, "Banner created successfully", banner, fiber.StatusCreated)
	} else if err != nil {
		// If there's another error, return it
		logger.LogError("Error checking existing banner", err)
		return utils.SendResponse(c, false, "Error checking existing banner", nil, fiber.StatusInternalServerError)
	}

	// If it exists, update the existing entry
	_, err = initializers.BannerCollection().UpdateOne(c.Context(), filter, bson.M{"$set": banner})
	if err != nil {
		logger.LogError("Error updating banner", err)
		return utils.SendResponse(c, false, "Error updating banner", nil, fiber.StatusInternalServerError)
	}

	logger.LogInfo("Banner updated successfully", map[string]interface{}{"banner ": banner})
	return utils.SendResponse(c, true, "Banner updated successfully", banner, fiber.StatusOK)
}

// GetCtegory retrieves the banner data
func GetBanner(c *fiber.Ctx) error {

	vendorId := c.Params("vendorId")
	if vendorId == "" {
		logger.LogError("Vendor Id not find", nil)
		return utils.SendResponse(c, false, "unable to find userid", nil, fiber.StatusBadRequest)
	}

	var banner []models.Banner

	filter := bson.M{"vendorId": vendorId}

	// Query the banner collection
	cursor, err := initializers.BannerCollection().Find(c.Context(), filter)
	if err != nil {
		logger.LogError("Error fetching banner", err) // Log the error
		return utils.SendResponse(c, false, "Error fetching banner", nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	// Decode the cursor into the banner slice
	if err := cursor.All(c.Context(), &banner); err != nil {
		logger.LogError("Error processing banner data", err) // Log the error
		return utils.SendResponse(c, false, "Error processing banner data", nil, fiber.StatusInternalServerError)
	}

	// Check if there are no banner
	if len(banner) == 0 {
		logger.LogInfo("No banner found") // Log that no banner were found
		return utils.SendResponse(c, false, "No data found in Banner", banner, fiber.StatusNoContent)
	}

	logger.LogInfo("Banners fetched successfully", map[string]interface{}{
		"count": len(banner),
	}) // Log the number of banner fetched

	return utils.SendResponse(c, true, "Banners fetched successfully", banner, fiber.StatusOK)
}
