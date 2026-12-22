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

// CreateCategory handles the creation of a new category
func CreateCategory(c *fiber.Ctx) error {
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusBadRequest)
	}

	var category models.Category
	if err := c.BodyParser(&category); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, utils.InvalidInputFormat, nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	now := time.Now().UnixMilli()
	category.ID = initializers.NewID()
	category.CreatedAt = now
	category.UpdatedAt = now
	category.VendorID = vendorId
	category.IsActive = true

	var maxPos int32
	if err := pool.QueryRow(c.Context(), `SELECT COALESCE(MAX(position), 0) FROM categories WHERE vendor_id = $1`, vendorId).Scan(&maxPos); err != nil {
		logger.LogError("Error fetching max position category", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}
	category.Position = maxPos + 1

	_, err = pool.Exec(c.Context(),
		`INSERT INTO categories (id, vendor_id, name, image_url, product_count, is_active, position, created_at, updated_at)
		 VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)`,
		category.ID, category.VendorID, category.Name, category.ImageUrl, category.ProductCount,
		category.IsActive, category.Position, category.CreatedAt, category.UpdatedAt,
	)
	if err != nil {
		logger.LogError("Error creating category", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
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

	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusUnauthorized)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	var existing models.Category
	err = pool.QueryRow(c.Context(),
		`SELECT id, vendor_id, name, image_url, product_count, is_active, position, created_at, updated_at
		 FROM categories WHERE id = $1 AND vendor_id = $2`,
		categoryId, vendorId,
	).Scan(&existing.ID, &existing.VendorID, &existing.Name, &existing.ImageUrl, &existing.ProductCount, &existing.IsActive, &existing.Position, &existing.CreatedAt, &existing.UpdatedAt)

	if err == pgx.ErrNoRows {
		logger.LogError("Category not found", err)
		return utils.SendResponse(c, false, utils.CategoryNotFound, nil, fiber.StatusNotFound)
	} else if err != nil {
		logger.LogError("Error checking existing category", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	name := existing.Name
	if category.Name != "" {
		name = category.Name
	}
	imageUrl := existing.ImageUrl
	if category.ImageUrl != "" {
		imageUrl = category.ImageUrl
	}
	position := existing.Position
	if category.Position != 0 {
		position = category.Position
	}
	updatedAt := time.Now().UnixMilli()

	_, err = pool.Exec(c.Context(),
		`UPDATE categories SET name = $1, image_url = $2, position = $3, is_active = $4, updated_at = $5
		 WHERE id = $6 AND vendor_id = $7`,
		name, imageUrl, position, category.IsActive, updatedAt, categoryId, vendorId,
	)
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

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	rows, err := pool.Query(c.Context(),
		`SELECT id, vendor_id, name, image_url, product_count, is_active, position, created_at, updated_at
		 FROM categories WHERE vendor_id = $1 ORDER BY position ASC`,
		vendorId,
	)
	if err != nil {
		logger.LogError("Error fetching categories", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	var categories []models.Category
	for rows.Next() {
		var cat models.Category
		if err := rows.Scan(&cat.ID, &cat.VendorID, &cat.Name, &cat.ImageUrl, &cat.ProductCount, &cat.IsActive, &cat.Position, &cat.CreatedAt, &cat.UpdatedAt); err != nil {
			logger.LogError("Error processing categories data", err)
			return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
		}
		categories = append(categories, cat)
	}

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

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	tag, err := pool.Exec(c.Context(), `DELETE FROM categories WHERE id = $1 AND vendor_id = $2`, categoryId, vendorId)
	if err != nil {
		logger.LogError("Error deleting category", err)
		return utils.SendResponse(c, false, utils.CategoryError, nil, fiber.StatusInternalServerError)
	}

	if tag.RowsAffected() == 0 {
		logger.LogError("Category not found or not authorized", nil)
		return utils.SendResponse(c, false, utils.CategoryNotFound, nil, fiber.StatusNotFound)
	}

	logger.LogInfo("Category deleted successfully", map[string]interface{}{"categoryId": categoryId})
	return utils.SendResponse(c, true, utils.CategoryDeletedSuccess, nil, fiber.StatusOK)
}
