class StringConstant {
  static const String cartUpdate = 'CART_UPDATE';
  static const String cartInsert = 'CART_INSERT';
  static const String cartDelete = 'CART_DELETE';

  static const String category = 'CATEGORY';
  static const String searchProduct = 'SEARCH_PRODUCT';

  //User Status
  static const String userActive = 'ACTIVE';
  static const String userDeactivate = 'DEACTIVATE';
  static const String userBlock = 'Block';

  //Order Status
  static const String orderActive = 'ACTIVE';
  static const String orderAwaitingConfirmation = 'AWAITING_CONFIRMATION';
  static const String orderPending = 'PENDING';
  static const String orderInProgress = 'IN_PROGRESS';
  static const String orderOutForDelivery = 'OUT_FOR_DELIVERY';
  static const String orderCompleted = 'COMPLETED';
  static const String orderAccept = 'ACCEPT';
  static const String orderReject = 'REJECTED';
  static const String orderCancelled = 'CANCELLED';
  static const String orderDelayed = 'DELAYED';
  static const String orderPacked = 'PACKED';
  static const String custom = 'Custom';

  //ROLL
  static const vendor = 'VENDOR';
  static const customer = 'CUSTOMER';

//
  static const onInternetConnection = 'NO_INTERNET_CONNECTION';

//OTP_LESS
  static const initiate = 'INITIATE';
  static const otpAutoRead = 'OTP_AUTO_READ';
  static const oneTap = 'ONETAP';
  static const verify = 'VERIFY';

  //PAYMENT
  static const cod = 'COD';
  static const online = 'ONLINE';
  static const paymentSuccess = 'SUCCESS';
  static const paymentFailed = 'FAILED';
}
