package utils

import "fmt"

var OrderCreatedBody = func(customerName, orderValue string) string {
	return fmt.Sprintf("%s placed an order worth ₹%s. Check the details and start preparing!", customerName, orderValue)
}
var OrderCancelledByCustomerBody = func(customerName, orderValue string) string {
	return fmt.Sprintf("%s has canceled their order worth ₹%s. Let’s aim to win them back next time!", customerName, orderValue)
}
var OrderCancelledByVendorBody = func(customerName, orderId, orderValue, vendorName string) string {
	return fmt.Sprintf("%s, your order (#%s) worth ₹%s was canceled by %s. Let us help you find alternatives!", customerName, orderId, orderValue, vendorName)
}
var OrderAcceptedBody = func(customerName, orderId, orderValue, vendorName string) string {
	return fmt.Sprintf("Hi %s, your order (#%s) for ₹%s has been accepted by %s. We’re on it!", customerName, orderId, orderValue, vendorName)
}
var OrderRejectedBody = func(customerName, orderId, orderValue, vendorName string) string {
	return fmt.Sprintf("Sorry %s, %s couldn’t process your order (#%s) for ₹%s. Let’s try again soon!", customerName, vendorName, orderId, orderValue)
}
var OrderOutForDeliveryBody = func(customerName, orderId, orderValue, vendorName string) string {
	return fmt.Sprintf("Hi %s, your order (#%s) from %s is out for delivery. Total: ₹%s. Get ready to receive it soon!", customerName, orderId, vendorName, orderValue)
}
var OrderCompletedBody = func(customerName, orderId, orderValue, vendorName string) string {
	return fmt.Sprintf("Hi %s, your order (#%s)  worth ₹%s has been delivered by %s. We hope you love it!", customerName, orderId, orderValue, vendorName)
}

const (
	// Dashboard Messages
	DashboardCreatedSuccess = "🎉 Dashboard created successfully! Your dashboard is now ready to use."
	DashboardUpdatedSuccess = "✅ Dashboard updated successfully! Your changes have been saved."
	DashboardDeletedSuccess = "🗑️ Dashboard deleted successfully! It has been removed from your account."
	DashboardFetchSuccess   = "📊 Dashboards fetched successfully! Here are your dashboards."
	DashboardNotFound       = "🔍 No dashboards found. Please create one to get started!"
	DashboardError          = "🚨 An error occurred while processing your dashboard request. Please try again."

	// Category Messages
	CategoryCreatedSuccess = "🎉 Category created successfully! Your category is now available."
	CategoryUpdatedSuccess = "✅ Category updated successfully! Your changes have been saved."
	CategoryDeletedSuccess = "🗑️ Category deleted successfully! It has been removed from your account."
	CategoryFetchSuccess   = "📂 Categories fetched successfully! Here are your categories."
	CategoryNotFound       = "🔍 No categories found. Please create one to get started!"
	CategoryError          = "🚨 An error occurred while processing your category request. Please try again."

	// Order Messages
	OrderCreatedTitle        = "🎉 New Order Alert!"
	OrderCancelledTitle      = "⚠️ Order Canceled"
	OrderAcceptedTitle       = "🎉 Order Accepted!"
	OrderRejectedTitle       = "🚫 Order Rejected"
	OrderOutForDeliveryTitle = "🚚 On the Way!"
	OrderCompletedTitle      = "✅ Order Delivered!"

	// Product Messages
	ProductCreatedSuccess    = "🎉 Product created successfully! Your product is now available."
	ProductUpdatedSuccess    = "✅ Product updated successfully! Your changes have been saved."
	ProductDeletedSuccess    = "🗑️ Product deleted successfully! It has been removed from your account."
	ProductFetchSuccess      = "📦 Products fetched successfully! Here are your products."
	ProductNotFound          = "🔍 No products found. Please create one to get started!"
	ProductError             = "🚨 An error occurred while processing your product request. Please try again."
	ProductBulkCreateSuccess = "🎉 %d products created successfully!"
	ProductBulkDeleteSuccess = "🗑️ %d products deleted successfully!"
	ProductInvalidID         = "❌ Invalid product ID format. Please check and try again."
	ProductUnauthorized      = "🔒 Product not found or you don't have permission to update it."
	ProductInvalidPagination = "❌ Invalid pagination parameters. Page must be > 0 and limit between 1-100."

	// Vendor Messages
	VendorCreatedSuccess = "🎉 Vendor account created successfully! Welcome aboard."
	VendorUpdatedSuccess = "✅ Vendor profile updated successfully! Your changes have been saved."
	VendorDeletedSuccess = "🗑️ Vendor account deleted successfully."
	VendorFetchSuccess   = "📊 Vendor details fetched successfully."
	VendorNotFound       = "🔍 Vendor not found."
	VendorError          = "🚨 An error occurred while processing your vendor request. Please try again."
	VendorLoginSuccess   = "🔑 Login successful! Welcome back."
	VendorLoginError     = "❌ Login failed. Please check your credentials."
	VendorOTPSent        = "📱 OTP sent successfully to your mobile number."
	VendorOTPVerified    = "✅ OTP verified successfully!"
	VendorOTPError       = "❌ Invalid OTP. Please try again."
	VendorOTPExpired     = "⌛ OTP has expired. Please request a new one."

	// General Messages
	InvalidInputFormat = "🚫 Invalid input format. Please check your data and try again."
	UnauthorizedAccess = "🔒 Unauthorized access. Please log in to continue."
)
