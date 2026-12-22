package utils

import (
	"context"
	"fmt"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
)

func AddCommission(order models.Order, vendor models.Vendor) error {
	pool := initializers.GetDB()
	if pool == nil {
		return fmt.Errorf("database not initialized")
	}
	commissionAmount := order.TotalAmount * getVendorCommissionPercentage(vendor)
	vendor.BalanceAmount = vendor.BalanceAmount + commissionAmount + vendor.PlatformFee
	logger.LogInfo("Vendor balance updated", map[string]interface{}{"balanceAmount": vendor.BalanceAmount})

	tag, err := pool.Exec(context.Background(), `UPDATE vendors SET balance_amount = $1 WHERE id = $2`, vendor.BalanceAmount, vendor.ID)
	if err != nil {
		logger.LogError("Failed to update vendor balance", err)
		return err
	}
	if tag.RowsAffected() == 0 {
		logger.LogError("No vendor found with the given ID", nil)
		return fmt.Errorf("no vendor found with the given ID")
	}
	return nil
}

func getVendorCommissionPercentage(vendor models.Vendor) float64 {
	switch vendor.Subscription {
	case "BASIC":
		return 0.02
	case "PRO":
		return 0.01
	default:
		return 0.02
	}
}
