package service

//get coupon by id and vendor id
import (
	"context"
	"fmt"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
)

func GetCouponByIDAndVendorID(couponID string, vendorID string) (models.Coupon, error) {
	// Convert couponID to ObjectID
	couponObjID, err := primitive.ObjectIDFromHex(couponID)
	if err != nil {
		logger.LogError("failed to find coupon1231213", err)
		return models.Coupon{}, err
	}

	// Create a filter to find the coupon by ID and vendor ID
	filter := bson.M{
		"_id":       couponObjID,
		"vendor_id": vendorID,
	}
	// Find the coupon in the database
	collection := initializers.CouponCollection()
	var coupon models.Coupon
	err = collection.FindOne(context.Background(), filter).Decode(&coupon)
	if err != nil {
		logger.LogError("failed to find coupon", err)
		return models.Coupon{}, err
	}

	// Return the coupon
	return coupon, nil
}

// AddCouponUsage logs a coupon usage for a given user
func AddCouponUsage(ctx context.Context, couponID, userID string) error {
	// Validate input
	if couponID == "" || userID == "" {
		logger.LogError("couponID and userID cannot be empty", nil)
		return fmt.Errorf("couponID and userID cannot be empty")
	}

	// Create a new coupon usage record
	couponUsage := models.CouponUsage{
		CouponID: couponID,
		UserID:   userID,
		UsedAt:   utils.GetCurrentTimestamp(),
	}

	// Insert the coupon usage record into the database
	collection := initializers.CouponUsageCollection()
	_, err := collection.InsertOne(ctx, couponUsage)
	logger.LogInfo("coupon usage logged", map[string]interface{}{
		"couponID": couponID})
	if err != nil {
		logger.LogError("failed to insert coupon usage", err)
		return fmt.Errorf("failed to log coupon usage: %v", err)
	}

	return nil
}
