import 'dart:convert';

import 'package:dukannwalaa/bindings/login.dart';
import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/env/env.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/repository/cart_repository.dart';
import 'package:dukannwalaa/services/unified_session_service.dart';
import 'package:dukannwalaa/ui/login.dart';
import 'package:dukannwalaa/utility/alert_box.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:share_plus/share_plus.dart';

import 'google_sign_in_util.dart';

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
      yes: () {
        logout();
      });
}

logout() async {
  CacheManager().writeString(key: CacheManager.customerModel, value: null);
  CacheManager().writeString(key: CacheManager.vendorModel, value: null);
  CacheManager().writeString(key: CacheManager.authToken, value: null);
  UserConstant.customer = Customer();
  UserConstant.currentVendor = Vendor();
  await UnifiedSessionService.to.clearSellerSession();

  await CartRepository().deleteAllCartEntries();
  Future.delayed(const Duration(milliseconds: 300), () {
    Get.offAll(const Login(), binding: LoginBinding());
  });

  await GoogleSignInUtil.signOut();
}

String getOrderStatusName(String status) {
  switch (status) {
    case StringConstant.orderAwaitingConfirmation:
      return Strings.orderAwaitingConfirmation;
    case StringConstant.orderInProgress:
      return Strings.orderInProgress;
    case StringConstant.orderCompleted:
      return Strings.orderCompleted;
    case StringConstant.orderReject:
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

Future<String> getAddressFromLatLng(LatLng latLng) async {
  final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/geocode/json?latlng=${latLng.latitude},${latLng.longitude}&key=AIzaSyCDnDYS6J--221GyCbj_wNqPLNsgTHzH8k'); // Replace YOUR_GOOGLE_API_KEY
  try {
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'OK' && data['results'].isNotEmpty) {
        return data['results'][0]['formatted_address'];
      } else {
        return "No address found";
      }
    } else {
      return "Error fetching address";
    }
  } catch (e) {
    return "Error fetching address";
  }
}

Future<dynamic> getAddressModelFromLatLng(LatLng latLng) async {
  final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/geocode/json?latlng=${latLng.latitude},${latLng.longitude}&key=${Env.mapKey}'); // Replace YOUR_GOOGLE_API_KEY
  try {
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'OK' && data['results'].isNotEmpty) {
        return data['results'][0];
      } else {
        throw Exception("No address found");
      }
    } else {
      throw Exception("Error fetching address");
    }
  } catch (e) {
    throw Exception("Error fetching address");
  }
}
