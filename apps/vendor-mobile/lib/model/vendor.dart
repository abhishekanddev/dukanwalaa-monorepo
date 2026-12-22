import 'package:google_maps_flutter/google_maps_flutter.dart';

class Vendor {
  String? id;
  String? name;
  String? mobile;
  String? email;
  String? businessName;
  String? businessLogo;
  String? businessMobile;
  String? businessAddress;
  int? businessPinCode;
  String? aadhaar;
  String? pan;
  String? fssai;
  String? gstin;
  double? platformFee;
  double? deliveryCharge;
  int? deliveryRadius;
  double? freeDeliveryOrderAmount;
  double? minOrderSizeAmount;
  DeliveryTime? deliveryTime;
  LatLng? location;
  String? reference;
  String? status;
  String? role;
  Permissions? permissions;
  bool? isStoreOpen;
  List<String>? closedDays;
  List<OrderAcceptanceTimings>? orderAcceptanceTimings;
  String? fcmToken;
  List<String>? paymentModes;
  String? subscription;
  double? balanceAmount;
  int? updatedAt;
  int? createdAt;

  Vendor({
    this.id,
    this.name,
    this.mobile,
    this.email,
    this.businessName,
    this.businessLogo,
    this.businessMobile,
    this.businessAddress,
    this.businessPinCode,
    this.aadhaar,
    this.pan,
    this.fssai,
    this.gstin,
    this.platformFee,
    this.deliveryCharge,
    this.deliveryRadius,
    this.freeDeliveryOrderAmount,
    this.minOrderSizeAmount,
    this.deliveryTime,
    this.location,
    this.reference,
    this.status,
    this.role,
    this.permissions,
    this.isStoreOpen,
    this.closedDays,
    this.orderAcceptanceTimings,
    this.fcmToken,
    this.paymentModes,
    this.subscription,
    this.balanceAmount,
    this.updatedAt,
    this.createdAt,
  });

  factory Vendor.fromJson(Map<String, dynamic> map) {
    return Vendor(
      id: map['id'],
      name: map['name'],
      mobile: map['mobile'],
      email: map['email'],
      businessName: map['businessName'],
      businessLogo: map['businessLogo'],
      businessMobile: map['businessMobile'],
      businessAddress: map['businessAddress'],
      businessPinCode: map['businessPinCode'],
      aadhaar: map['aadhaar'],
      pan: map['pan'],
      fssai: map['fssai'],
      gstin: map['gstin'],
      platformFee: (map['platformFee'] ?? 0).toDouble(),
      deliveryCharge: (map['deliveryCharge'] ?? 0).toDouble(),
      deliveryRadius: map['deliveryRadius'],
      freeDeliveryOrderAmount: (map['freeDeliveryOrderAmount'] ?? 0).toDouble(),
      minOrderSizeAmount: (map['minOrderSizeAmount'] ?? 0).toDouble(),
      deliveryTime: map['deliveryTime'] != null
          ? DeliveryTime.fromMap(map['deliveryTime'])
          : null,
      location: LatLng(
        (map['location']?['coordinates']?[1] ?? 0.0).toDouble(),
        (map['location']?['coordinates']?[0] ?? 0.0).toDouble(),
      ),
      reference: map['reference'],
      status: map['status'],
      role: map['role'],
      permissions: map['permissions'] != null
          ? Permissions.fromMap(map['permissions'])
          : null,
      isStoreOpen: map['isStoreOpen'],
      closedDays: List<String>.from(map['closedDays'] ?? []),
      orderAcceptanceTimings: (map['orderAcceptanceTimings'] as List<dynamic>?)
          ?.map((e) => OrderAcceptanceTimings.fromMap(e))
          .toList(),
      fcmToken: map['fcmToken'],
      paymentModes: List<String>.from(map['paymentModes'] ?? []),
      subscription: map['subscription'],
      balanceAmount: (map['balanceAmount'] ?? 0).toDouble(),
      updatedAt: map['updatedAt'],
      createdAt: map['createdAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mobile': mobile,
      'email': email,
      'businessName': businessName,
      'businessLogo': businessLogo,
      'businessMobile': businessMobile,
      'businessAddress': businessAddress,
      'businessPinCode': businessPinCode,
      'aadhaar': aadhaar,
      'pan': pan,
      'fssai': fssai,
      'gstin': gstin,
      'platformFee': platformFee,
      'deliveryCharge': deliveryCharge,
      'deliveryRadius': deliveryRadius,
      'freeDeliveryOrderAmount': freeDeliveryOrderAmount,
      'minOrderSizeAmount': minOrderSizeAmount,
      'deliveryTime': deliveryTime?.toMap(),
      'location': {
        'type': 'Point',
        'coordinates': [location?.longitude, location?.latitude],
      },
      'reference': reference,
      'status': status,
      'role': role,
      'permissions': permissions?.toMap(),
      'isStoreOpen': isStoreOpen,
      'closedDays': closedDays,
      'orderAcceptanceTimings':
          orderAcceptanceTimings?.map((e) => e.toMap()).toList(),
      'fcmToken': fcmToken,
      'paymentModes': paymentModes,
      'subscription': subscription,
      'balanceAmount': balanceAmount,
      'updatedAt': updatedAt,
      'createdAt': createdAt,
    };
  }
}

// Supporting Classes
class DeliveryTime {
  int? maxDeliveryTime;
  int? minDeliveryTime;

  DeliveryTime({this.maxDeliveryTime, this.minDeliveryTime});

  factory DeliveryTime.fromMap(Map<String, dynamic> map) {
    return DeliveryTime(
      maxDeliveryTime: map['maxDeliveryTime'],
      minDeliveryTime: map['minDeliveryTime'],
    );
  }

  Map<String, dynamic> toMap() => {
        'maxDeliveryTime': maxDeliveryTime,
        'minDeliveryTime': minDeliveryTime,
      };
}

class Location {
  String? type;
  List<double>? coordinates;

  Location({this.type, this.coordinates});

  factory Location.fromMap(Map<String, dynamic> map) {
    return Location(
      type: map['type'],
      coordinates: List<double>.from(map['coordinates'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
        'type': type,
        'coordinates': coordinates,
      };
}

class Permissions {
  bool? canAcceptOrder;
  bool? canManageStock;
  bool? canDeliverOrders;

  Permissions(
      {this.canAcceptOrder, this.canManageStock, this.canDeliverOrders});

  factory Permissions.fromMap(Map<String, dynamic> map) {
    return Permissions(
      canAcceptOrder: map['canAcceptOrder'],
      canManageStock: map['canManageStock'],
      canDeliverOrders: map['canDeliverOrders'],
    );
  }

  Map<String, dynamic> toMap() => {
        'canAcceptOrder': canAcceptOrder,
        'canManageStock': canManageStock,
        'canDeliverOrders': canDeliverOrders,
      };
}

class OrderAcceptanceTimings {
  String? day;
  String? startTime;
  String? endTime;

  OrderAcceptanceTimings({this.day, this.startTime, this.endTime});

  factory OrderAcceptanceTimings.fromMap(Map<String, dynamic> map) {
    return OrderAcceptanceTimings(
      day: map['day'],
      startTime: map['startTime'],
      endTime: map['endTime'],
    );
  }

  Map<String, dynamic> toMap() => {
        'day': day,
        'startTime': startTime,
        'endTime': endTime,
      };
}
