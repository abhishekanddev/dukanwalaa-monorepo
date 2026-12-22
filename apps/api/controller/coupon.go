package controller

import (
	"errors"
	"fmt"
	"math"
	"time"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
	"github.com/gofiber/fiber/v2"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
)

// GetVendorCoupons
func GetVendorCoupons(c *fiber.Ctx) error {
	// Get the vendor ID from the request
	vendorID := c.Params("id")
	if vendorID == "" {
		logger.LogInfo("Vendor ID is required")
		return utils.SendResponse(c, false, "Vendor ID is required", nil, fiber.StatusBadRequest)
	}
	// Get the coupons from the database
	var coupons []models.Coupon
	cursor, err := initializers.CouponCollection().Find(c.Context(), bson.M{"vendor_id": vendorID})
	if err != nil {
		logger.LogError("Error getting coupons: ", err)
		return utils.SendResponse(c, false, "Error getting coupons", nil, fiber.StatusInternalServerError)
	}
	defer cursor.Close(c.Context())

	if err = cursor.All(c.Context(), &coupons); err != nil {
		logger.LogError("Error decoding coupons: ", err)
		return utils.SendResponse(c, false, "Error getting coupons", nil, fiber.StatusInternalServerError)
	}
	// Return success response
	return utils.SendResponse(c, true, "Coupons retrieved successfully", coupons, fiber.StatusOK)
}

// GetCouponByID retrieves a coupon by its ID
func GetCouponByID(c *fiber.Ctx) error {
	// Get the coupon ID from the URL parameters
	couponID := c.Params("id")
	if couponID == "" {
		logger.LogInfo("Coupon ID is required")
		return utils.SendResponse(c, false, "Coupon ID is required", nil, fiber.StatusBadRequest)
	}
	// Find the coupon in the database
	var coupon models.Coupon
	err := initializers.CouponCollection().FindOne(c.Context(), bson.M{"_id": couponID}).Decode(&coupon)
	if err != nil {
		if err.Error() == "mongo: no documents in result" {
			logger.LogInfo("Coupon not found: ", map[string]any{"couponID": couponID})
			return utils.SendResponse(c, false, "Coupon not found", nil, fiber.StatusNotFound)
		}
		logger.LogError("Error getting coupon: ", err)
		return utils.SendResponse(c, false, "Error getting coupon", nil, fiber.StatusInternalServerError)
	}
	// Return success response
	return utils.SendResponse(c, true, "Coupon retrieved successfully", coupon, fiber.StatusOK)
}

// CreateCoupon creates a new coupon
func CreateCoupon(c *fiber.Ctx) error {
	// Get the user ID from the token
	vendorID, err := utils.GetUserIdFromToken(c)
	if err != nil || vendorID == "" {
		logger.LogInfo("Customer ID is required")
		return utils.SendResponse(c, false, "Customer ID is required", nil, fiber.StatusBadRequest)
	}

	// Get the request body
	var coupon models.Coupon
	coupon.VendorID = vendorID
	coupon.CreatedAt = time.Now().UnixMilli()
	coupon.UpdatedAt = time.Now().UnixMilli()

	err = c.BodyParser(&coupon)
	if err != nil {
		logger.LogInfo("Error parsing request body: ", map[string]any{"error": err.Error()})
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}
	// Create the coupon
	_, err = initializers.CouponCollection().InsertOne(c.Context(), coupon)
	if err != nil {
		logger.LogError("Error creating coupon: ", err)
		return utils.SendResponse(c, false, "Error creating coupon", nil, fiber.StatusInternalServerError)
	}
	// Return success response
	return utils.SendResponse(c, true, "Coupon created successfully", coupon, fiber.StatusOK)
}

func EditCoupon(c *fiber.Ctx) error {
	// Parse request body into map for flexible partial updates
	var updateData map[string]interface{}
	if err := c.BodyParser(&updateData); err != nil {
		logger.LogInfo("Error parsing request body: ", map[string]interface{}{"error": err.Error()})
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	// Extract and validate Coupon ID
	idValue, exists := updateData["id"]
	if !exists {
		return utils.SendResponse(c, false, "Coupon ID is required", nil, fiber.StatusBadRequest)
	}

	// Convert to ObjectID
	couponID, err := primitive.ObjectIDFromHex(fmt.Sprintf("%v", idValue))
	if err != nil {
		return utils.SendResponse(c, false, "Invalid Coupon ID", nil, fiber.StatusBadRequest)
	}

	// Remove fields that should never be updated
	delete(updateData, "vendorId")
	delete(updateData, "createdAt")
	delete(updateData, "id") // avoid trying to update the _id itself

	// Check if anything left to update
	if len(updateData) == 0 {
		return utils.SendResponse(c, false, "No valid fields to update", nil, fiber.StatusBadRequest)
	}

	// Perform the update
	_, err = initializers.CouponCollection().UpdateOne(
		c.Context(),
		bson.M{"_id": couponID},
		bson.M{"$set": updateData},
	)
	if err != nil {
		logger.LogError("Error updating coupon: ", err)
		return utils.SendResponse(c, false, "Error updating coupon", nil, fiber.StatusInternalServerError)
	}

	return utils.SendResponse(c, true, "Coupon updated successfully", nil, fiber.StatusOK)
}

// DeleteCoupon deletes an existing coupon
func DeleteCoupon(c *fiber.Ctx) error {
	// Get the coupon ID from the URL parameters
	couponID := c.Params("id")
	if couponID == "" {
		logger.LogInfo("Coupon ID is required")
		return utils.SendResponse(c, false, "Coupon ID is required", nil, fiber.StatusBadRequest)
	}

	couponObjID, err := primitive.ObjectIDFromHex(couponID)
	if err != nil {
		logger.LogError("failed to find coupon", err)
		return utils.SendResponse(c, false, "failed to find coupon", nil, fiber.StatusBadRequest)
	}
	// Delete the coupon
	_, err = initializers.CouponCollection().DeleteOne(c.Context(), bson.M{"_id": couponObjID})
	if err != nil {
		logger.LogError("Error deleting coupon: ", err)
		return utils.SendResponse(c, false, "Error deleting coupon", nil, fiber.StatusInternalServerError)
	}
	// Return success response
	return utils.SendResponse(c, true, "Coupon deleted successfully", nil, fiber.StatusOK)
}

func ApplyCoupon(c *fiber.Ctx) error {
	//get customer id from token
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

	//parse request body
	err = c.BodyParser(&couponRequest)
	if err != nil {
		logger.LogInfo("Error parsing request body: ", map[string]interface{}{"error": err.Error()})
		return utils.SendResponse(c, false, "Error parsing request body", nil, fiber.StatusBadRequest)
	}

	//get coupon with coupon code from CouponCollection
	var coupon models.Coupon

	err = initializers.CouponCollection().FindOne(c.Context(), bson.M{"code": couponRequest.CouponCode}).Decode(&coupon)

	if err != nil {
		if err.Error() == "mongo: no documents in result" {
			logger.LogInfo("This coupon is not valid: " + couponRequest.CouponCode)
			return utils.SendResponse(c, false, "This coupon is not valid", nil, fiber.StatusNotFound)
		}
		//log error and return error response
		logger.LogError("Error getting coupon: ", err)
		return utils.SendResponse(c, false, "Error getting coupon", nil, fiber.StatusInternalServerError)
	}

	//check if coupon is valid
	couponValidation := validateCoupon(c, coupon, customerID, couponRequest.CartTotal)
	if couponValidation != nil {
		logger.LogInfo(couponValidation.Error())
		return utils.SendResponse(c, false, couponValidation.Error(), nil, fiber.StatusBadRequest)
	}

	//calculate discount amount based on coupon type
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
		//check if cart total is greater than reward trigger value
		if coupon.MinCartValue < coupon.RewardTriggerValue {
			discountAmount = coupon.RewardTriggerValue
		} else {
			discountAmount = 0
		}
	default:
		logger.LogInfo("Invalid coupon type")
		return utils.SendResponse(c, false, "Invalid coupon type", nil, fiber.StatusBadRequest)
	}

	//send neccessary data to the client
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
	//Return success response
	return utils.SendResponse(c, true, "Coupon applied successfully", couponData, fiber.StatusOK)
}

func validateCoupon(c *fiber.Ctx, coupon models.Coupon, customerID string, cartTotal float64) error {
	now := time.Now().UnixMilli()

	validFrom := int64(coupon.ValidFrom)
	validTill := int64(coupon.ValidTill)

	// 1. Basic validity checks
	if validFrom == 0 || validTill == 0 {
		return errors.New("coupon has invalid validity period")
	}

	if validFrom > validTill {
		return errors.New("coupon has invalid date range")
	}

	// 2. Active time window check
	if now < validFrom {
		return errors.New("coupon is not yet active")
	}

	if now > validTill {
		return errors.New("coupon has expired")
	}

	// 3. Active status check
	if !coupon.IsActive {
		return errors.New("coupon is not active")
	}

	// 4. Minimum cart value check
	if coupon.MinCartValue > 0 && cartTotal < coupon.MinCartValue {
		var requiredValue float64
		message := "Add ₹%.2f more to your cart to use this coupon"

		switch coupon.DiscountType {
		case models.DiscountTypeFreeProduct:
			if coupon.RewardTriggerValue > 0 {
				requiredValue = coupon.RewardTriggerValue
				message = "Spend ₹%.2f more to get the free product"
			} else {
				// Fallback to min cart value if reward trigger not set
				requiredValue = coupon.MinCartValue
			}
		case models.DiscountTypePercentage, models.DiscountTypeFixed:
			requiredValue = coupon.MinCartValue
		}

		// Validate against the correct required value
		if requiredValue > 0 && cartTotal < requiredValue {
			remaining := requiredValue - cartTotal

			// Format currency with 2 decimal places
			formattedRemaining := math.Round(remaining*100) / 100

			// Return specific error message
			return fmt.Errorf(message, formattedRemaining)
		}
	}

	// 5. User eligibility checks
	switch coupon.UserEligibility {
	case "specific":
		if !utils.Contains(coupon.EligibleUsers, customerID) {
			return errors.New("user not eligible for this coupon")
		}
	case "new":
		count, err := initializers.OrderCollection().CountDocuments(c.Context(),
			bson.M{"customerId": customerID})
		if err != nil || count > 0 {
			return errors.New("coupon only valid for new customers")
		}
	}

	// 6. Usage limit checks
	totalUsage, err := initializers.CouponUsageCollection().CountDocuments(c.Context(),
		bson.M{"coupon_id": coupon.ID})
	if err != nil {
		return errors.New("error validating coupon usage")
	}

	if coupon.UsageLimit > 0 && totalUsage >= int64(coupon.UsageLimit) {
		return errors.New("coupon usage limit reached")
	}

	// 7. Per-user usage check
	userUsage, err := initializers.CouponUsageCollection().CountDocuments(c.Context(),
		bson.M{"coupon_id": coupon.ID, "user_id": customerID})
	if err != nil {
		return errors.New("error validating user usage")
	}

	if coupon.UserUsageLimit > 0 && userUsage >= int64(coupon.UserUsageLimit) {
		return errors.New("user usage limit reached for this coupon")
	}

	// 8. Coupon type-specific validation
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
