package utils

import (
	"context"
	"fmt"

	"github.com/dukannwalaa/customer-api/initializers"
	"github.com/dukannwalaa/customer-api/logger"
	"github.com/dukannwalaa/customer-api/models"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
)

func AddCommission(order models.Order, vendor models.Vendor) error {
	var commissionAmount = order.TotalAmount * getVendorCommissionPercentage(vendor)
	balanceAmount := vendor.BalanceAmount

	vendor.BalanceAmount = balanceAmount + commissionAmount + vendor.PlatformFee
	logger.LogInfo("Vendor balance updated", map[string]interface{}{"balanceAmount": vendor.BalanceAmount})
	ctx := context.Background()
	obj, _ := primitive.ObjectIDFromHex(vendor.ID)
	filter := bson.M{"_id": obj}
	update := bson.M{"$set": bson.M{"balanceAmount": vendor.BalanceAmount}}
	result, err := initializers.VendorCollection().UpdateOne(ctx, filter, update)
	if err != nil {
		logger.LogError("Failed to update vendor balance", err)
		return err
	}
	if result.MatchedCount == 0 {
		logger.LogError("No vendor found with the given ID", nil)
		return fmt.Errorf("no vendor found with the given ID")
	}

	return err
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
