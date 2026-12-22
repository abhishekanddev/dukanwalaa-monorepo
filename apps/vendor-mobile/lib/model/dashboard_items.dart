import 'package:vendor/model/product.dart';

class DashboardProduct {
  String? id;
  String? title;
  String? subTitle;
  int? color;
  int? textColor;
  bool? active;
  List<Product>? products;

  DashboardProduct(
      {this.id,
        this.title,
        this.subTitle,
        this.color,
        this.active,
        this.textColor,
        this.products});

  DashboardProduct.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    subTitle = json['subTitle'];
    color = json['color'];
    active = json['active'];
    textColor = json['textColor'];
    if(json['products']!=null) {
      products = (json['products'] as List<dynamic>).map((e) => Product.fromJson(e)).toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['subTitle'] = subTitle;
    data['color'] = color;
    data['active'] = active;
    data['products'] = products?.map((e) => e.toDashboardProductJson()).toList();
    data['textColor'] = textColor;
    return data;
  }
}
