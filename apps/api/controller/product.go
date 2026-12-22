package controller

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"net/http"
	"strings"
	"time"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5"
)

// GetProductByID retrieves a product by its ID
func GetProductByID(c *fiber.Ctx) error {
	productID := c.Params("productId")
	if productID == "" {
		return utils.SendResponse(c, false, "Invalid product ID format", nil, http.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	product, err := db.ScanProduct(pool.QueryRow(c.Context(), `SELECT `+db.ProductColumns+` FROM products WHERE id = $1`, productID))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			logger.LogInfo("Product not found", map[string]interface{}{"productId": productID})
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
	if len(request.ProductIDs) == 0 {
		return utils.SendResponse(c, false, "No products found", nil, http.StatusOK)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	rows, err := pool.Query(c.Context(), `SELECT `+db.ProductColumns+` FROM products WHERE id = ANY($1)`, request.ProductIDs)
	if err != nil {
		logger.LogError("Error fetching products", err)
		return utils.SendResponse(c, false, "Error fetching products", nil, http.StatusInternalServerError)
	}
	defer rows.Close()

	var products []models.Product
	for rows.Next() {
		p, err := db.ScanProduct(rows)
		if err != nil {
			logger.LogError("Error processing products data", err)
			return utils.SendResponse(c, false, "Error processing products data", nil, http.StatusInternalServerError)
		}
		products = append(products, p)
	}

	if len(products) == 0 {
		logger.LogInfo("No products found")
		return utils.SendResponse(c, false, "No products found", nil, http.StatusOK)
	}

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

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	rows, err := pool.Query(c.Context(),
		`SELECT `+db.ProductColumns+` FROM products WHERE vendor_id = $1 AND name ILIKE $2`,
		vendorId, "%"+name+"%",
	)
	if err != nil {
		logger.LogError("Error fetching products by name", err)
		return utils.SendResponse(c, false, "Error fetching products by name", nil, http.StatusBadRequest)
	}
	defer rows.Close()

	var products []models.Product
	for rows.Next() {
		p, err := db.ScanProduct(rows)
		if err != nil {
			logger.LogError("Error processing products data", err)
			return utils.SendResponse(c, false, "Error processing products data", nil, http.StatusBadRequest)
		}
		products = append(products, p)
	}

	if len(products) == 0 {
		logger.LogInfo("No products found for the given name", map[string]interface{}{"name": name})
		return utils.SendResponse(c, false, "No products found", nil, fiber.StatusNoContent)
	}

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

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	product.ID = initializers.NewID()
	product.CreatedAt = time.Now().UnixMilli()
	product.UpdatedAt = product.CreatedAt
	if len(product.Images) > 0 {
		product.MainImageURL = product.Images[0]
	}
	if product.SKU == "" {
		product.SKU = utils.GenerateSKU(product)
	}
	product.IsActive = true
	product.VendorId = vendorId

	if product.Attributes == nil {
		product.Attributes = make(map[string]string)
	}
	if _, exists := product.Attributes["Return Policy"]; !exists {
		product.Attributes["Return Policy"] = "This item is eligible for return within 24 hours of delivery in case of damage, defect, or incorrect item. Item must be sealed/unopened/unused and in original condition."
	}
	if _, exists := product.Attributes["Disclaimer"]; !exists {
		product.Attributes["Disclaimer"] = "Product images are for illustration purposes only; actual product may vary. Prices, availability, and offers are subject to change without prior notice. Always check packaging and expiry date before use."
	}

	if err := insertProductRow(c.Context(), product); err != nil {
		logger.LogError("Error creating product", err)
		return utils.SendResponse(c, false, "Error creating product", nil, http.StatusInternalServerError)
	}

	filteredProduct, err := service.FilterNonEmptyFields(product)
	if err != nil {
		logger.LogError("Error filtering product fields", err)
		return utils.SendResponse(c, false, "Error processing product data", nil, http.StatusInternalServerError)
	}

	logger.LogInfo("Product created successfully", map[string]interface{}{"product": product})
	return utils.SendResponse(c, true, "Product created successfully", filteredProduct, http.StatusCreated)
}

func insertProductRow(ctx context.Context, product models.Product) error {
	pool := initializers.GetDB()
	if pool == nil {
		return fmt.Errorf("database not initialized")
	}
	_, err := pool.Exec(ctx,
		`INSERT INTO products (
			id, vendor_id, sku, name, description, category_ids, price, discount_price, stock,
			images, main_image_url, is_active, tax_rate, unit, product_type, attributes, created_at, updated_at
		) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18)`,
		product.ID, product.VendorId, product.SKU, product.Name, product.Description,
		db.MarshalJSON(product.CategoryIDs, "[]"), product.Price, product.DiscountPrice, product.Stock,
		db.MarshalJSON(product.Images, "[]"), product.MainImageURL, product.IsActive, product.TaxRate,
		product.Unit, product.ProductType, db.MarshalJSON(product.Attributes, "{}"), product.CreatedAt, product.UpdatedAt,
	)
	return err
}

// AddBulkProduct creates multiple new products in the database
func AddBulkProduct(c *fiber.Ctx) error {
	vendorId, err := utils.GetUserIdFromToken(c)
	if err != nil {
		logger.LogError("Vendor ID not found", err)
		return utils.SendResponse(c, false, "Unable to find vendor ID", nil, fiber.StatusBadRequest)
	}

	var products []models.Product
	if err := c.BodyParser(&products); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	var insertedProducts []models.Product
	for _, product := range products {
		if product.Name == "" || product.Price == "" || len(product.Images) == 0 {
			logger.LogError("Missing required product fields", nil)
			return utils.SendResponse(c, false, "Missing required product fields", nil, http.StatusBadRequest)
		}

		product.VendorId = vendorId
		product.ID = initializers.NewID()
		if product.SKU == "" {
			product.SKU = utils.GenerateSKU(product)
		}
		if product.MainImageURL == "" && len(product.Images) > 0 {
			product.MainImageURL = product.Images[0]
		}
		product.CreatedAt = time.Now().UnixMilli()
		product.UpdatedAt = product.CreatedAt

		if err := insertProductRow(c.Context(), product); err != nil {
			logger.LogError("Error creating product", err)
			return utils.SendResponse(c, false, "Error creating product", nil, http.StatusInternalServerError)
		}
		insertedProducts = append(insertedProducts, product)
	}

	logger.LogInfo("Products processed successfully", map[string]any{"products": insertedProducts})
	return utils.SendResponse(c, true, "Products processed successfully", insertedProducts, http.StatusCreated)
}

// UpdateProduct updates an existing product
func UpdateProduct(c *fiber.Ctx) error {
	vendorId, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || vendorId == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	var updatedProduct models.Product
	if err := c.BodyParser(&updatedProduct); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	if updatedProduct.Name == "" || updatedProduct.Price == "" || updatedProduct.DiscountPrice == "" || updatedProduct.Description == "" || updatedProduct.Unit == "" ||
		len(updatedProduct.Images) == 0 || len(updatedProduct.CategoryIDs) == 0 {
		return utils.SendResponse(c, false, "Please fill all required details", nil, http.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	updatedProduct.UpdatedAt = time.Now().UnixMilli()
	updatedProduct.MainImageURL = updatedProduct.Images[0]

	tag, err := pool.Exec(c.Context(),
		`UPDATE products SET
			name = $1, description = $2, category_ids = $3, price = $4, discount_price = $5,
			stock = $6, images = $7, tax_rate = $8, updated_at = $9, attributes = $10,
			main_image_url = $11, unit = $12
		 WHERE id = $13 AND vendor_id = $14`,
		updatedProduct.Name, updatedProduct.Description, db.MarshalJSON(updatedProduct.CategoryIDs, "[]"),
		updatedProduct.Price, updatedProduct.DiscountPrice, updatedProduct.Stock,
		db.MarshalJSON(updatedProduct.Images, "[]"), updatedProduct.TaxRate, updatedProduct.UpdatedAt,
		db.MarshalJSON(updatedProduct.Attributes, "{}"), updatedProduct.MainImageURL, updatedProduct.Unit,
		updatedProduct.ID, vendorId,
	)
	if err != nil {
		logger.LogError("Error updating product", err)
		return utils.SendResponse(c, false, "Error updating product", nil, http.StatusInternalServerError)
	}
	if tag.RowsAffected() == 0 {
		return utils.SendResponse(c, false, "Product not found or you don't have permission to update it", nil, http.StatusUnauthorized)
	}

	syncDashboardProducts(updatedProduct)
	return utils.SendResponse(c, true, "Product updated successfully", updatedProduct, http.StatusOK)
}

func syncDashboardProducts(updatedProduct models.Product) {
	pool := initializers.GetDB()
	if pool == nil {
		return
	}
	ctx := context.Background()

	rows, err := pool.Query(ctx, `SELECT id, products FROM dashboards`)
	if err != nil {
		logger.LogError("Error querying dashboards for product sync", err)
		return
	}
	defer rows.Close()

	type dashRow struct {
		id       string
		products []models.DashboardProduct
	}
	var toUpdate []dashRow

	for rows.Next() {
		var id string
		var raw []byte
		if err := rows.Scan(&id, &raw); err != nil {
			continue
		}
		var prods []models.DashboardProduct
		if err := json.Unmarshal(raw, &prods); err != nil {
			continue
		}
		changed := false
		for i, p := range prods {
			if p.ID == updatedProduct.ID {
				prods[i].Name = updatedProduct.Name
				prods[i].Price = updatedProduct.Price
				prods[i].DiscountPrice = updatedProduct.DiscountPrice
				prods[i].Stock = updatedProduct.Stock
				if len(updatedProduct.Images) > 0 {
					prods[i].MainImageURL = updatedProduct.Images[0]
				} else if updatedProduct.MainImageURL != "" {
					prods[i].MainImageURL = updatedProduct.MainImageURL
				}
				prods[i].TaxRate = updatedProduct.TaxRate
				prods[i].IsActive = updatedProduct.IsActive
				prods[i].Unit = updatedProduct.Unit
				prods[i].ProductType = updatedProduct.ProductType
				changed = true
			}
		}
		if changed {
			toUpdate = append(toUpdate, dashRow{id: id, products: prods})
		}
	}

	for _, d := range toUpdate {
		_, err := pool.Exec(ctx, `UPDATE dashboards SET products = $1, updated_at = $2 WHERE id = $3`,
			db.MarshalJSON(d.products, "[]"), time.Now().UnixMilli(), d.id)
		if err != nil {
			logger.LogError("Error syncing dashboard products", err)
		}
	}
}

// DeleteProduct deletes a product by its ID
func DeleteProduct(c *fiber.Ctx) error {
	productID := c.Params("id")
	if productID == "" {
		return utils.SendResponse(c, false, "Invalid product ID format", nil, http.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	if _, err := pool.Exec(c.Context(), `DELETE FROM products WHERE id = $1`, productID); err != nil {
		logger.LogError("Error deleting product", err)
		return utils.SendResponse(c, false, "Error deleting product", nil, http.StatusInternalServerError)
	}

	// Remove product from dashboards
	rows, err := pool.Query(c.Context(), `SELECT id, products FROM dashboards`)
	if err == nil {
		defer rows.Close()
		type dashRow struct {
			id       string
			products []models.DashboardProduct
		}
		var updates []dashRow
		for rows.Next() {
			var id string
			var raw []byte
			if err := rows.Scan(&id, &raw); err != nil {
				continue
			}
			var prods []models.DashboardProduct
			if err := json.Unmarshal(raw, &prods); err != nil {
				continue
			}
			filtered := make([]models.DashboardProduct, 0, len(prods))
			removed := false
			for _, p := range prods {
				if p.ID == productID {
					removed = true
					continue
				}
				filtered = append(filtered, p)
			}
			if removed {
				updates = append(updates, dashRow{id: id, products: filtered})
			}
		}
		for _, d := range updates {
			_, _ = pool.Exec(c.Context(), `UPDATE dashboards SET products = $1, updated_at = $2 WHERE id = $3`,
				db.MarshalJSON(d.products, "[]"), time.Now().UnixMilli(), d.id)
		}
	}

	logger.LogInfo("Product deleted successfully", map[string]interface{}{"id": productID})
	return utils.SendResponse(c, true, "Product deleted successfully", nil, http.StatusNoContent)
}

func BulkDeleteProduct(c *fiber.Ctx) error {
	var productIDs []string
	if err := c.BodyParser(&productIDs); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}
	if len(productIDs) == 0 {
		return utils.SendResponse(c, false, "No product IDs provided", nil, http.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	tag, err := pool.Exec(c.Context(), `DELETE FROM products WHERE id = ANY($1)`, productIDs)
	if err != nil {
		logger.LogError("Error deleting products", err)
		return utils.SendResponse(c, false, "Error deleting products", nil, http.StatusInternalServerError)
	}

	logger.LogInfo("Products deleted successfully", map[string]interface{}{"deletedCount": tag.RowsAffected()})
	return utils.SendResponse(c, true, fmt.Sprintf("%d products deleted successfully", tag.RowsAffected()), nil, http.StatusOK)
}

func fetchProductList(c *fiber.Ctx, vendorId string, filterIsActive bool, isActive bool) error {
	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	page := c.QueryInt("page", 1)
	limit := c.QueryInt("limit", 10)
	sortBy := c.Query("sortBy", "createdAt")
	sortOrder := c.Query("order", "desc")
	search := c.Query("search", "")
	categoryIds := c.Query("categoryIds", "")
	minPrice := c.QueryFloat("minPrice", 0)
	maxPrice := c.QueryFloat("maxPrice", 0)

	if page < 1 {
		return utils.SendResponse(c, false, "Page number must be greater than 0", nil, http.StatusBadRequest)
	}
	if limit < 1 || limit > 100 {
		return utils.SendResponse(c, false, "Limit must be between 1 and 100", nil, http.StatusBadRequest)
	}

	conditions := []string{"vendor_id = $1"}
	args := []interface{}{vendorId}
	argIdx := 2

	if filterIsActive {
		conditions = append(conditions, fmt.Sprintf("is_active = $%d", argIdx))
		args = append(args, isActive)
		argIdx++
	}

	if search != "" {
		pattern := "%" + search + "%"
		conditions = append(conditions, fmt.Sprintf("(name ILIKE $%d OR description ILIKE $%d OR sku ILIKE $%d)", argIdx, argIdx, argIdx))
		args = append(args, pattern)
		argIdx++
	}

	if categoryIds != "" {
		categories := utils.SplitAndTrim(categoryIds, ",")
		if len(categories) > 0 {
			conditions = append(conditions, fmt.Sprintf("category_ids ?| $%d", argIdx))
			args = append(args, categories)
			argIdx++
		}
	}

	const numericPriceExpr = `CASE WHEN price ~ '^[0-9]+(\.[0-9]+)?$' THEN price::double precision ELSE 0 END`
	if minPrice > 0 {
		conditions = append(conditions, fmt.Sprintf("(%s) >= $%d", numericPriceExpr, argIdx))
		args = append(args, minPrice)
		argIdx++
	}
	if maxPrice > 0 {
		conditions = append(conditions, fmt.Sprintf("(%s) <= $%d", numericPriceExpr, argIdx))
		args = append(args, maxPrice)
		argIdx++
	}

	whereClause := " WHERE " + strings.Join(conditions, " AND ")

	sortColumnMap := map[string]string{
		"createdAt": "created_at",
		"name":      "name",
		"price":     numericPriceExpr,
		"stock":     "stock",
		"updatedAt": "updated_at",
	}
	sortExpr, ok := sortColumnMap[sortBy]
	if !ok {
		sortBy = "createdAt"
		sortExpr = "created_at"
	}
	dir := "ASC"
	if strings.ToLower(sortOrder) == "desc" {
		dir = "DESC"
	}

	var totalCount int64
	if err := pool.QueryRow(c.Context(), `SELECT COUNT(*) FROM products`+whereClause, args...).Scan(&totalCount); err != nil {
		logger.LogError("Error counting products", err)
		return utils.SendResponse(c, false, "Error counting products", nil, http.StatusInternalServerError)
	}

	offset := (page - 1) * limit
	dataQuery := fmt.Sprintf(
		`SELECT %s FROM products%s ORDER BY %s %s LIMIT $%d OFFSET $%d`,
		db.ProductColumns, whereClause, sortExpr, dir, argIdx, argIdx+1,
	)
	dataArgs := append(append([]interface{}{}, args...), limit, offset)

	rows, err := pool.Query(c.Context(), dataQuery, dataArgs...)
	if err != nil {
		logger.LogError("Error fetching products", err)
		return utils.SendResponse(c, false, "Error fetching products", nil, http.StatusInternalServerError)
	}
	defer rows.Close()

	var products []models.Product
	for rows.Next() {
		p, err := db.ScanProduct(rows)
		if err != nil {
			logger.LogError("Error processing products data", err)
			return utils.SendResponse(c, false, "Error processing products data", nil, http.StatusInternalServerError)
		}
		products = append(products, p)
	}

	totalPages := int(math.Ceil(float64(totalCount) / float64(limit)))
	filters := fiber.Map{
		"search":      search,
		"categoryIds": categoryIds,
		"minPrice":    minPrice,
		"maxPrice":    maxPrice,
	}
	if filterIsActive {
		filters["isActive"] = isActive
	}

	response := fiber.Map{
		"products": products,
		"metadata": fiber.Map{
			"currentPage":  page,
			"totalPages":   totalPages,
			"totalItems":   totalCount,
			"itemsPerPage": limit,
			"hasNextPage":  page < totalPages,
			"hasPrevPage":  page > 1,
		},
		"filters": filters,
		"sorting": fiber.Map{
			"field": sortBy,
			"order": sortOrder,
		},
	}

	if len(products) == 0 {
		return utils.SendResponse(c, true, "No products found", response, http.StatusOK)
	}
	return utils.SendResponse(c, true, "Products fetched successfully", response, http.StatusOK)
}

// All product by vendorId
func FetchProductListByVendor(c *fiber.Ctx) error {
	vendorId, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || vendorId == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}
	return fetchProductList(c, vendorId, false, true)
}

// All product by Customer
func FetchProductListByCustomer(c *fiber.Ctx) error {
	vendorId := c.Query("vendorId", "")
	if vendorId == "" {
		logger.LogError("Vendor ID not found", nil)
		return utils.SendResponse(c, false, "Vendor ID is required", nil, http.StatusBadRequest)
	}
	isActive := c.QueryBool("isActive", true)
	return fetchProductList(c, vendorId, true, isActive)
}

func ModifyProductStatus(c *fiber.Ctx) error {
	vendorId, tokenError := utils.GetUserIdFromToken(c)
	if tokenError != nil || vendorId == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	var request struct {
		ProductID string `json:"productId" validate:"required"`
		IsActive  bool   `json:"isActive"`
	}
	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	query := `UPDATE products SET is_active = $1, updated_at = $2 WHERE id = $3 AND vendor_id = $4 RETURNING ` + db.ProductColumns
	updatedProduct, err := db.ScanProduct(pool.QueryRow(c.Context(), query, request.IsActive, time.Now().UnixMilli(), request.ProductID, vendorId))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return utils.SendResponse(c, false, "Product not found or you don't have permission to update it", nil, fiber.StatusNotFound)
		}
		logger.LogError("Error updating product availability", err)
		return utils.SendResponse(c, false, "Error updating product availability", nil, fiber.StatusInternalServerError)
	}

	syncDashboardProducts(updatedProduct)
	logger.LogInfo("Product availability updated successfully", map[string]interface{}{"productId": request.ProductID})
	return utils.SendResponse(c, true, "Product availability updated successfully", nil, fiber.StatusOK)
}

func UpdateProductsCategory(c *fiber.Ctx) error {
	var request struct {
		ProductIDs  []string `json:"productIds" binding:"required"`
		CategoryIDs []string `json:"categoryIds" binding:"required"`
	}
	if err := c.BodyParser(&request); err != nil {
		logger.LogError("Invalid input format", err)
		return utils.SendResponse(c, false, "Invalid input format", nil, http.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	tag, err := pool.Exec(c.Context(),
		`UPDATE products SET category_ids = $1, updated_at = $2 WHERE id = ANY($3)`,
		db.MarshalJSON(request.CategoryIDs, "[]"), time.Now().UnixMilli(), request.ProductIDs,
	)
	if err != nil {
		logger.LogError("Error updating product category", err)
		return utils.SendResponse(c, false, "Error updating product category", nil, http.StatusInternalServerError)
	}

	if tag.RowsAffected() == 0 {
		return utils.SendResponse(c, false, "No products found for the given IDs", nil, http.StatusOK)
	}
	return utils.SendResponse(c, true, "Product category updated successfully", nil, http.StatusOK)
}

func GetAllProducts(c *fiber.Ctx) error {
	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	rows, err := pool.Query(c.Context(), `SELECT `+db.ProductColumns+` FROM products ORDER BY created_at DESC`)
	if err != nil {
		logger.LogError("Error fetching products", err)
		return utils.SendResponse(c, false, "Error fetching products", nil, http.StatusInternalServerError)
	}
	defer rows.Close()

	var products []models.Product
	for rows.Next() {
		p, err := db.ScanProduct(rows)
		if err != nil {
			logger.LogError("Error parsing products", err)
			return utils.SendResponse(c, false, "Error parsing products", nil, http.StatusInternalServerError)
		}
		products = append(products, p)
	}

	if len(products) == 0 {
		return utils.SendResponse(c, false, "No products found", nil, http.StatusOK)
	}
	return utils.SendResponse(c, true, "Products fetched successfully", products, http.StatusOK)
}

func GetAllUniqueProducts(c *fiber.Ctx) error {
	name := c.Query("name", "")
	if name == "" {
		return utils.SendResponse(c, false, "No products found", nil, http.StatusOK)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, http.StatusInternalServerError)
	}

	rows, err := pool.Query(c.Context(),
		`SELECT DISTINCT ON (sku) `+db.ProductColumns+` FROM products WHERE name ILIKE $1 ORDER BY sku, created_at DESC LIMIT 10`,
		"%"+name+"%",
	)
	if err != nil {
		logger.LogError("Error fetching products", err)
		return utils.SendResponse(c, false, "Error fetching products", nil, http.StatusInternalServerError)
	}
	defer rows.Close()

	var products []models.Product
	for rows.Next() {
		p, err := db.ScanProduct(rows)
		if err != nil {
			logger.LogError("Error parsing products", err)
			return utils.SendResponse(c, false, "Error parsing products", nil, http.StatusInternalServerError)
		}
		products = append(products, p)
	}

	if len(products) == 0 {
		return utils.SendResponse(c, false, "No products found", nil, http.StatusOK)
	}
	return utils.SendResponse(c, true, "Products fetched successfully", products, http.StatusOK)
}
