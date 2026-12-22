import 'dart:convert';

import 'package:vendor/model/customer.dart';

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

String addressIntoString(Customer? user) {
  if (user == null) return '';
  var address = user.addressList?.firstOrNull;
  if (address == null) return '';
  return '${address.line1 ?? ''} ${address.line2 ?? ''} ${address.city} ${address.state} ${address.country} ${address.postalCode}';
}
