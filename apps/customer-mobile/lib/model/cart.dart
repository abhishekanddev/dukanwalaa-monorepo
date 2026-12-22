import 'package:dukannwalaa/model/product.dart';
import 'package:floor/floor.dart';

@entity
class Cart {
  @PrimaryKey(autoGenerate: false)
  String? id;
  @ColumnInfo(name: 'vendorId')
  String? vendorId;
  @ColumnInfo(name: 'cartItem')
  Product? cartItem;
  int? quantity;
  double? discountPrice;
  double? price;
  int? gst;

  Cart(
      {this.id,
      required this.vendorId,
      this.quantity,
      required this.cartItem,
      required this.discountPrice,
      required this.price,
      required this.gst});

  Cart.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    vendorId = json['vendorId'];
    discountPrice = json['discountPrice'];
    quantity = json['quantity'];
    price = json['price'];
    gst = json['gst'];
    if (json['cartItem'] != null) {
      Product.fromJson(json['cartItem']);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['vendorId'] = vendorId;
    data['quantity'] = quantity;
    data['price'] = price;
    data['gst'] = gst;
    data['discountPrice'] = discountPrice;
    if (data['cartItem'] != null) {
      data['cartItem'] = cartItem?.toJson();
    }

    return data;
  }
}
