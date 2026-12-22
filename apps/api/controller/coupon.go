package controller

import (
	"errors"
	"fmt"
	"math"
	"strings"
	"time"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"github.com/jackc/pgx/v5"
)

// GetVendorCoupons retrieves all coupons for a vendor
func GetVendorCoupons(c *fiber.Ctx) error {
	vendorID := c.Params("id")
	if vendorID == "" {
		logger.LogInfo("Vendor ID is required")
		return utils.SendResponse(c, false, "Vendor ID is required", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	rows, err := pool.Query(c.Context(), `SELECT `+db.CouponColumns+` FROM coupons WHERE vendor_id = $1`, vendorID)
	if err != nil {
		logger.LogError("Error getting coupons: ", err)
		return utils.SendResponse(c, false, "Error getting coupons", nil, fiber.StatusInternalServerError)
	}
	defer rows.Close()

	var coupons []models.Coupon
	for rows.Next() {
		cp, err := db.ScanCoupon(rows)
		if err != nil {
			logger.LogError("Error decoding coupons: ", err)
			return utils.SendResponse(c, false, "Error getting coupons", nil, fiber.StatusInternalServerError)
		}
		coupons = append(coupons, cp)
	}

	return utils.SendResponse(c, true, "Coupons retrieved successfully", coupons, fiber.StatusOK)
}

// GetCouponByID retrieves a coupon by its ID
func GetCouponByID(c *fiber.Ctx) error {
	couponID := c.Params("id")
	if couponID == "" {
		logger.LogInfo("Coupon ID is required")
		return utils.SendResponse(c, false, "Coupon ID is required", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	coupon, err := db.ScanCoupon(pool.QueryRow(c.Context(), `SELECT `+db.CouponColumns+` FROM coupons WHERE id = $1`, couponID))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			logger.LogInfo("Coupon not found: ", map[string]any{"couponID": couponID})
			return utils.SendResponse(c, false, "Coupon not found", nil, fiber.StatusNotFound)
		}
		logger.LogError("Error getting coupon: ", err)
		return utils.SendResponse(c, false, "Error getting coupon", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Coupon retrieved successfully", coupon, fiber.StatusOK)
}

// CreateCoupon creates a new coupon
func CreateCoupon(c *fiber.Ctx) error {
	vendorID, err := utils.GetUserIdFromToken(c)
	if err != nil || vendorID == "" {
		logger.LogInfo("Customer ID is required")
		return utils.SendResponse(c, false, "Customer ID is required", nil, fiber.StatusBadRequest)
	}

	var coupon models.Coupon
	if err := c.BodyParser(&coupon); err != nil {
		logger.LogInfo("Error parsing request body: ", map[string]any{"error": err.Error()})
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	coupon.ID = initializers.NewID()
	coupon.VendorID = vendorID
	coupon.CreatedAt = time.Now().UnixMilli()
	coupon.UpdatedAt = coupon.CreatedAt

	_, err = pool.Exec(c.Context(),
		`INSERT INTO coupons (
			id, vendor_id, code, description, discount_type, discount_value, max_discount, min_cart_value,
			user_eligibility, eligible_users, valid_from, valid_till, usage_limit, user_usage_limit,
			reward_product_id, reward_product_name, reward_product_image, reward_trigger_value, is_active, created_at, updated_at
		) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21)`,
		coupon.ID, coupon.VendorID, coupon.Code, coupon.Description, coupon.DiscountType, coupon.DiscountValue,
		coupon.MaxDiscount, coupon.MinCartValue, coupon.UserEligibility, db.MarshalJSON(coupon.EligibleUsers, "[]"),
		coupon.ValidFrom, coupon.ValidTill, coupon.UsageLimit, coupon.UserUsageLimit,
		coupon.RewardProductID, coupon.RewardProductName, coupon.RewardProductImage, coupon.RewardTriggerValue,
		coupon.IsActive, coupon.CreatedAt, coupon.UpdatedAt,
	)
	if err != nil {
		logger.LogError("Error creating coupon: ", err)
		return utils.SendResponse(c, false, "Error creating coupon", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Coupon created successfully", coupon, fiber.StatusOK)
}

func EditCoupon(c *fiber.Ctx) error {
	var updateData map[string]interface{}
	if err := c.BodyParser(&updateData); err != nil {
		logger.LogInfo("Error parsing request body: ", map[string]interface{}{"error": err.Error()})
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	idValue, exists := updateData["id"]
	if !exists || fmt.Sprintf("%v", idValue) == "" {
		return utils.SendResponse(c, false, "Coupon ID is required", nil, fiber.StatusBadRequest)
	}
	couponID := fmt.Sprintf("%v", idValue)

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	allowedCols := map[string]string{
		"code":               "code",
		"description":        "description",
		"discountType":       "discount_type",
		"discount_type":      "discount_type",
		"discountValue":      "discount_value",
		"discount_value":     "discount_value",
		"maxDiscount":        "max_discount",
		"max_discount":       "max_discount",
		"minCartValue":       "min_cart_value",
		"min_cart_value":     "min_cart_value",
		"userEligibility":    "user_eligibility",
		"user_eligibility":   "user_eligibility",
		"eligibleUsers":      "eligible_users",
		"eligible_users":     "eligible_users",
		"validFrom":          "valid_from",
		"valid_from":         "valid_from",
		"validTill":          "valid_till",
		"valid_till":         "valid_till",
		"usageLimit":         "usage_limit",
		"usage_limit":        "usage_limit",
		"userUsageLimit":     "user_usage_limit",
		"user_usage_limit":   "user_usage_limit",
		"rewardProductId":    "reward_product_id",
		"reward_product_id":  "reward_product_id",
		"rewardProductName":  "reward_product_name",
		"rewardProductImage": "reward_product_image",
		"rewardTriggerValue": "reward_trigger_value",
		"isActive":           "is_active",
		"is_active":          "is_active",
	}

	var setClauses []string
	var args []interface{}
	argIdx := 1

	for key, val := range updateData {
		col, ok := allowedCols[key]
		if !ok {
			continue
		}
		if col == "eligible_users" {
			val = db.MarshalJSON(val, "[]")
		}
		setClauses = append(setClauses, fmt.Sprintf("%s = $%d", col, argIdx))
		args = append(args, val)
		argIdx++
	}

	if len(setClauses) == 0 {
		return utils.SendResponse(c, false, "No valid fields to update", nil, fiber.StatusBadRequest)
	}

	setClauses = append(setClauses, fmt.Sprintf("updated_at = $%d", argIdx))
	args = append(args, time.Now().UnixMilli())
	argIdx++
	args = append(args, couponID)

	query := fmt.Sprintf(`UPDATE coupons SET %s WHERE id = $%d`, strings.Join(setClauses, ", "), argIdx)
	if _, err := pool.Exec(c.Context(), query, args...); err != nil {
		logger.LogError("Error updating coupon: ", err)
		return utils.SendResponse(c, false, "Error updating coupon", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Coupon updated successfully", nil, fiber.StatusOK)
}

// DeleteCoupon deletes an existing coupon
func DeleteCoupon(c *fiber.Ctx) error {
	couponID := c.Params("id")
	if couponID == "" {
		logger.LogInfo("Coupon ID is required")
		return utils.SendResponse(c, false, "Coupon ID is required", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	if _, err := pool.Exec(c.Context(), `DELETE FROM coupons WHERE id = $1`, couponID); err != nil {
		logger.LogError("Error deleting coupon: ", err)
		return utils.SendResponse(c, false, "Error deleting coupon", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Coupon deleted successfully", nil, fiber.StatusOK)
}

func ApplyCoupon(c *fiber.Ctx) error {
	customerID, err := utils.GetUserIdFromToken(c)
	if err != nil || customerID == "" {
		logger.LogInfo("Unauthorized access: Invalid token")
		return utils.SendResponse(c, false, "Unauthorized access", nil, fiber.StatusUnauthorized)
	}

	type CouponRequest struct {
		CouponCode string  `json:"coupon_code"`
		CartTotal  float64 `json:"cart_total"`
	}
	var couponRequest CouponRequest
	if err := c.BodyParser(&couponRequest); err != nil {
		logger.LogInfo("Error parsing request body: ", map[string]interface{}{"error": err.Error()})
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	pool := initializers.GetDB()
	if pool == nil {
		return utils.SendResponse(c, false, "Database not initialized", nil, fiber.StatusInternalServerError)
	}

	coupon, err := db.ScanCoupon(pool.QueryRow(c.Context(), `SELECT `+db.CouponColumns+` FROM coupons WHERE code = $1 LIMIT 1`, couponRequest.CouponCode))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			logger.LogInfo("This coupon is not valid: " + couponRequest.CouponCode)
			return utils.SendResponse(c, false, "This coupon is not valid", nil, fiber.StatusNotFound)
		}
		logger.LogError("Error getting coupon: ", err)
		return utils.SendResponse(c, false, "Error getting coupon", nil, fiber.StatusInternalServerError)
	}

	if couponValidation := validateCoupon(c, coupon, customerID, couponRequest.CartTotal); couponValidation != nil {
		logger.LogInfo(couponValidation.Error())
		return utils.SendResponse(c, false, couponValidation.Error(), nil, fiber.StatusBadRequest)
	}

	var discountAmount float64
	switch coupon.DiscountType {
	case models.DiscountTypePercentage:
		discountAmount = coupon.DiscountValue / 100 * couponRequest.CartTotal
		if coupon.MaxDiscount > 0 && discountAmount > coupon.MaxDiscount {
			discountAmount = coupon.MaxDiscount
		}
	case models.DiscountTypeFixed:
		discountAmount = coupon.DiscountValue
	case models.DiscountTypeFreeProduct:
		if coupon.MinCartValue < coupon.RewardTriggerValue {
			discountAmount = coupon.RewardTriggerValue
		}
	default:
		logger.LogInfo("Invalid coupon type")
		return utils.SendResponse(c, false, "Invalid coupon type", nil, fiber.StatusBadRequest)
	}

	couponData := models.Coupon{
		ID:                 coupon.ID,
		Code:               coupon.Code,
		Description:        coupon.Description,
		DiscountType:       coupon.DiscountType,
		DiscountValue:      coupon.DiscountValue,
		MaxDiscount:        coupon.MaxDiscount,
		MinCartValue:       coupon.MinCartValue,
		RewardProductID:    coupon.RewardProductID,
		RewardProductName:  coupon.RewardProductName,
		RewardProductImage: coupon.RewardProductImage,
		DiscountAmount:     discountAmount,
	}
	return utils.SendResponse(c, true, "Coupon applied successfully", couponData, fiber.StatusOK)
}

func validateCoupon(c *fiber.Ctx, coupon models.Coupon, customerID string, cartTotal float64) error {
	now := time.Now().UnixMilli()
	validFrom := int64(coupon.ValidFrom)
	validTill := int64(coupon.ValidTill)

	if validFrom == 0 || validTill == 0 {
		return errors.New("coupon has invalid validity period")
	}
	if validFrom > validTill {
		return errors.New("coupon has invalid date range")
	}
	if now < validFrom {
		return errors.New("coupon is not yet active")
	}
	if now > validTill {
		return errors.New("coupon has expired")
	}
	if !coupon.IsActive {
		return errors.New("coupon is not active")
	}

	if coupon.MinCartValue > 0 && cartTotal < coupon.MinCartValue {
		var requiredValue float64
		message := "Add ₹%.2f more to your cart to use this coupon"

		switch coupon.DiscountType {
		case models.DiscountTypeFreeProduct:
			if coupon.RewardTriggerValue > 0 {
				requiredValue = coupon.RewardTriggerValue
				message = "Spend ₹%.2f more to get the free product"
			} else {
				requiredValue = coupon.MinCartValue
			}
		case models.DiscountTypePercentage, models.DiscountTypeFixed:
			requiredValue = coupon.MinCartValue
		}

		if requiredValue > 0 && cartTotal < requiredValue {
			remaining := requiredValue - cartTotal
			formattedRemaining := math.Round(remaining*100) / 100
			return fmt.Errorf(message, formattedRemaining)
		}
	}

	pool := initializers.GetDB()
	if pool == nil {
		return errors.New("database not initialized")
	}

	switch coupon.UserEligibility {
	case "specific":
		if !utils.Contains(coupon.EligibleUsers, customerID) {
			return errors.New("user not eligible for this coupon")
		}
	case "new":
		var count int64
		err := pool.QueryRow(c.Context(), `SELECT COUNT(*) FROM orders WHERE customer_id = $1`, customerID).Scan(&count)
		if err != nil || count > 0 {
			return errors.New("coupon only valid for new customers")
		}
	}

	var totalUsage int64
	if err := pool.QueryRow(c.Context(), `SELECT COUNT(*) FROM coupon_usages WHERE coupon_id = $1`, coupon.ID).Scan(&totalUsage); err != nil {
		return errors.New("error validating coupon usage")
	}
	if coupon.UsageLimit > 0 && totalUsage >= int64(coupon.UsageLimit) {
		return errors.New("coupon usage limit reached")
	}

	var userUsage int64
	if err := pool.QueryRow(c.Context(), `SELECT COUNT(*) FROM coupon_usages WHERE coupon_id = $1 AND user_id = $2`, coupon.ID, customerID).Scan(&userUsage); err != nil {
		return errors.New("error validating user usage")
	}
	if coupon.UserUsageLimit > 0 && userUsage >= int64(coupon.UserUsageLimit) {
		return errors.New("user usage limit reached for this coupon")
	}

	switch coupon.DiscountType {
	case models.DiscountTypePercentage:
		if coupon.DiscountValue <= 0 || coupon.DiscountValue > 100 {
			return errors.New("invalid percentage discount value")
		}
	case models.DiscountTypeFixed:
		if coupon.DiscountValue <= 0 {
			return errors.New("invalid fixed discount value")
		}
	case models.DiscountTypeFreeProduct:
		if coupon.RewardProductID == "" {
			return errors.New("missing reward product for free item coupon")
		}
		if coupon.RewardTriggerValue > 0 && cartTotal < coupon.RewardTriggerValue {
			return fmt.Errorf("cart needs ₹%.2f more for free product", coupon.RewardTriggerValue-cartTotal)
		}
	}

	return nil
}
