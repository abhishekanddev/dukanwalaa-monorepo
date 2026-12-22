import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vendor/bindings/login.dart';
import 'package:vendor/routes/routes.dart';
import 'package:vendor/services/google_auth_service.dart';
import 'package:vendor/ui/login.dart';
import 'package:vendor/utils/alert_box.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/string_constant.dart';
import 'package:vendor/utils/strings.dart';

String getAssetFile({name, type = 'svg', subFolder}) {
  return subFolder != null
      ? 'assets/$type/$subFolder/$name.$type'
      : 'assets/$type/$name.$type';
}

void hideKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
}

deviceHeight() => Device.height;

deviceWidth() => Device.width;

kPrint(message) {
  if (kDebugMode) {
    print('${Get.currentRoute}==>Print=======>$message');
  }
}

logoutWithAlertBox() {
  alertBoxConfirmation(
      title: 'Logout',
      yes: () async {
        await logout();
      });
}

logout() async {

  CacheManager cacheManager = CacheManager();
  cacheManager.removeData(CacheManager.vendorId);
  cacheManager.removeData(CacheManager.authToken);
  cacheManager.removeData(CacheManager.categories);
  cacheManager.removeData(CacheManager.vendorMobile);
  cacheManager.removeData(CacheManager.vendorModel);
  cacheManager.removeData(CacheManager.lastCacheTimestamp);

  await GoogleAuthService.signOut();

  Get.offAllNamed(Routes.login);
}

bool isCustomerAccount() => CacheManager().hasData(CacheManager.vendorId);

String getOrderStatusName(String status) {
  switch (status) {
    case StringConstant.orderAwaitingConfirmation:
      return Strings.orderAwaitingConfirmation;
    case StringConstant.orderInProgress:
      return Strings.orderInProgress;
    case StringConstant.orderCompleted:
      return Strings.orderCompleted;
    case StringConstant.orderRejected:
      return Strings.orderReject;
    case StringConstant.orderPacked:
      return Strings.orderPacked;
    case StringConstant.orderDelayed:
      return Strings.orderDelayed;
    case StringConstant.orderOutForDelivery:
      return Strings.orderOutForDelivery;
    case StringConstant.orderPending:
      return Strings.orderPending;
    case StringConstant.orderActive:
      return Strings.orderActive;
    case StringConstant.orderCancelled:
      return Strings.orderCancelled;
    default:
      return '';
  }
}

Future<ShareResult> shareText(text) async {
  return await Share.share(text);
}
