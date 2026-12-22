package service

import (
	"context"
	"fmt"

	"github.com/dukannwalaa/customer-api/db"
	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"github.com/dukannwalaa/customer-api/utils"
)

func GetCouponByIDAndVendorID(couponID string, vendorID string) (models.Coupon, error) {
	pool := initializers.GetDB()
	if pool == nil {
		return models.Coupon{}, fmt.Errorf("database not initialized")
	}

	query := `SELECT ` + db.CouponColumns + ` FROM coupons WHERE id = $1 AND vendor_id = $2`
	coupon, err := db.ScanCoupon(pool.QueryRow(context.Background(), query, couponID, vendorID))
	if err != nil {
		logger.LogError("failed to find coupon", err)
		return models.Coupon{}, err
	}
	return coupon, nil
}

// AddCouponUsage logs a coupon usage for a given user
func AddCouponUsage(ctx context.Context, couponID, userID string) error {
	if couponID == "" || userID == "" {
		logger.LogError("couponID and userID cannot be empty", nil)
		return fmt.Errorf("couponID and userID cannot be empty")
	}

	pool := initializers.GetDB()
	if pool == nil {
		return fmt.Errorf("database not initialized")
	}

	id := initializers.NewID()
	usedAt := utils.GetCurrentTimestamp()
	_, err := pool.Exec(ctx,
		`INSERT INTO coupon_usages (id, coupon_id, user_id, used_at) VALUES ($1, $2, $3, $4)`,
		id, couponID, userID, usedAt,
	)
	logger.LogInfo("coupon usage logged", map[string]interface{}{"couponID": couponID})
	if err != nil {
		logger.LogError("failed to insert coupon usage", err)
		return fmt.Errorf("failed to log coupon usage: %v", err)
	}
	return nil
}
