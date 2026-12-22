package models

type Vendor struct {
	ID                      string  `bson:"_id,omitempty" json:"id,omitempty"`
	Name                    string  `bson:"name" json:"name"`
	Mobile                  string  `bson:"mobile" json:"mobile"`
	Email                   string  `bson:"email" json:"email"`
	BusinessName            string  `bson:"businessName" json:"businessName"`
	BusinessLogo            string  `bson:"businessLogo" json:"businessLogo"`
	BusinessMobile          string  `bson:"businessMobile" json:"businessMobile"`
	BusinessAddress         string  `bson:"businessAddress" json:"businessAddress"`
	BusinessPinCode         int     `bson:"businessPinCode" json:"businessPinCode"`
	Aadhaar                 string  `bson:"aadhaar" json:"aadhaar"`
	PAN                     string  `bson:"pan" json:"pan"`
	FSSAI                   string  `bson:"fssai" json:"fssai"`
	GSTIN                   string  `bson:"gstin" json:"gstin"`
	PlatformFee             float64 `bson:"platformFee" json:"platformFee"` // New field for platform fee
	DeliveryCharge          float64 `bson:"deliveryCharge" json:"deliveryCharge"`
	DeliveryRadius          float64 `bson:"delivery_radius" json:"deliveryRadius"`
	FreeDeliveryOrderAmount float64 `bson:"freeDeliveryOrderAmount" json:"freeDeliveryOrderAmount"`
	MinOrderSizeAmount      float64 `bson:"minOrderSizeAmount" json:"minOrderSizeAmount"`
	DeliveryTime            struct {
		MaxTime int `bson:"maxDeliveryTime" json:"maxDeliveryTime"`
		MinTime int `bson:"minDeliveryTime" json:"minDeliveryTime"`
	} `bson:"deliveryTime" json:"deliveryTime"`
	Location               GeoJSON                 `bson:"location" json:"location"`
	Reference              string                  `bson:"reference" json:"reference"`
	Status                 string                  `bson:"status" json:"status"`
	Role                   string                  `bson:"role" json:"role"` // Owner, Assistant, Delivery Person
	Permissions            VendorPermissions       `bson:"permissions" json:"permissions"`
	IsStoreOpen            bool                    `bson:"isStoreOpen" json:"isStoreOpen"`
	ReasonForClosure       string                  `bson:"reasonForClosure,omitempty" json:"reasonForClosure,omitempty"`
	ClosedDays             []string                `bson:"closedDays" json:"closedDays"`
	OrderAcceptanceTimings []OrderAcceptanceTiming `bson:"orderAcceptanceTimings" json:"orderAcceptanceTimings"`
	DeliveryChargeConfig   DeliveryChargeConfig    `bson:"deliveryChargeConfig" json:"deliveryChargeConfig"`
	FcmToken               string                  `bson:"fcmToken" json:"fcmToken"`
	PaymentModes           []string                `bson:"paymentModes" json:"paymentModes"`
	Subscription           string                  `bson:"subscription" json:"subscription"`
	BalanceAmount          float64                 `bson:"balanceAmount" json:"balanceAmount"`
	AdUnits                AdUnits                 `bson:"adUnits" json:"adUnits"`                  // AdMob ad units
	GoogleID               string                  `bson:"google_id" json:"googleId,omitempty"`     // Google user ID
	AuthMethod             string                  `bson:"auth_method" json:"authMethod,omitempty"` // "otp" or "google"
	UpdatedAt              int64                   `bson:"updatedAt" json:"updatedAt"`
	CreatedAt              int64                   `bson:"createdAt" json:"createdAt"`
}

type GeoJSON struct {
	Type        string    `bson:"type" json:"type"`
	Coordinates []float64 `bson:"coordinates" json:"coordinates"`
}

type VendorPermissions struct {
	CanAcceptOrder   bool `bson:"canAcceptOrder" json:"canAcceptOrder"`
	CanManageStock   bool `bson:"canManageStock" json:"canManageStock"`
	CanDeliverOrders bool `bson:"canDeliverOrders" json:"canDeliverOrders"`
}

type OrderAcceptanceTiming struct {
	Day       string `bson:"day" json:"day"`             // e.g., "Monday"
	StartTime string `bson:"startTime" json:"startTime"` // e.g., "09:00"
	EndTime   string `bson:"endTime" json:"endTime"`     // e.g., "18:00"
}

type DistanceCharge struct {
	MinDistance float64 `bson:"minDistance" json:"minDistance,omitempty"`           // Minimum distance in KM
	MaxDistance float64 `bson:"maxDistance,omitempty" json:"maxDistance,omitempty"` // Maximum distance (optional)
	OrderAbove  float64 `bson:"orderAbove,omitempty" json:"orderAbove,omitempty"`   // Apply if order is above this amount
	OrderBelow  float64 `bson:"orderBelow,omitempty" json:"orderBelow,omitempty"`   // Apply if order is below this amount
	Charge      float64 `bson:"charge,omitempty" json:"charge,omitempty"`           // Delivery charge
	Restricted  bool    `bson:"restricted,omitempty" json:"restricted,omitempty"`   // If true, restrict orders
}

type DeliveryChargeConfig struct {
	DistanceCharges []DistanceCharge `bson:"distanceCharge" json:"distanceCharge"` // List of distance-based rules
}

type AdUnits struct {
	Banner               string `bson:"banner" json:"banner"`                             // Ad unit for banner ads
	NativeAd             string `bson:"nativeAd" json:"nativeAd"`                         // Ad unit for native ads
	Interstitial         string `bson:"interstitial" json:"interstitial"`                 // Ad unit for Interstitial ads
	RewardedAd           string `bson:"rewardedAd" json:"rewardedAd"`                     // Ad unit for rewarded ads
	RewardedInterstitial string `bson:"rewardedInterstitial" json:"rewardedInterstitial"` // Ad unit for rewarded interstitial ads
	AppOpenAd            string `bson:"appOpenAd" json:"appOpenAd"`                       // Ad unit for app open ads
}
