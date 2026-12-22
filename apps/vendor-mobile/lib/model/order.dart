

class Order {
  String? id;
  String? customerId;
  String? vendorId;
  List<OrderProduct>? products;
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
  String? reason;
  double? latitude ;
  double? longitude;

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
        this.reason,
        this.latitude,
        this.longitude,
        this.platformFee});

  Order.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    customerId = json['customerId'];
    vendorId = json['vendorId'];
    if (json['products'] != null) {
      products = <OrderProduct>[];
      json['products'].forEach((v) {
        products!.add(OrderProduct.fromJson(v));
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
    reason = json['reason'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    platformFee = json['platformFee'];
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
    data['reason'] = reason;
    data['platformFee'] = platformFee;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}

class OrderProduct {
  String? id;
  String? name;
  String? image;
  num? discountPrice;
  num? price;
  int? quantity;
  int? taxRate;
  String? unit;

  OrderProduct(
      {this.id,
        this.name,
        this.image,
        this.discountPrice,
        this.price,
        this.quantity,
        this.unit,
        this.taxRate});

  OrderProduct.fromJson(Map<String, dynamic> json) {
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
