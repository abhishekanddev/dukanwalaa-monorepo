import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/utility/type_converter.dart';
import 'package:dukannwalaa/model/coupon.dart';

class Order {
  String? id;
  String? customerId;
  String? vendorId;
  List<Products>? products;
  num? subTotal;
  num? deliveryCharge;
  num? discount;
  num? totalAmount;
  bool? cod;
  int? createdAt;
  String? orderStatus;
  String? address;
  String? name;
  String? mobile;
  int? expectedDeliveryDate;
  int? deliveryDate;
  String? notes;
  int? updatedAt;
  int? platformFee;
  double? latitude;
  double? longitude;
  String? paymentMode;
  String? reason;
  String? razorPayOrderId;
  Coupon? coupon;

  Order(
      {this.id,
      this.customerId,
      this.vendorId,
      this.products,
      this.subTotal,
      this.deliveryCharge,
      this.discount,
      this.totalAmount,
      this.cod,
      this.createdAt,
      this.orderStatus,
      this.address,
      this.name,
      this.mobile,
      this.expectedDeliveryDate,
      this.deliveryDate,
      this.notes,
      this.updatedAt,
      this.latitude,
      this.longitude,
      this.paymentMode,
      this.reason,
      this.platformFee,
      this.razorPayOrderId,
        this.coupon,
      });

  Order.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    customerId = json['customerId'];
    vendorId = json['vendorId'];
    if (json['products'] != null) {
      products = <Products>[];
      json['products'].forEach((v) {
        products!.add(Products.fromJson(v));
      });
    }
    subTotal = json['subTotal'];
    deliveryCharge = json['deliveryCharge'];
    discount = json['discount'];
    totalAmount = json['totalAmount'];
    cod = json['cod'];
    createdAt = json['createdAt'];
    orderStatus = json['orderStatus'];
    address = json['address'];
    name = json['name'];
    mobile = json['mobile'];
    expectedDeliveryDate = json['expectedDeliveryDate'];
    deliveryDate = json['deliveryDate'];
    notes = json['notes'];
    updatedAt = json['updatedAt'];
    platformFee = json['platformFee'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    reason = json['reason'];
    paymentMode = json['paymentMode'];
    razorPayOrderId = json['razorPayOrderId'];
    if (json['coupon'] != null) {
      coupon = Coupon.fromJson(json['coupon']);
    }

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['customerId'] = customerId;
    data['vendorId'] = vendorId;
    if (products != null) {
      data['products'] = products!.map((v) => v.toJson()).toList();
    }
    data['subTotal'] = subTotal;
    data['deliveryCharge'] = deliveryCharge;
    data['discount'] = discount;
    data['totalAmount'] = totalAmount;
    data['cod'] = cod;
    data['createdAt'] = createdAt;
    data['orderStatus'] = orderStatus;
    data['address'] = address;
    data['name'] = name;
    data['mobile'] = mobile;
    data['expectedDeliveryDate'] = expectedDeliveryDate;
    data['deliveryDate'] = deliveryDate;
    data['notes'] = notes;
    data['updatedAt'] = updatedAt;
    data['platformFee'] = platformFee;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['paymentMode'] = paymentMode;
    data['razorPayOrderId'] = razorPayOrderId;
    data['reason'] = reason;
    if (coupon != null) {
      data['coupon'] = coupon!.toJson();
    }
    return data;
  }
}

class Products {
  String? id;
  String? name;
  String? image;
  num? discountPrice;
  num? price;
  int? quantity;
  int? taxRate;
  String? unit;

  Products(
      {this.id,
      this.name,
      this.image,
      this.discountPrice,
      this.price,
      this.unit,
      this.quantity,
      this.taxRate});

  Products.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    discountPrice = json['discountPrice'];
    price = json['price'];
    quantity = json['quantity'];
    taxRate = json['taxRate'];
    unit = json['unit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['image'] = image;
    data['discountPrice'] = discountPrice;
    data['price'] = price;
    data['quantity'] = quantity;
    data['taxRate'] = taxRate;
    data['unit'] = unit;
    return data;
  }
}

Products getProductsFromCart(Cart cart) => Products(
    image: cart.cartItem?.mainImageUrl ?? '',
    discountPrice: toDouble(cart.cartItem?.discountPrice),
    price: toDouble(cart.cartItem?.price),
    id: cart.cartItem?.id,
    unit: cart.cartItem?.unit,
    name: cart.cartItem?.name ?? '',
    taxRate: cart.cartItem?.taxRate,
    quantity: cart.quantity);
