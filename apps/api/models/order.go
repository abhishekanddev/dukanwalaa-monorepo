package models

type Order struct {
	ID         string `bson:"_id,omitempty" json:"id,omitempty"`
	CustomerID string `bson:"customerId,omitempty" json:"customerId,omitempty"`
	VendorID   string `bson:"vendorId,omitempty" json:"vendorId,omitempty"`
	Coupon     Coupon `bson:"coupon,omitempty" json:"coupon,omitempty"`
	Products   []struct {
		ID            string  `bson:"id,omitempty" json:"id,omitempty"`
		Name          string  `bson:"name,omitempty" json:"name,omitempty"`
		Image         string  `bson:"image,omitempty" json:"image,omitempty"`
		DiscountPrice float64 `bson:"discountPrice,omitempty" json:"discountPrice,omitempty"`
		Price         float64 `bson:"price,omitempty" json:"price,omitempty"`
		Quantity      int     `bson:"quantity,omitempty" json:"quantity,omitempty"`
		TaxRate       int     `bson:"taxRate,omitempty" json:"taxRate,omitempty"`
		Unit          string  `bson:"unit,omitempty" json:"unit,omitempty"`
	} `bson:"products,omitempty" json:"products,omitempty"`
	SubTotal             float64        `bson:"subTotal,omitempty" json:"subTotal,omitempty"`
	DeliveryCharge       float64        `bson:"deliveryCharge,omitempty" json:"deliveryCharge,omitempty"`
	Discount             float64        `bson:"discount,omitempty" json:"discount,omitempty"`
	TotalAmount          float64        `bson:"totalAmount,omitempty" json:"totalAmount,omitempty"`
	PaymentMode          string         `bson:"paymentMode,omitempty" json:"paymentMode,omitempty"`
	RazorpayOrderID      string         `bson:"razorpayOrderId,omitempty" json:"razorpayOrderId,omitempty"`
	CreatedAt            int64          `bson:"createdAt,omitempty" json:"createdAt,omitempty"`
	OrderStatus          string         `bson:"orderStatus,omitempty" json:"orderStatus,omitempty"`
	Address              string         `bson:"address,omitempty" json:"address,omitempty"`
	Name                 string         `bson:"name,omitempty" json:"name,omitempty"`
	Mobile               string         `bson:"mobile,omitempty" json:"mobile,omitempty"`
	ExpectedDeliveryDate int64          `bson:"expectedDeliveryDate,omitempty" json:"expectedDeliveryDate,omitempty"`
	DeliveryDate         int            `bson:"deliveryDate,omitempty" json:"deliveryDate,omitempty"`
	Notes                string         `bson:"notes,omitempty" json:"notes,omitempty"`
	UpdatedAt            int64          `bson:"updatedAt,omitempty" json:"updatedAt,omitempty"`
	PlatformFee          int            `bson:"platformFee,omitempty" json:"platformFee,omitempty"`
	Reason               string         `bson:"reason,omitempty" json:"reason,omitempty"`
	Latitude             float64        `bson:"latitude,omitempty" json:"latitude,omitempty"`
	Longitude            float64        `bson:"longitude,omitempty" json:"longitude,omitempty"`
	OrderHistory         []OrderHistory `bson:"orderHistory,omitempty" json:"orderHistory,omitempty"`
	PaymentStatus        string         `bson:"paymentStatus,omitempty" json:"paymentStatus,omitempty"`
	PaymentID            string         `bson:"paymentId,omitempty" json:"paymentId,omitempty"`
	PaymentStatusMessage string         `bson:"paymentStatusMessage,omitempty" json:"paymentStatusMessage,omitempty"`
}

type OrderHistory struct {
	Status    string `bson:"status,omitempty" json:"status,omitempty"`
	UpdateBy  string `bson:"updateBy,omitempty" json:"updateBy,omitempty"`
	CreatedAt int64  `bson:"createdAt,omitempty" json:"createdAt,omitempty"`
	
}
