package controller

import (
	"encoding/json"
	"sort"
	"strconv"
	"strings"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
)

type PublicStoreCard struct {
	Vendor        models.Vendor `json:"vendor"`
	DistanceKm    float64       `json:"distanceKm"`
	ProductCount  int           `json:"productCount"`
	CategoryNames []string      `json:"categoryNames"`
}

// GetPublicNearbyStores lists active local shops with category & product summaries without requiring login.
func GetPublicNearbyStores(c *fiber.Ctx) error {
	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	lat := c.QueryFloat("lat", 27.1667)
	lng := c.QueryFloat("lng", 80.3500)
	pincode := c.QueryInt("pincode", 0)

	rows, err := pool.Query(c.Context(), `SELECT `+db.VendorColumns+` FROM vendors WHERE status = 'ACTIVE' ORDER BY created_at ASC`)
	if err != nil {
		return utils.SendResponse(c, false, "Failed to load stores", nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	var cards []PublicStoreCard
	for rows.Next() {
		v, err := db.ScanVendor(rows)
		if err != nil {
			continue
		}
		if pincode > 0 && v.BusinessPinCode != pincode {
			continue
		}

		distKm := 0.5
		if len(v.Location.Coordinates) >= 2 {
			distMeters := haversineMeters(lat, lng, v.Location.Coordinates[1], v.Location.Coordinates[0])
			distKm = float64(int((distMeters/1000.0)*10+0.5)) / 10.0
			if pincode == 0 && v.DeliveryRadius > 0 && distMeters > v.DeliveryRadius && len(cards) > 0 {
				// Still include if user didn't pass strict pincode, or check radius when GPS coords are provided
				if c.Query("lat") != "" && distMeters > v.DeliveryRadius {
					continue
				}
			}
		}

		var pCount int
		_ = pool.QueryRow(c.Context(), `SELECT COUNT(*) FROM products WHERE vendor_id = $1 AND is_active = TRUE`, v.ID).Scan(&pCount)

		catNames := []string{}
		cRows, cErr := pool.Query(c.Context(), `SELECT name FROM categories WHERE vendor_id = $1 AND is_active = TRUE ORDER BY position ASC LIMIT 5`, v.ID)
		if cErr == nil {
			for cRows.Next() {
				var name string
				if err := cRows.Scan(&name); err == nil {
					catNames = append(catNames, name)
				}
			}
			cRows.Close()
		}

		cards = append(cards, PublicStoreCard{
			Vendor:        v,
			DistanceKm:    distKm,
			ProductCount:  pCount,
			CategoryNames: catNames,
		})
	}

	sort.Slice(cards, func(i, j int) bool {
		return cards[i].DistanceKm < cards[j].DistanceKm
	})

	return utils.SendResponse(c, true, "Stores fetched successfully", cards, fiber.StatusOK)
}

// GetPublicStorefront returns a store's full public catalog (vendor, categories, banners, dashboards, products).
func GetPublicStorefront(c *fiber.Ctx) error {
	vendorID := c.Params("vendorId")
	if vendorID == "" {
		return utils.SendResponse(c, false, "Vendor ID is required", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	vendor, err := db.ScanVendor(pool.QueryRow(c.Context(), `SELECT `+db.VendorColumns+` FROM vendors WHERE id = $1 LIMIT 1`, vendorID))
	if err != nil {
		return utils.SendResponse(c, false, "Store not found", nil, fiber.StatusNotFound)
	}

	categories := []models.Category{}
	if rows, err := pool.Query(c.Context(), `SELECT id, vendor_id, name, image_url, product_count, is_active, position, created_at, updated_at FROM categories WHERE vendor_id = $1 AND is_active = TRUE ORDER BY position ASC`, vendorID); err == nil {
		for rows.Next() {
			var cat models.Category
			if err := rows.Scan(&cat.ID, &cat.VendorID, &cat.Name, &cat.ImageUrl, &cat.ProductCount, &cat.IsActive, &cat.Position, &cat.CreatedAt, &cat.UpdatedAt); err == nil {
				categories = append(categories, cat)
			}
		}
		rows.Close()
	}

	banners := []models.Banner{}
	if rows, err := pool.Query(c.Context(), `SELECT id, vendor_id, name, image_url, type, data, created_at, updated_at FROM banners WHERE vendor_id = $1`, vendorID); err == nil {
		for rows.Next() {
			var b models.Banner
			if err := rows.Scan(&b.ID, &b.VendorID, &b.Name, &b.ImageUrl, &b.Type, &b.Data, &b.CreatedAt, &b.UpdatedAt); err == nil {
				banners = append(banners, b)
			}
		}
		rows.Close()
	}

	dashboards := []models.Dashboard{}
	if rows, err := pool.Query(c.Context(), `SELECT id, title, vendor_id, products, metadata, created_at, updated_at FROM dashboards WHERE vendor_id = $1`, vendorID); err == nil {
		for rows.Next() {
			var d models.Dashboard
			var pRaw, mRaw []byte
			if err := rows.Scan(&d.ID, &d.Title, &d.VendorID, &pRaw, &mRaw, &d.CreatedAt, &d.UpdatedAt); err == nil {
				_ = json.Unmarshal(pRaw, &d.Products)
				_ = json.Unmarshal(mRaw, &d.Metadata)
				dashboards = append(dashboards, d)
			}
		}
		rows.Close()
	}

	limit := c.QueryInt("limit", 120)
	if limit <= 0 || limit > 200 {
		limit = 120
	}
	products := []models.Product{}
	if rows, err := pool.Query(c.Context(), `SELECT `+db.ProductColumns+` FROM products WHERE vendor_id = $1 AND is_active = TRUE ORDER BY created_at DESC LIMIT $2`, vendorID, limit); err == nil {
		for rows.Next() {
			if p, err := db.ScanProduct(rows); err == nil {
				products = append(products, p)
			}
		}
		rows.Close()
	}

	return utils.SendResponse(c, true, "Storefront fetched successfully", fiber.Map{
		"vendor":     vendor,
		"categories": categories,
		"banners":    banners,
		"dashboards": dashboards,
		"products":   products,
	}, fiber.StatusOK)
}

// SearchPublicStorefront searches active products across all local shops.
func SearchPublicStorefront(c *fiber.Ctx) error {
	q := strings.TrimSpace(c.Query("q", ""))
	catQuery := strings.TrimSpace(c.Query("category", ""))
	limitStr := c.Query("limit", "40")
	limit, err := strconv.Atoi(limitStr)
	if err != nil || limit <= 0 || limit > 100 {
		limit = 40
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	pattern := "%" + q + "%"
	catPattern := "%" + catQuery + "%"
	rows, err := pool.Query(c.Context(),
		`SELECT `+db.ProductColumns+` FROM products
		 WHERE is_active = TRUE
		   AND ($1 = '%%' OR name ILIKE $1 OR description ILIKE $1 OR sku ILIKE $1 OR attributes::text ILIKE $1)
		   AND ($2 = '%%' OR attributes::text ILIKE $2)
		 ORDER BY created_at DESC LIMIT $3`,
		pattern, catPattern, limit,
	)
	if err != nil {
		return utils.SendResponse(c, false, "Search failed", nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	products := []models.Product{}
	for rows.Next() {
		if p, err := db.ScanProduct(rows); err == nil {
			products = append(products, p)
		}
	}

	return utils.SendResponse(c, true, "Search results fetched", products, fiber.StatusOK)
}
