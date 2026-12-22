class Strings {
  static const String orderPlacedTitle = 'Your Order has been Placed';
  static const String trackOrderButton = 'Track Order';
  static const String backToHome = 'Back to home';
  static const String addressRequired = 'Please add address first';
  static const String emptyCartMessage = 'No product found in cart,';
  static const String orderConfirmationTitle = 'Order Confirmation';
  static const String productErrorMessage =
      'Something went please try again later';

  // Additional strings from other files
  static const String welcome = 'Welcome';
  static const String loginOrSignup = 'Login or Signup';
  static const String continue1 = 'Continue';
  static const String noInternetConnection = 'No Internet Connection';
  static const String mobile = 'Mobile';
  static const String searchHint = 'Search...';
  static const String somethingWentWrongPlTryAgain =
      'Something went wrong, please try again';
  static const String deleteAccount = 'Delete Account';
  static const String ok = 'OK';
  static const String cancel = 'Cancel';
  static const String submit = 'Submit';
  static const String enterOtp = 'Enter OTP';
  static const String orderAwaitingConfirmation = 'Awaiting Confirmation';
  static const String orderInProgress = 'In Process';
  static const String orderCompleted = 'Order Completed';
  static const String orderReject = 'Rejected';
  static const String orderPacked = 'Packed';
  static const String orderDelayed = 'Delayed';
  static const String orderOutForDelivery = 'Out for Delivery';
  static const String orderPending = 'Pending';
  static const String orderActive = 'Active';
  static const String orderCancelled = 'Cancelled';

  // New strings for location
  static const String chooseLocationTitle = 'Choose Location';
  static const String selectVendor = 'Select Shop';
  static const String pleaseWait = 'Please wait...';
  static const String locationDenied = 'Location Denied';
  static const String enableLocationPermission =
      'Please enable location permission';
  static const String enableLocation = 'Enable Location';
  static const String notAvailable = 'Not Available';
  static const String sorryDukanwalaaNotAvailable =
      'Dukanwalaa is not available at your current location yet.';
  static const String weWillBeThereSoon =
      'We will be there soon - hang on tight!';
  static const String selectManualLocation = 'Select location manually';
  static const String homeDeliveryServiceDependsOnShop =
      'Home Delivery service is totally depend on shop\'s service area.';
  static const String manualLocationMayNotBeAvailable =
      'While selecting manual location, Home delivery service may or may not available for you.';
  static const String search = 'Search';

  // Method to format order placed description
  static String orderPlacedDescription(String orderName, String orderId) {
    return 'Order ID: $orderId for $orderName has been successfully placed.';
  }

  static String addProduct = '+ Add\nProduct';
  static String addCategory = '+ Add\nCategory';
  static String addDashboard = '+ Add\nDashboard';
}
