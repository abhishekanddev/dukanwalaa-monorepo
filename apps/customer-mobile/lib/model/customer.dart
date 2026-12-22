class Customer {
  String? id;
  String? firstName;
  String? lastName;
  String? displayName;
  String? mobile;
  String? email;
  String? reference;
  String? status;
  int? orderCount;
  List<Address>? addressList;
  List<String>? vendors;
  List<String>? wishList;
  String? fcmToken;

  Customer(
      {this.id,
        this.firstName,
        this.lastName,
        this.displayName,
        this.mobile,
        this.email,
        this.reference,
        this.status,
        this.orderCount,
        this.addressList,
        this.vendors,
        this.wishList,
        this.fcmToken});

  Customer.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    displayName = json['displayName'];
    mobile = json['mobile'];
    email = json['email'];
    reference = json['reference'];
    status = json['status'];
    orderCount = json['orderCount'];
    if (json['addressList'] != null) {
      addressList = <Address>[];
      json['addressList'].forEach((v) {
        addressList!.add(Address.fromJson(v));
      });
    }
    vendors = json['vendors'];
    wishList = json['wishList'];
    fcmToken = json['fcmToken'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['displayName'] = displayName;
    data['mobile'] = mobile;
    data['email'] = email;
    data['reference'] = reference;
    data['status'] = status;
    data['orderCount'] = orderCount;
    if (addressList != null) {
      data['addressList'] = addressList!.map((v) => v.toJson()).toList();
    }
    data['vendors'] = vendors;
    data['wishList'] = wishList;
    data['fcmToken'] = fcmToken;
    return data;
  }
}

class Address {
  String? id;
  String? customerId;
  String? line1;
  String? line2;
  double? latitude;
  double? longitude;
  String? city;
  String? state;
  String? country;
  String? postalCode;
  bool? isDefault;

  Address(
      {this.id,
        this.customerId,
        this.line1,
        this.line2,
        this.latitude,
        this.longitude,
        this.city,
        this.state,
        this.country,
        this.postalCode,
        this.isDefault,
       });

  Address.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    customerId = json['customerId'];
    line1 = json['line1'];
    line2 = json['line2'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    city = json['city'];
    state = json['state'];
    country = json['country'];
    postalCode = json['postalCode'];
    isDefault = json['isDefault'];

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['customerId'] = customerId;
    data['line1'] = line1;
    data['line2'] = line2;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['city'] = city;
    data['state'] = state;
    data['country'] = country;
    data['postalCode'] = postalCode;
    data['isDefault'] = isDefault;

    return data;
  }

  factory Address.fromGoogleJson(Map<String, dynamic> json) {
      final components = json['address_components'] as List<dynamic>?;

      // Helper to extract component based on type
      String? getComponent(String type) {
        return components
            ?.firstWhere(
              (component) => (component['types'] as List<dynamic>).contains(type),
          orElse: () => null,
        )?['long_name'];
      }

      final location = (json['geometry']?['location'] as Map<String, dynamic>?);

      return Address(
        id: json['id'] as String?,
        customerId: json['customerId'] as String?,
        line1: getComponent('plus_code'),
        line2: getComponent('route'),
        latitude: location?['lat'] as double?,
        longitude: location?['lng'] as double?,
        city: getComponent('locality'),
        state: getComponent('administrative_area_level_1'),
        country: getComponent('country'),
        postalCode: getComponent('postal_code'),
        isDefault: json['isDefault'] as bool?,
      );
    }

}
