import 'package:floor/floor.dart';

@entity
class Address {
  @primaryKey
  String? id;
  String? line1;
  String? line2;
  String? city;
  String? pinCode;
  String? state;
  String? country;

  Address(
      {this.id,
      this.line1,
      this.line2,
      this.city,
      this.pinCode,
      this.state,
      this.country});

  Address.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    line1 = json['line1'];
    line2 = json['line2'];
    city = json['city'];
    pinCode = json['pinCode'];
    state = json['state'];
    country = json['country'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['line1'] = line1;
    data['line2'] = line2;
    data['city'] = city;
    data['pinCode'] = pinCode;
    data['state'] = state;
    data['country'] = country;
    return data;
  }
}
