package models

const (
	DiscountTypePercentage  = "percentage"
	DiscountTypeFixed       = "fixed"
	DiscountTypeFreeProduct = "free_product"
)

type Coupon struct {
	ID                 string   `json:"id"`
	VendorID           string   `json:"vendorId,omitempty"`
	Code               string   `validate:"required" json:"code,omitempty"`
	Description        string   `json:"description,omitempty"`
	DiscountType       string   `validate:"required,oneof=percentage fixed free_product" json:"discountType,omitempty"`
	DiscountValue      float64  `validate:"required" json:"discountValue,omitempty"`
	MaxDiscount        float64  `validate:"required" json:"maxDiscount,omitempty"`
	MinCartValue       float64  `validate:"required" json:"minCartValue,omitempty"`
	UserEligibility    string   `validate:"oneof=all new specific" json:"userEligibility,omitempty"`
	EligibleUsers      []string `validate:"required_if=UserEligibility specific" json:"eligibleUsers,omitempty"`
	ValidFrom          float64  `validate:"required" json:"validFrom,omitempty"`
	ValidTill          float64  `validate:"required" json:"validTill,omitempty"`
	UsageLimit         int      `validate:"required" json:"usageLimit,omitempty"`
	UserUsageLimit     int      `validate:"required" json:"userUsageLimit,omitempty"`
	RewardProductID    string   `validate:"required_if=DiscountType free_product" json:"rewardProductId,omitempty"`
	RewardProductName  string   `json:"rewardProductName,omitempty"`
	RewardProductImage string   `json:"rewardProductImage,omitempty"`
	RewardTriggerValue float64  `validate:"required_if=DiscountType free_product" json:"rewardTriggerValue,omitempty"`
	IsActive           bool     `json:"isActive"`
	DiscountAmount     float64  `json:"discountAmount,omitempty"`
	CreatedAt          int64    `json:"createdAt"`
	UpdatedAt          int64    `json:"updatedAt"`
}

type CouponUsage struct {
	ID       string `json:"id,omitempty"`
	CouponID string `json:"couponId"`
	UserID   string `json:"userId"`
	UsedAt   int64  `json:"usedAt"`
}
