import 'dart:convert';

import 'package:dukannwalaa/model/address.dart';
import 'package:dukannwalaa/model/customer.dart' as user;
import 'package:dukannwalaa/model/order.dart';
import 'package:dukannwalaa/model/product.dart';
import 'package:floor/floor.dart';

class StringListConverter extends TypeConverter<List<String>?, String> {
  @override
  List<String> decode(String? databaseValue) {
    List<String> result = [];
    if (databaseValue != 'null') {
      List<dynamic> rellyAStringList = jsonDecode(databaseValue ?? '');
      for (String string in rellyAStringList) {
        result.add(string);
      }
    }
    return result;
  }

  @override
  String encode(List<String>? value) {
    return json.encode(value);
  }
}

class ProductTypeConverter extends TypeConverter<Product?, String> {
  @override
  Product decode(String databaseValue) {
    final jsonFile = json.decode(databaseValue);
    return Product.fromJson(jsonFile);
  }

  @override
  String encode(Product? value) {
    return json.encode(value?.toJson());
  }
}

class ProductListTypeConverter extends TypeConverter<List<Product>?, String> {
  @override
  List<Product>? decode(String databaseValue) {
    final jsonFile = json.decode(databaseValue);
    List<Product> finances = [];
    finances = List.from(jsonFile['cartItem'])
        .map((e) => Product.fromJson(jsonDecode(e)))
        .toList();

    return finances;
  }

  @override
  String encode(List<Product>? value) {
    final data = <String, dynamic>{};
    data.addAll({'cartItem': value});
    return json.encode(data);
  }
}

class AddressTypeConverter extends TypeConverter<Address?, String> {
  @override
  Address decode(String databaseValue) {
    final jsonFile = json.decode(databaseValue);
    return Address?.fromJson(jsonFile);
  }

  @override
  String encode(Address? value) {
    return json.encode(value?.toJson());
  }
}

class SummaryTypeConverter extends TypeConverter<List<Products>?, String> {
  @override
  List<Products>? decode(String databaseValue) {
    final jsonFile = json.decode(databaseValue);
    List<Products> finances = [];
    finances = (jsonFile['summary'] as List<dynamic>)
        .map(
          (e) => Products.fromJson(e),
        )
        .toList();

    return finances;
  }

  @override
  String encode(List<Products>? value) {
    final data = <String, dynamic>{};
    data.addAll({'summary': value});
    return json.encode(data);
  }
}

class MapStringDynamicConverter extends TypeConverter<Map<String, dynamic>?, String> {
  @override
  Map<String, dynamic>? decode(String? databaseValue) {
    if (databaseValue == null || databaseValue == 'null') {
      return null;
    }
    return jsonDecode(databaseValue) as Map<String, dynamic>;
  }

  @override
  String encode(Map<String, dynamic>? value) {
    return jsonEncode(value);
  }
}


int doubleStringToInt(String? doubleString) {
  double doubleValue = double.parse(doubleString ?? '0');
  return doubleValue.round();
}

double intStringToDouble(String? intString) {
  int intValue = int.parse(intString ?? '0');
  return intValue.toDouble();
}

double toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is int) {
    return value.toDouble();
  } else if (value is num) {
    return value.toDouble();
  } else if (value is String) {
    return value.isEmpty ? 0.0 : double.parse(value);
  } else if (value == null) {
    return 0.0;
  } else {
    return value;
  }
}

extension Ex on double {
  double toPrecision(int n) => double.parse(toStringAsFixed(n));
}

int toInt(dynamic value) {
  if (value == null) return 0;
  if (value is double) {
    return value.toInt();
  } else if (value is num) {
    return value.toInt();
  } else if (value is String) {
    return value.isEmpty ? 0 : int.parse(value);
  } else {
    return value;
  }
}

String addressIntoString(user.Customer? user) {
  if (user == null) return '';
  var address = user.addressList?.firstOrNull;
  if (address == null) return '';
  return '${address.line1 ?? ''} ${address.line2 ?? ''} ${address.city} ${address.state} ${address.country} ${address.postalCode}';
}
