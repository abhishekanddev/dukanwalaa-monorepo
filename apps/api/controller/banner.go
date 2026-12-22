package controller

import (
	"time"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5"
)

// UpsertBanner handles the creation or update of a banner entry
func UpsertBanner(c *fiber.Ctx) error {
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor Id not find", err)
		return utils.SendResponse(c, false, "unable to find userid", nil, fiber.StatusBadRequest)
	}

	var banner models.Banner
	if err := c.BodyParser(&banner); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	now := time.Now().UnixMilli()
	banner.UpdatedAt = now
	banner.VendorID = vendorId

	var existingID string
	var existingCreatedAt int64
	err = pool.QueryRow(c.Context(), `SELECT id, created_at FROM banners WHERE vendor_id = $1 LIMIT 1`, vendorId).Scan(&existingID, &existingCreatedAt)
	if err == pgx.ErrNoRows {
		banner.ID = initializers.NewID()
		banner.CreatedAt = now
		_, err = pool.Exec(c.Context(),
			`INSERT INTO banners (id, vendor_id, name, image_url, type, data, created_at, updated_at)
			 VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
			banner.ID, banner.VendorID, banner.Name, banner.ImageUrl, banner.Type, banner.Data, banner.CreatedAt, banner.UpdatedAt,
		)
		if err != nil {
			logger.LogError("Error creating banner", err)
			return utils.SendResponse(c, false, "Error creating banner", nil, fiber.StatusInternalServerError)
		}
		logger.LogInfo("Banner created successfully", map[string]interface{}{"banner": banner})
		return utils.SendResponse(c, true, "Banner created successfully", banner, fiber.StatusCreated)
	} else if err != nil {
		logger.LogError("Error checking existing banner", err)
		return utils.SendResponse(c, false, "Error checking existing banner", nil, fiber.StatusInternalServerError)
	}

	banner.ID = existingID
	banner.CreatedAt = existingCreatedAt
	_, err = pool.Exec(c.Context(),
		`UPDATE banners SET name = $1, image_url = $2, type = $3, data = $4, updated_at = $5 WHERE id = $6`,
		banner.Name, banner.ImageUrl, banner.Type, banner.Data, banner.UpdatedAt, existingID,
	)
	if err != nil {
		logger.LogError("Error updating banner", err)
		return utils.SendResponse(c, false, "Error updating banner", nil, fiber.StatusInternalServerError)
	}

	logger.LogInfo("Banner updated successfully", map[string]interface{}{"banner": banner})
	return utils.SendResponse(c, true, "Banner updated successfully", banner, fiber.StatusOK)
}

// GetBanner retrieves the banner data
func GetBanner(c *fiber.Ctx) error {
	vendorId := c.Params("vendorId")
	if vendorId == "" {
		logger.LogError("Vendor Id not find", nil)
		return utils.SendResponse(c, false, "unable to find userid", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	rows, err := pool.Query(c.Context(),
		`SELECT id, vendor_id, name, image_url, type, data, created_at, updated_at FROM banners WHERE vendor_id = $1`,
		vendorId,
	)
	if err != nil {
		logger.LogError("Error fetching banner", err)
		return utils.SendResponse(c, false, "Error fetching banner", nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	var banners []models.Banner
	for rows.Next() {
		var b models.Banner
		if err := rows.Scan(&b.ID, &b.VendorID, &b.Name, &b.ImageUrl, &b.Type, &b.Data, &b.CreatedAt, &b.UpdatedAt); err != nil {
			logger.LogError("Error processing banner data", err)
			return utils.SendResponse(c, false, "Error processing banner data", nil, fiber.StatusInternalServerError)
		}
		banners = append(banners, b)
	}

	if len(banners) == 0 {
		logger.LogInfo("No banner found")
		return utils.SendResponse(c, false, "No data found in Banner", banners, fiber.StatusNoContent)
	}

	logger.LogInfo("Banners fetched successfully", map[string]interface{}{"count": len(banners)})
	return utils.SendResponse(c, true, "Banners fetched successfully", banners, fiber.StatusOK)
}
