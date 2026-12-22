package models

import "go.mongodb.org/mongo-driver/bson/primitive"

const (
	DiscountTypePercentage  = "percentage"
	DiscountTypeFixed       = "fixed"
	DiscountTypeFreeProduct = "free_product"
)

type Coupon struct {
	ID                 string   `bson:"_id,omitempty" json:"id"`
	VendorID           string   `bson:"vendor_id" json:"vendorId,omitempty"`
	Code               string   `bson:"code" validate:"required" json:"code,omitempty"`
	Description        string   `bson:"description" json:"description,omitempty"`
	DiscountType       string   `bson:"discount_type" validate:"required,oneof=percentage fixed free_product" json:"discountType,omitempty"`
	DiscountValue      float64  `bson:"discount_value" validate:"required" json:"discountValue,omitempty"`
	MaxDiscount        float64  `bson:"max_discount" validate:"required" json:"maxDiscount,omitempty"`
	MinCartValue       float64  `bson:"min_cart_value" validate:"required" json:"minCartValue,omitempty"`
	UserEligibility    string   `bson:"user_eligibility" validate:"oneof=all new specific" json:"userEligibility,omitempty"`
	EligibleUsers      []string `bson:"eligible_users" validate:"required_if=UserEligibility specific" json:"eligibleUsers,omitempty"`
	ValidFrom          float64  `bson:"valid_from" validate:"required" json:"validFrom,omitempty"`
	ValidTill          float64  `bson:"valid_till" validate:"required" json:"validTill,omitempty"`
	UsageLimit         int      `bson:"usage_limit" validate:"required" json:"usageLimit,omitempty"`
	UserUsageLimit     int      `bson:"user_usage_limit" validate:"required" json:"userUsageLimit,omitempty"`
	RewardProductID    string   `bson:"reward_product_id" validate:"required_if=DiscountType free_product" json:"rewardProductId,omitempty"`
	RewardProductName  string   `bson:"reward_product_name,omitempty" json:"rewardProductName,omitempty"`
	RewardProductImage string   `bson:"reward_product_image,omitempty" json:"rewardProductImage,omitempty"`
	RewardTriggerValue float64  `bson:"reward_trigger_value" validate:"required_if=DiscountType free_product" json:"rewardTriggerValue,omitempty"`
	IsActive           bool     `bson:"is_active" json:"isActive"`
	DiscountAmount     float64  `json:"discountAmount,omitempty"` // Actual amount to deduct
	CreatedAt          int64    `bson:"created_at" json:"createdAt"`
	UpdatedAt          int64    `bson:"updated_at" json:"updatedAt"`
}


type CouponUsage struct {
	ID       primitive.ObjectID `bson:"_id,omitempty"`
	CouponID string             `bson:"coupon_id" json:"couponId"`
	UserID   string             `bson:"user_id" json:"userId"`
	UsedAt   int64              `bson:"used_at" json:"usedAt"`
}
