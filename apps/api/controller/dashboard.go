package controller

import (
	"encoding/json"
	"time"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
)

// CreateDashboard handles the creation of a new dashboard entry
func CreateDashboard(c *fiber.Ctx) error {
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusBadRequest)
	}

	var dashboard models.Dashboard
	if err := c.BodyParser(&dashboard); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, utils.InvalidInputFormat, nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}

	now := time.Now().UnixMilli()
	dashboard.ID = initializers.NewID()
	dashboard.CreatedAt = now
	dashboard.UpdatedAt = now
	dashboard.VendorID = vendorId

	_, err = pool.Exec(c.Context(),
		`INSERT INTO dashboards (id, title, vendor_id, products, metadata, created_at, updated_at)
		 VALUES ($1, $2, $3, $4, $5, $6, $7)`,
		dashboard.ID, dashboard.Title, dashboard.VendorID,
		db.MarshalJSON(dashboard.Products, "[]"),
		db.MarshalJSON(dashboard.Metadata, "{}"),
		dashboard.CreatedAt, dashboard.UpdatedAt,
	)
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
	if err := c.BodyParser(&dashboard); err != nil {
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
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}

	_, err = pool.Exec(c.Context(),
		`UPDATE dashboards SET title = $1, products = $2, updated_at = $3 WHERE id = $4 AND vendor_id = $5`,
		dashboard.Title, db.MarshalJSON(dashboard.Products, "[]"), time.Now().UnixMilli(), dashboard.ID, vendorId,
	)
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

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}

	rows, err := pool.Query(c.Context(),
		`SELECT id, title, vendor_id, products, metadata, created_at, updated_at FROM dashboards WHERE vendor_id = $1`,
		vendorId,
	)
	if err != nil {
		logger.LogError("Error fetching dashboards", err)
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	var dashboards []models.Dashboard
	for rows.Next() {
		var d models.Dashboard
		var prodJSON, metaJSON []byte
		if err := rows.Scan(&d.ID, &d.Title, &d.VendorID, &prodJSON, &metaJSON, &d.CreatedAt, &d.UpdatedAt); err != nil {
			logger.LogError("Error processing dashboards data", err)
			return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
		}
		_ = json.Unmarshal(prodJSON, &d.Products)
		_ = json.Unmarshal(metaJSON, &d.Metadata)
		dashboards = append(dashboards, d)
	}

	if len(dashboards) == 0 {
		logger.LogInfo("No dashboards found")
		return utils.SendResponse(c, false, utils.DashboardNotFound, []models.Dashboard{}, fiber.StatusOK)
	}

	for i, d := range dashboards {
		var active []models.DashboardProduct
		for _, product := range d.Products {
			if product.IsActive {
				active = append(active, product)
			}
		}
		dashboards[i].Products = active
	}

	logger.LogInfo("Dashboards fetched successfully", map[string]interface{}{"count": len(dashboards)})
	return utils.SendResponse(c, true, utils.DashboardFetchSuccess, dashboards, fiber.StatusOK)
}

// DeleteDashboard deletes a dashboard by ID
func DeleteDashboard(c *fiber.Ctx) error {
	dashboardId := c.Params("dashbboardId")

	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, utils.UnauthorizedAccess, nil, fiber.StatusUnauthorized)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}

	tag, err := pool.Exec(c.Context(), `DELETE FROM dashboards WHERE id = $1 AND vendor_id = $2`, dashboardId, vendorId)
	if err != nil {
		logger.LogError("Error deleting dashboard", err)
		return utils.SendResponse(c, false, utils.DashboardError, nil, fiber.StatusInternalServerError)
	}

	if tag.RowsAffected() == 0 {
		logger.LogError("Dashboard not found", nil)
		return utils.SendResponse(c, false, utils.DashboardNotFound, nil, fiber.StatusNotFound)
	}

	logger.LogInfo("Dashboard deleted successfully")
	return utils.SendResponse(c, true, utils.DashboardDeletedSuccess, nil, fiber.StatusOK)
}
