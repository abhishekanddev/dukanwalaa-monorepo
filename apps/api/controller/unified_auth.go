package controller

import (
	"context"
	"errors"
	"strings"
	"time"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/generate"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/service"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5"
)

func resolveUnifiedAccounts(ctx context.Context, userID string) (models.Customer, bool, models.Vendor, bool, error) {
	pool := initializers.GetDB()
	if pool == nil {
		return models.Customer{}, false, models.Vendor{}, false, errors.New("database not initialized")
	}

	var customer models.Customer
	var vendor models.Vendor
	hasCustomer := false
	hasVendor := false

	if cRow, err := db.ScanCustomer(pool.QueryRow(ctx, `SELECT `+db.CustomerColumns+` FROM customers WHERE id = $1 LIMIT 1`, userID)); err == nil {
		customer = cRow
		hasCustomer = true
	}
	if vRow, err := db.ScanVendor(pool.QueryRow(ctx, `SELECT `+db.VendorColumns+` FROM vendors WHERE id = $1 LIMIT 1`, userID)); err == nil {
		vendor = vRow
		hasVendor = true
	}

	if hasCustomer && !hasVendor {
		email := strings.TrimSpace(strings.ToLower(customer.Email))
		mobile := strings.TrimSpace(customer.Mobile)
		if email != "" {
			if vRow, err := db.ScanVendor(pool.QueryRow(ctx, `SELECT `+db.VendorColumns+` FROM vendors WHERE LOWER(email) = $1 LIMIT 1`, email)); err == nil {
				vendor = vRow
				hasVendor = true
			}
		}
		if !hasVendor && mobile != "" {
			if vRow, err := db.ScanVendor(pool.QueryRow(ctx, `SELECT `+db.VendorColumns+` FROM vendors WHERE mobile = $1 LIMIT 1`, mobile)); err == nil {
				vendor = vRow
				hasVendor = true
			}
		}
	}

	if hasVendor && !hasCustomer {
		email := strings.TrimSpace(strings.ToLower(vendor.Email))
		mobile := strings.TrimSpace(vendor.Mobile)
		if email != "" {
			if cRow, err := db.ScanCustomer(pool.QueryRow(ctx, `SELECT `+db.CustomerColumns+` FROM customers WHERE LOWER(email) = $1 LIMIT 1`, email)); err == nil {
				customer = cRow
				hasCustomer = true
			}
		}
		if !hasCustomer && mobile != "" {
			if cRow, err := db.ScanCustomer(pool.QueryRow(ctx, `SELECT `+db.CustomerColumns+` FROM customers WHERE mobile = $1 LIMIT 1`, mobile)); err == nil {
				customer = cRow
				hasCustomer = true
			}
		}
	}

	return customer, hasCustomer, vendor, hasVendor, nil
}

// GetUnifiedProfile returns both customer and linked vendor accounts plus role-scoped JWTs.
func GetUnifiedProfile(c *fiber.Ctx) error {
	userID, err := utils.GetUserIdFromToken(c)
	if err != nil || userID == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	customer, hasCustomer, vendor, hasVendor, err := resolveUnifiedAccounts(c.Context(), userID)
	if err != nil {
		logger.LogError("Failed to resolve unified profile", err)
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	if !hasCustomer && !hasVendor {
		return utils.SendResponse(c, false, "Account not found", nil, fiber.StatusNotFound)
	}

	roles := []string{}
	var customerToken, vendorToken string
	var custOut, vendOut interface{}

	if hasCustomer {
		roles = append(roles, "CUSTOMER")
		customerToken, _ = generate.TokenGeneratorfunc(customer.ID)
		custOut, _ = service.FilterNonEmptyFields(customer)
	}
	if hasVendor {
		roles = append(roles, "SELLER")
		vendorToken, _ = generate.TokenGeneratorfunc(vendor.ID)
		vendOut, _ = service.FilterNonEmptyFields(vendor)
	}

	return utils.SendResponse(c, true, "Unified profile retrieved successfully", fiber.Map{
		"hasCustomer":   hasCustomer,
		"hasStore":      hasVendor,
		"roles":         roles,
		"customer":      custOut,
		"vendor":        vendOut,
		"customerToken": customerToken,
		"vendorToken":   vendorToken,
	}, fiber.StatusOK)
}

// SwitchUnifiedRole switches between CUSTOMER and SELLER contexts under one login.
func SwitchUnifiedRole(c *fiber.Ctx) error {
	userID, err := utils.GetUserIdFromToken(c)
	if err != nil || userID == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	var req struct {
		TargetRole string `json:"targetRole"`
	}
	if err := c.BodyParser(&req); err != nil {
		return utils.SendResponse(c, false, "Invalid request body", nil, fiber.StatusBadRequest)
	}
	role := strings.ToUpper(strings.TrimSpace(req.TargetRole))

	customer, hasCustomer, vendor, hasVendor, err := resolveUnifiedAccounts(c.Context(), userID)
	if err != nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	if role == "SELLER" || role == "VENDOR" {
		if !hasVendor {
			return utils.SendResponse(c, false, "No store linked to this account yet", nil, fiber.StatusNotFound)
		}
		tok, err := generate.TokenGeneratorfunc(vendor.ID)
		if err != nil {
			return utils.SendResponse(c, false, "Failed to generate seller token", nil, fiber.StatusInternalServerError)
		}
		res, _ := service.FilterNonEmptyFields(vendor)
		return utils.SendResponse(c, true, "Switched to Seller Studio", fiber.Map{
			"role":   "SELLER",
			"token":  tok,
			"vendor": res,
		}, fiber.StatusOK)
	}

	if role == "CUSTOMER" || role == "BUYER" {
		if !hasCustomer && hasVendor {
			pool := initializers.GetDB()
			now := time.Now().UnixMilli()
			customer = models.Customer{
				ID:          initializers.NewID(),
				DisplayName: vendor.Name,
				FirstName:   vendor.Name,
				Email:       vendor.Email,
				Mobile:      vendor.Mobile,
				Status:      "ACTIVE",
				AuthMethod:  vendor.AuthMethod,
				GoogleID:    vendor.GoogleID,
				CreatedAt:   now,
				UpdatedAt:   now,
			}
			_, insErr := pool.Exec(c.Context(),
				`INSERT INTO customers (id, first_name, display_name, mobile, email, status, google_id, auth_method, created_at, updated_at)
				 VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)`,
				customer.ID, customer.FirstName, customer.DisplayName, customer.Mobile, customer.Email,
				customer.Status, customer.GoogleID, customer.AuthMethod, customer.CreatedAt, customer.UpdatedAt,
			)
			if insErr != nil {
				return utils.SendResponse(c, false, "Failed to provision customer profile", nil, fiber.StatusInternalServerError)
			}
			hasCustomer = true
		}
		if !hasCustomer {
			return utils.SendResponse(c, false, "Customer account not found", nil, fiber.StatusNotFound)
		}
		tok, err := generate.TokenGeneratorfunc(customer.ID)
		if err != nil {
			return utils.SendResponse(c, false, "Failed to generate customer token", nil, fiber.StatusInternalServerError)
		}
		res, _ := service.FilterNonEmptyFields(customer)
		return utils.SendResponse(c, true, "Switched to Buyer Mode", fiber.Map{
			"role":     "CUSTOMER",
			"token":    tok,
			"customer": res,
		}, fiber.StatusOK)
	}

	return utils.SendResponse(c, false, "Invalid targetRole (expected CUSTOMER or SELLER)", nil, fiber.StatusBadRequest)
}

// CreateUnifiedStore registers a store for an already signed-in customer inside the unified app.
func CreateUnifiedStore(c *fiber.Ctx) error {
	userID, err := utils.GetUserIdFromToken(c)
	if err != nil || userID == "" {
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	var req struct {
		BusinessName    string  `json:"businessName"`
		BusinessAddress string  `json:"businessAddress"`
		BusinessPinCode int     `json:"businessPinCode"`
		Mobile          string  `json:"mobile"`
		Latitude        float64 `json:"latitude"`
		Longitude       float64 `json:"longitude"`
	}
	if err := c.BodyParser(&req); err != nil {
		return utils.SendResponse(c, false, "Invalid request body", nil, fiber.StatusBadRequest)
	}
	if strings.TrimSpace(req.BusinessName) == "" {
		return utils.SendResponse(c, false, "Business name is required", nil, fiber.StatusBadRequest)
	}

	customer, hasCustomer, existingVendor, hasVendor, err := resolveUnifiedAccounts(c.Context(), userID)
	if err != nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}
	if hasVendor {
		tok, _ := generate.TokenGeneratorfunc(existingVendor.ID)
		res, _ := service.FilterNonEmptyFields(existingVendor)
		return utils.SendResponse(c, true, "Store already linked", fiber.Map{"vendor": res, "token": tok}, fiber.StatusOK)
	}
	if !hasCustomer {
		return utils.SendResponse(c, false, "Customer account not found", nil, fiber.StatusNotFound)
	}

	if req.Latitude == 0 && req.Longitude == 0 {
		req.Latitude = 27.1667
		req.Longitude = 80.3500
	}
	if req.BusinessPinCode == 0 {
		req.BusinessPinCode = 241126
	}
	if strings.TrimSpace(req.BusinessAddress) == "" {
		req.BusinessAddress = "Kachhauna, Balamau, Hardoi, Uttar Pradesh"
	}
	mobile := strings.TrimSpace(req.Mobile)
	if mobile == "" {
		mobile = customer.Mobile
	}
	ownerName := customer.DisplayName
	if ownerName == "" {
		ownerName = req.BusinessName
	}

	now := time.Now().UnixMilli()
	vendor := models.Vendor{
		ID:                      initializers.NewID(),
		Name:                    ownerName,
		Mobile:                  mobile,
		Email:                   customer.Email,
		BusinessName:            req.BusinessName,
		BusinessMobile:          mobile,
		BusinessAddress:         req.BusinessAddress,
		BusinessPinCode:         req.BusinessPinCode,
		PlatformFee:             5,
		DeliveryCharge:          30,
		DeliveryRadius:          25000,
		FreeDeliveryOrderAmount: 499,
		MinOrderSizeAmount:      99,
		Location: models.GeoJSON{
			Type:        "Point",
			Coordinates: []float64{req.Longitude, req.Latitude},
		},
		Status:       "ACTIVE",
		Role:         "Owner",
		IsStoreOpen:  true,
		PaymentModes: []string{"COD", "ONLINE"},
		Permissions: models.VendorPermissions{
			CanAcceptOrder:   true,
			CanManageStock:   true,
			CanDeliverOrders: true,
		},
		GoogleID:   customer.GoogleID,
		AuthMethod: customer.AuthMethod,
		CreatedAt:  now,
		UpdatedAt:  now,
	}
	vendor.DeliveryTime.MinTime = 30
	vendor.DeliveryTime.MaxTime = 60

	pool := initializers.GetDB()
	_, err = pool.Exec(c.Context(),
		`INSERT INTO vendors (
			id, name, mobile, email, business_name, business_mobile, business_address, business_pincode,
			platform_fee, delivery_charge, delivery_radius, free_delivery_order_amount, min_order_size_amount,
			delivery_time, location, status, role, permissions, is_store_open, payment_modes,
			google_id, auth_method, created_at, updated_at
		) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22,$23,$24)`,
		vendor.ID, vendor.Name, vendor.Mobile, vendor.Email, vendor.BusinessName, vendor.BusinessMobile,
		vendor.BusinessAddress, vendor.BusinessPinCode, vendor.PlatformFee, vendor.DeliveryCharge, vendor.DeliveryRadius,
		vendor.FreeDeliveryOrderAmount, vendor.MinOrderSizeAmount,
		db.MarshalJSON(vendor.DeliveryTime, "{}"), db.MarshalJSON(vendor.Location, "{}"),
		vendor.Status, vendor.Role, db.MarshalJSON(vendor.Permissions, "{}"), vendor.IsStoreOpen,
		db.MarshalJSON(vendor.PaymentModes, "[]"), vendor.GoogleID, vendor.AuthMethod, vendor.CreatedAt, vendor.UpdatedAt,
	)
	if err != nil && !errors.Is(err, pgx.ErrNoRows) {
		logger.LogError("Failed to create unified store", err)
		return utils.SendResponse(c, false, "Failed to create store", nil, fiber.StatusInternalServerError)
	}

	tok, _ := generate.TokenGeneratorfunc(vendor.ID)
	res, _ := service.FilterNonEmptyFields(vendor)
	return utils.SendResponse(c, true, "Store created successfully", fiber.Map{"vendor": res, "token": tok}, fiber.StatusCreated)
}
