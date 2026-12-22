import 'dart:convert';
import 'dart:io';

import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/provider/firestore_db.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:otpless_flutter_web/otpless_flutter_web.dart';

class LoginController extends GetxController {
  final TextEditingController mobileTextController = TextEditingController();
  final TextEditingController otpTextController = TextEditingController();
  late final Otpless otpLess;
  RxBool isOtpSent = false.obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    otpLess = Otpless();
    otpLess.headlessResponse(onHeadlessResult);
  }

  sendOtp() {
    if (mobileTextController.text.length == 10) {
      isOtpSent.value = true;
      isLoading.value = true;
      Map<String, dynamic> arg = {};
      arg["phone"] = mobileTextController.text;
      arg["countryCode"] = "91";
      try {
        otpLess.initiatePhoneAuth(onHeadlessResult, arg);
      } catch (e) {
        kPrint(e);
      }
    } else {
      showSnackBar('Please enter valid mobile number');
    }
  }

  resendSendOtp() {
    if (mobileTextController.text.length == 10) {
      otpTextController.clear();
      isOtpSent.value = true;
      isLoading.value = true;
      Map<String, dynamic> arg = {};
      arg["phone"] = mobileTextController.text;
      arg["countryCode"] = "91";
      otpLess.initiatePhoneAuth(onHeadlessResult, arg);
    } else {
      showSnackBar('Please enter valid mobile number');
    }
  }

  verifyOtp() {
    if (otpTextController.text.length == 4) {
      isLoading.value = true;
      Map<String, dynamic> arg = {};
      arg["phone"] = mobileTextController.text;
      arg["countryCode"] = '91';
      arg["otp"] = otpTextController.text;
      otpLess.verifyAuth(onHeadlessResult, arg);
    } else {
      showSnackBar('Please enter valid verification code');
    }
  }

  void onHeadlessResult(dynamic res) {
    var result = jsonDecode(res);
    if (result['statusCode'] == 200) {
      switch (result['responseType'] as String) {
        case StringConstant.initiate:
          {
            isOtpSent.value = true;
            isLoading.value = false;
          }
          break;
        case StringConstant.verify:
          {
            onLoginSuccess();
            isLoading.value = false;
          }
          break;
        case StringConstant.otpAutoRead:
          {
            if (Platform.isAndroid) {
              var otp = result['response']['otp'] as String;
              otpTextController.text = otp;
              isLoading.value = false;
              onLoginSuccess();
            }
          }
          break;
        case StringConstant.oneTap:
          {
            //TODO implement verify process from server side
            // final token = result["response"]["token"];
            onLoginSuccess();
          }
          break;
      }
    } else if (result['statusCode'] == 400) {
      switch (result['responseType'] as String) {
        case StringConstant.verify:
          {
            isLoading.value = false;
            showSnackBar('Invalid verification code');
          }
          break;
      }
    } else {
      isLoading.value = false;
      showSnackBar('Something went wrong');
    }
  }

  onLoginSuccess() async {
    Customer? existingUser =
        await FireStoreDB().getCustomerByMobile(mobileTextController.text);
    if (existingUser != null) {
      isLoading.value = false;
      if (existingUser.status == StringConstant.userActive) {
        Get.toNamed(Routes.deleteUserData,
            arguments: {'customer': existingUser, 'isAccountDeleted': false});
      } else if (existingUser.status == StringConstant.userDeactivate) {
        Get.toNamed(Routes.deleteUserData,
            arguments: {'customer': existingUser, 'isAccountDeleted': true});
      } else if (existingUser.status == StringConstant.userBlock) {
        showSnackBar('You are blocked. Contact to Shop');
      } else {
        showSnackBar(Strings().somethingWentWrongPlTryAgain);
      }
    }
  }
}
