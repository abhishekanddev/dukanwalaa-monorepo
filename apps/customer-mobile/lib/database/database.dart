
import 'dart:async';

import 'package:dukannwalaa/database/card_dao.dart';
import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/model/product.dart';
import 'package:dukannwalaa/utility/type_converter.dart';
import 'package:floor/floor.dart';
// ignore: depend_on_referenced_packages
import 'package:sqflite/sqflite.dart' as sqflite;


part 'database.g.dart';

@TypeConverters([
  StringListConverter,
  ProductTypeConverter,
  ProductListTypeConverter,
  AddressTypeConverter,
  SummaryTypeConverter,
  MapStringDynamicConverter
])
@Database(version: 2, entities: [Cart , Product])
abstract class AppDatabase extends FloorDatabase {
  CartDao get cartDao;
}
