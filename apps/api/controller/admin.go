package controller

import (
	"fmt"
	"strings"
	"time"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
)

// AdminDashboardSummary provides aggregated data for the admin dashboard
func AdminDashboardSummary(c *fiber.Ctx) error {
	ctx := c.Context()
	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	var totalOrders, totalCustomers, totalVendors, totalUniqueProducts, completedOrdersCount int64
	var totalOrderAmountThisMonth float64

	if err := pool.QueryRow(ctx, `SELECT COUNT(*) FROM orders`).Scan(&totalOrders); err != nil {
		logger.LogError("Error counting total orders", err)
		return utils.SendResponse(c, false, "Error counting total orders", nil, fiber.StatusInternalServerError)
	}
	if err := pool.QueryRow(ctx, `SELECT COUNT(*) FROM customers`).Scan(&totalCustomers); err != nil {
		logger.LogError("Error counting total customers", err)
		return utils.SendResponse(c, false, "Error counting total customers", nil, fiber.StatusInternalServerError)
	}
	if err := pool.QueryRow(ctx, `SELECT COUNT(*) FROM vendors`).Scan(&totalVendors); err != nil {
		logger.LogError("Error counting total vendors", err)
		return utils.SendResponse(c, false, "Error counting total vendors", nil, fiber.StatusInternalServerError)
	}
	if err := pool.QueryRow(ctx, `SELECT COUNT(DISTINCT sku) FROM products`).Scan(&totalUniqueProducts); err != nil {
		logger.LogError("Error counting unique products", err)
		return utils.SendResponse(c, false, "Error aggregating unique products", nil, fiber.StatusInternalServerError)
	}

	now := time.Now()
	firstOfMonthUnix := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, now.Location()).UnixMilli()
	if err := pool.QueryRow(ctx, `SELECT COALESCE(SUM(total_amount), 0) FROM orders WHERE created_at >= $1`, firstOfMonthUnix).Scan(&totalOrderAmountThisMonth); err != nil {
		logger.LogError("Error aggregating order amount this month", err)
		return utils.SendResponse(c, false, "Error aggregating order amount this month", nil, fiber.StatusInternalServerError)
	}

	var averageOrderValue int64
	if totalOrders > 0 {
		averageOrderValue = int64(totalOrderAmountThisMonth / float64(totalOrders))
	}

	if err := pool.QueryRow(ctx, `SELECT COUNT(*) FROM orders WHERE order_status = 'COMPLETED'`).Scan(&completedOrdersCount); err != nil {
		logger.LogError("Error counting completed orders", err)
		return utils.SendResponse(c, false, "Error counting completed orders", nil, fiber.StatusInternalServerError)
	}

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
	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	rows, err := pool.Query(c.Context(), `SELECT `+db.VendorColumns+` FROM vendors ORDER BY created_at DESC`)
	if err != nil {
		logger.LogError("Error fetching vendors", err)
		return utils.SendResponse(c, false, "Error fetching vendors", nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	var vendors []models.Vendor
	for rows.Next() {
		v, err := db.ScanVendor(rows)
		if err != nil {
			logger.LogError("Error processing vendors data", err)
			return utils.SendResponse(c, false, "Error processing vendors data", nil, fiber.StatusInternalServerError)
		}
		vendors = append(vendors, v)
	}

	if len(vendors) == 0 {
		logger.LogInfo("No vendors found")
		return utils.SendResponse(c, false, "No vendors found", nil, fiber.StatusNoContent)
	}

	var filteredVendors []interface{}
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
	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	page := c.QueryInt("page", 1)
	limit := c.QueryInt("limit", 10)
	sortBy := c.Query("sortBy", "createdAt")
	sortOrder := c.Query("order", "desc")
	vendorId := c.Query("vendorId", "")
	search := c.Query("search", "")

	if page < 1 {
		logger.LogError("Invalid page number", nil)
		return utils.SendResponse(c, false, "Page number must be greater than 0", nil, fiber.StatusBadRequest)
	}
	if limit < 1 || limit > 100 {
		logger.LogError("Invalid limit value", nil)
		return utils.SendResponse(c, false, "Limit must be between 1 and 100", nil, fiber.StatusBadRequest)
	}

	var conditions []string
	var args []interface{}
	argIdx := 1

	if vendorId != "" {
		conditions = append(conditions, fmt.Sprintf("vendors ? $%d", argIdx))
		args = append(args, vendorId)
		argIdx++
	}
	if search != "" {
		pattern := "%" + search + "%"
		conditions = append(conditions, fmt.Sprintf("(display_name ILIKE $%d OR mobile ILIKE $%d OR email ILIKE $%d)", argIdx, argIdx, argIdx))
		args = append(args, pattern)
		argIdx++
	}

	whereClause := ""
	if len(conditions) > 0 {
		whereClause = " WHERE " + strings.Join(conditions, " AND ")
	}

	sortColumnMap := map[string]string{
		"createdAt":   "created_at",
		"created_at":  "created_at",
		"updatedAt":   "updated_at",
		"updated_at":  "updated_at",
		"displayName": "display_name",
		"mobile":      "mobile",
		"email":       "email",
	}
	sortCol, ok := sortColumnMap[sortBy]
	if !ok {
		sortCol = "created_at"
	}
	dir := "ASC"
	if strings.ToLower(sortOrder) == "desc" {
		dir = "DESC"
	}

	var totalCount int64
	if err := pool.QueryRow(c.Context(), `SELECT COUNT(*) FROM customers`+whereClause, args...).Scan(&totalCount); err != nil {
		logger.LogError("Error counting customers", err)
		return utils.SendResponse(c, false, "Error counting customers", nil, fiber.StatusInternalServerError)
	}

	offset := (page - 1) * limit
	dataQuery := fmt.Sprintf(
		`SELECT %s FROM customers%s ORDER BY %s %s LIMIT $%d OFFSET $%d`,
		db.CustomerColumns, whereClause, sortCol, dir, argIdx, argIdx+1,
	)
	dataArgs := append(append([]interface{}{}, args...), limit, offset)

	rows, err := pool.Query(c.Context(), dataQuery, dataArgs...)
	if err != nil {
		logger.LogError("Error fetching customers", err)
		return utils.SendResponse(c, false, "Error fetching customers", nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	var customers []models.Customer
	for rows.Next() {
		cust, err := db.ScanCustomer(rows)
		if err != nil {
			logger.LogError("Error decoding customers", err)
			return utils.SendResponse(c, false, "Error decoding customers", nil, fiber.StatusInternalServerError)
		}
		customers = append(customers, cust)
	}

	if len(customers) == 0 {
		logger.LogInfo("No customers found", nil)
		return utils.SendResponse(c, false, "No customers found", nil, fiber.StatusNoContent)
	}

	totalPages := int(totalCount) / limit
	if int(totalCount)%limit != 0 {
		totalPages++
	}

	paginationResponse := models.PaginationResponse{
		Data: customers,
		Metadata: models.Metadata{
			CurrentPage:  page,
			TotalPages:   totalPages,
			TotalItems:   totalCount,
			ItemsPerPage: limit,
			HasNextPage:  page < totalPages,
			HasPrevPage:  page > 1,
		},
		Filters: models.Filters{Search: search},
		Sorting: models.Sorting{Field: sortBy, Order: sortOrder},
	}

	logger.LogInfo("Customers retrieved successfully", nil)
	return utils.SendResponse(c, true, "Customers retrieved successfully", paginationResponse, fiber.StatusOK)
}
