import 'package:vendor/utils/type_converter.dart';

class Product {
  String? id;
  String? name;
  String? price;
  String? discountPrice;
  String? offPercentage;
  String? unit;
  int? taxRate;
  bool? isActive;
  int? stock;
  String? description;
  String? mainImageUrl;
  String? productType;
  List<String>? images;
  List<String>? categoryIds;
  Map<String, dynamic>? attributes;

  Product({
    this.id,
    this.name,
    this.price,
    this.discountPrice,
    this.offPercentage,
    this.unit,
    this.taxRate,
    this.isActive,
    this.stock,
    this.description,
    this.mainImageUrl,
    this.productType,
    this.images,
    this.categoryIds,
    this.attributes,
  });

  Product.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    price = json['price'];
    discountPrice = json['discountPrice'];
    offPercentage =
        (100 - (toDouble(json['discountPrice']) / toDouble(json['price'])) * 100)
            .toString();
    unit = json['unit'];
    taxRate = toInt(json['taxRate']);
    isActive = json['isActive'];
    stock = json['stock'];

    description = json['description'];

    mainImageUrl = json['mainImageUrl'];
    productType = json['productType'];
    categoryIds = json['categoryIds']?.cast<String>();
    images = json['images']?.cast<String>();
    attributes = json['attributes'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['price'] = price;
    data['discountPrice'] = discountPrice;
    data['offPercentage'] = offPercentage;
    data['unit'] = unit;
    data['taxRate'] = taxRate;
    data['isActive'] = isActive;
    data['stock'] = stock;
    data['description'] = description;
    data['mainImageUrl'] = mainImageUrl;
    data['productType'] = productType ?? 'GROCERY';
    data['categoryIds'] = categoryIds;
    data['images'] = images;
    data['attributes'] = attributes;
    return data;
  }

  Map<String, dynamic> toDashboardProductJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['price'] = price;
    data['discountPrice'] = discountPrice;
    data['unit'] = unit;
    data['taxRate'] = taxRate;
    data['stock'] = stock;
    data['description'] = description;
    data['mainImageUrl'] = mainImageUrl;
    data['isActive'] = isActive ?? false;
    data['productType'] = productType ?? 'GROCERY';
    return data;
  }
}
