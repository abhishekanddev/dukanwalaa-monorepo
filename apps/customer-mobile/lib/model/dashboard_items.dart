import 'package:dukannwalaa/model/product.dart';

class DashboardProduct {
  String? id;
  String? vendorId;
  String? title;
  String? subTitle;
  int? color;
  int? textColor;
  bool? active;
  List<Product>? products;

  DashboardProduct(
      {this.id,
      this.vendorId,
      this.title,
      this.subTitle,
      this.color,
      this.active,
      this.textColor,
      this.products});

  DashboardProduct.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    vendorId = json['vendorId'];
    title = json['title'];
    subTitle = json['subTitle'];
    color = json['color'];
    active = json['active'];
    textColor = json['textColor'];
    // Fix the products list conversion
    if (json['products'] != null) {
      products = <Product>[];
      json['products'].forEach((product) {
        if (product is Map<String, dynamic>) {
          products!.add(Product.fromJson(product));
        } else if (product is Product) {
          products!.add(product);
        }
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['vendorId'] = vendorId;
    data['title'] = title;
    data['subTitle'] = subTitle;
    data['color'] = color;
    data['active'] = active;
    data['products'] = products;
    data['textColor'] = textColor;
    return data;
  }
}
