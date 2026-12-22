import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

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
