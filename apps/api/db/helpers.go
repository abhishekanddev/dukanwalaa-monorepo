package db

import (
	"encoding/json"

	"github.com/dukannwalaa/customer-api/models"
	"github.com/jackc/pgx/v5"
)

// MarshalJSON marshals v into JSON bytes, falling back to fallback on error or nil.
func MarshalJSON(v any, fallback string) []byte {
	if v == nil {
		return []byte(fallback)
	}
	b, err := json.Marshal(v)
	if err != nil || string(b) == "null" {
		return []byte(fallback)
	}
	return b
}

func unmarshalJSON(data []byte, dst any) {
	if len(data) == 0 {
		return
	}
	_ = json.Unmarshal(data, dst)
}

const CustomerColumns = `id, first_name, last_name, display_name, mobile, email, reference, status, order_count,
	address_list, vendors, wish_list, fcm_token, auth_method, google_id, created_at, updated_at, deleted_at`

func ScanCustomer(row pgx.Row) (models.Customer, error) {
	var c models.Customer
	var addrJSON, vendorsJSON, wishJSON []byte
	err := row.Scan(
		&c.ID, &c.FirstName, &c.LastName, &c.DisplayName, &c.Mobile, &c.Email,
		&c.Reference, &c.Status, &c.OrderCount, &addrJSON, &vendorsJSON, &wishJSON,
		&c.FcmToken, &c.AuthMethod, &c.GoogleID, &c.CreatedAt, &c.UpdatedAt, &c.DeletedAt,
	)
	if err != nil {
		return c, err
	}
	unmarshalJSON(addrJSON, &c.AddressList)
	unmarshalJSON(vendorsJSON, &c.Vendors)
	unmarshalJSON(wishJSON, &c.WishList)
	return c, nil
}

const AddressColumns = `id, customer_id, line1, line2, city, state, country, postal_code, latitude, longitude, is_default, created_at, updated_at`

func ScanAddress(row pgx.Row) (models.Address, error) {
	var a models.Address
	err := row.Scan(
		&a.ID, &a.CustomerID, &a.Line1, &a.Line2, &a.City, &a.State, &a.Country,
		&a.PostalCode, &a.Latitude, &a.Longitude, &a.IsDefault, &a.CreatedAt, &a.UpdatedAt,
	)
	return a, err
}

const VendorColumns = `id, name, mobile, email, business_name, business_logo, business_mobile, business_address,
	business_pincode, aadhaar, pan, fssai, gstin, platform_fee, delivery_charge, delivery_radius,
	free_delivery_order_amount, min_order_size_amount, delivery_time, location, reference, status, role,
	permissions, is_store_open, reason_for_closure, closed_days, order_acceptance_timings, delivery_charge_config,
	fcm_token, payment_modes, subscription, balance_amount, ad_units, google_id, auth_method, updated_at, created_at`

func ScanVendor(row pgx.Row) (models.Vendor, error) {
	var v models.Vendor
	var deliveryTimeJSON, locationJSON, permsJSON, closedJSON, timingsJSON, chargeCfgJSON, payModesJSON, adUnitsJSON []byte
	err := row.Scan(
		&v.ID, &v.Name, &v.Mobile, &v.Email, &v.BusinessName, &v.BusinessLogo, &v.BusinessMobile, &v.BusinessAddress,
		&v.BusinessPinCode, &v.Aadhaar, &v.PAN, &v.FSSAI, &v.GSTIN, &v.PlatformFee, &v.DeliveryCharge, &v.DeliveryRadius,
		&v.FreeDeliveryOrderAmount, &v.MinOrderSizeAmount, &deliveryTimeJSON, &locationJSON, &v.Reference, &v.Status, &v.Role,
		&permsJSON, &v.IsStoreOpen, &v.ReasonForClosure, &closedJSON, &timingsJSON, &chargeCfgJSON,
		&v.FcmToken, &payModesJSON, &v.Subscription, &v.BalanceAmount, &adUnitsJSON, &v.GoogleID, &v.AuthMethod,
		&v.UpdatedAt, &v.CreatedAt,
	)
	if err != nil {
		return v, err
	}
	unmarshalJSON(deliveryTimeJSON, &v.DeliveryTime)
	unmarshalJSON(locationJSON, &v.Location)
	unmarshalJSON(permsJSON, &v.Permissions)
	unmarshalJSON(closedJSON, &v.ClosedDays)
	unmarshalJSON(timingsJSON, &v.OrderAcceptanceTimings)
	unmarshalJSON(chargeCfgJSON, &v.DeliveryChargeConfig)
	unmarshalJSON(payModesJSON, &v.PaymentModes)
	unmarshalJSON(adUnitsJSON, &v.AdUnits)
	return v, nil
}

const ProductColumns = `id, vendor_id, sku, name, description, category_ids, price, discount_price, stock,
	images, main_image_url, is_active, tax_rate, unit, product_type, attributes, created_at, updated_at`

func ScanProduct(row pgx.Row) (models.Product, error) {
	var p models.Product
	var catJSON, imgJSON, attrJSON []byte
	err := row.Scan(
		&p.ID, &p.VendorId, &p.SKU, &p.Name, &p.Description, &catJSON, &p.Price, &p.DiscountPrice, &p.Stock,
		&imgJSON, &p.MainImageURL, &p.IsActive, &p.TaxRate, &p.Unit, &p.ProductType, &attrJSON, &p.CreatedAt, &p.UpdatedAt,
	)
	if err != nil {
		return p, err
	}
	unmarshalJSON(catJSON, &p.CategoryIDs)
	unmarshalJSON(imgJSON, &p.Images)
	unmarshalJSON(attrJSON, &p.Attributes)
	return p, nil
}

const OrderColumns = `id, customer_id, vendor_id, coupon, products, sub_total, delivery_charge, discount, total_amount,
	payment_mode, razorpay_order_id, created_at, order_status, address, name, mobile, expected_delivery_date,
	delivery_date, notes, updated_at, platform_fee, reason, latitude, longitude, order_history,
	payment_status, payment_id, payment_status_message`

func ScanOrder(row pgx.Row) (models.Order, error) {
	var o models.Order
	var couponJSON, productsJSON, historyJSON []byte
	err := row.Scan(
		&o.ID, &o.CustomerID, &o.VendorID, &couponJSON, &productsJSON, &o.SubTotal, &o.DeliveryCharge, &o.Discount, &o.TotalAmount,
		&o.PaymentMode, &o.RazorpayOrderID, &o.CreatedAt, &o.OrderStatus, &o.Address, &o.Name, &o.Mobile, &o.ExpectedDeliveryDate,
		&o.DeliveryDate, &o.Notes, &o.UpdatedAt, &o.PlatformFee, &o.Reason, &o.Latitude, &o.Longitude, &historyJSON,
		&o.PaymentStatus, &o.PaymentID, &o.PaymentStatusMessage,
	)
	if err != nil {
		return o, err
	}
	unmarshalJSON(couponJSON, &o.Coupon)
	unmarshalJSON(productsJSON, &o.Products)
	unmarshalJSON(historyJSON, &o.OrderHistory)
	return o, nil
}

const CouponColumns = `id, vendor_id, code, description, discount_type, discount_value, max_discount, min_cart_value,
	user_eligibility, eligible_users, valid_from, valid_till, usage_limit, user_usage_limit,
	reward_product_id, reward_product_name, reward_product_image, reward_trigger_value, is_active, created_at, updated_at`

func ScanCoupon(row pgx.Row) (models.Coupon, error) {
	var c models.Coupon
	var eligibleJSON []byte
	err := row.Scan(
		&c.ID, &c.VendorID, &c.Code, &c.Description, &c.DiscountType, &c.DiscountValue, &c.MaxDiscount, &c.MinCartValue,
		&c.UserEligibility, &eligibleJSON, &c.ValidFrom, &c.ValidTill, &c.UsageLimit, &c.UserUsageLimit,
		&c.RewardProductID, &c.RewardProductName, &c.RewardProductImage, &c.RewardTriggerValue, &c.IsActive, &c.CreatedAt, &c.UpdatedAt,
	)
	if err != nil {
		return c, err
	}
	unmarshalJSON(eligibleJSON, &c.EligibleUsers)
	return c, nil
}

const PaymentColumns = `id, order_id, customer_id, vendor_id, payment_status, payment_method, razorpay_payment_id,
	razorpay_order_id, amount, currency, receipt, payment_capture_status, created_at, updated_at`

func ScanPayment(row pgx.Row) (models.Payment, error) {
	var p models.Payment
	err := row.Scan(
		&p.ID, &p.OrderID, &p.CustomerID, &p.VendorID, &p.PaymentStatus, &p.PaymentMethod, &p.RazorpayPaymentID,
		&p.RazorpayOrderID, &p.Amount, &p.Currency, &p.Receipt, &p.PaymentCaptureStatus, &p.CreatedAt, &p.UpdatedAt,
	)
	return p, err
}
