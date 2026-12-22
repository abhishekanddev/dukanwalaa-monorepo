import 'package:google_maps_flutter/google_maps_flutter.dart';

class Vendor {
  String? id;
  String? mobile;
  String? email;
  String? name;
  String? businessLogo;
  String? businessName;
  String? businessMobile;
  String? businessAddress;
  int? businessPinCode;
  String? fssai;
  String? gstin;
  num? freeDeliveryOrderAmount;
  num? deliveryCharge;
  num? minOrderSizeAmount;
  int? platformFee;
  List<String>? paymentModes;
  LatLng? latLng;
  String? status;
  bool? isStoreOpen;
  String? reasonForClosure; // Optional reason for shop closure
  List<String>? closedDays; // e.g., ["Sunday"] for regular closures
  List<OrderAcceptanceTiming>? orderAcceptanceTimings;
  AdUnits? adUnits;

  Vendor({
    this.id,
    this.mobile,
    this.email,
    this.name,
    this.businessAddress,
    this.businessLogo,
    this.businessName,
    this.fssai,
    this.gstin,
    this.platformFee,
    this.businessPinCode,
    this.freeDeliveryOrderAmount,
    this.deliveryCharge,
    this.minOrderSizeAmount,
    this.latLng,
    this.status,
    this.isStoreOpen,
    this.reasonForClosure,
    this.closedDays,
    this.orderAcceptanceTimings,
    this.adUnits,
  });

  Vendor.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mobile = json['mobile'];
    email = json['email'];
    name = json['name'];
    businessAddress = json['businessAddress'];
    businessLogo = json['businessLogo'];
    businessName = json['businessName'];
    fssai = json['fssai'];
    gstin = json['gstin'];
    platformFee = json['platformFee'];
    businessPinCode = json['businessPinCode'];
    freeDeliveryOrderAmount = json['freeDeliveryOrderAmount'];
    deliveryCharge = json['deliveryCharge'];
    minOrderSizeAmount = json['minOrderSizeAmount'];
    paymentModes = (json['paymentModes'] as List<dynamic>?)?.cast<String>();
    businessMobile = json['businessMobile'];
    status = json['status'];
    isStoreOpen = json['isStoreOpen'];
    if (json['location'] != null) {
      latLng = LatLng(json['location']['coordinates'][1],
          json['location']['coordinates'][0]);
    } else if (json['latLng'] != null && json['latLng'] is LatLng) {
      latLng = json['latLng'] as LatLng;
    }
    orderAcceptanceTimings = (json['orderAcceptanceTimings'] as List<dynamic>?)
        ?.map((e) => OrderAcceptanceTiming.fromJson(e))
        .toList();
    reasonForClosure = json['reasonForClosure'];
    closedDays = (json['closedDays'] as List<dynamic>?)?.cast<String>();
    orderAcceptanceTimings = (json['orderAcceptanceTimings'] as List<dynamic>?)
        ?.map((e) => OrderAcceptanceTiming.fromJson(e))
        .toList();
    adUnits = json['adUnits'] != null ? AdUnits.fromJson(json['adUnits']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['mobile'] = mobile;
    data['email'] = email;
    data['name'] = name;
    data['businessAddress'] = businessAddress;
    data['businessName'] = businessName;
    data['businessLogo'] = businessLogo;
    data['fssai'] = fssai;
    data['gstin'] = gstin;
    data['platformFee'] = platformFee;
    data['businessPinCode'] = businessPinCode;
    data['freeDeliveryOrderAmount'] = freeDeliveryOrderAmount;
    data['deliveryCharge'] = deliveryCharge;
    data['minOrderSizeAmount'] = minOrderSizeAmount;
    data['businessMobile'] = businessMobile;
    data['paymentModes'] = paymentModes;
    data['latLng'] = latLng;
    data['status'] = status;
    data['isStoreOpen'] = isStoreOpen;
    data['reasonForClosure'] = reasonForClosure;
    data['closedDays'] = closedDays;

    data['orderAcceptanceTimings'] =
        orderAcceptanceTimings?.map((e) => e.toJson()).toList();
    return data;
  }
}

class OrderAcceptanceTiming {
  String day; // e.g., "Monday", "Tuesday", or "All" for all days
  String startTime; // e.g., "11:00 AM"
  String endTime; // e.g., "9:00 PM"

  OrderAcceptanceTiming({
    required this.day,
    required this.startTime,
    required this.endTime,
  });

  factory OrderAcceptanceTiming.fromJson(Map<String, dynamic> json) {
    return OrderAcceptanceTiming(
      day: json['day'] ?? '',
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day': day,
      'startTime': startTime,
      'endTime': endTime,
    };
  }
}

class AdUnits {
  String? banner;
  String? nativeAd;

  AdUnits({
    this.banner,
    this.nativeAd,
  });

  factory AdUnits.fromJson(Map<String, dynamic> json) {
    return AdUnits(
      banner: json['banner'],
      nativeAd: json['nativeAd'],
    );
  }
}
