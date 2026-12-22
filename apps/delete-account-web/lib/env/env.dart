import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: 'assets/.env')
abstract class Env {
  @EnviedField(varName: 'PRODUCT_LIST_URL', obfuscate: true)
  static String productListUrl = _Env.productListUrl;

  @EnviedField(varName: 'ORDER_URL', obfuscate: true)
  static String orderListUrl = _Env.orderListUrl;

  @EnviedField(varName: 'USER_COLLECTION_REF', obfuscate: true)
  static String userCollectionRef = _Env.userCollectionRef;

  @EnviedField(varName: 'VENDOR_COLLECTION_REF', obfuscate: true)
  static String vendorCollectionRef = _Env.vendorCollectionRef;

  @EnviedField(varName: 'CATEGORIES_COLLECTION_REF', obfuscate: true)
  static String categoriesCollectionRef = _Env.categoriesCollectionRef;

  @EnviedField(varName: 'DASHBOARD_COLLECTION_REF', obfuscate: true)
  static String dashboardCollectionRef = _Env.dashboardCollectionRef;

  @EnviedField(varName: 'DELETE_ACCOUNT_COLLECTION_REF', obfuscate: true)
  static String deleteAccountCollectionRef = _Env.deleteAccountCollectionRef;

  @EnviedField(varName: 'DELIVERY_CHARGE_AMOUNT', obfuscate: true)
  static String deliveryChargeAmount = _Env.deliveryChargeAmount;

  @EnviedField(varName: 'FREE_DELIVERY_ORDER_AMOUNT', obfuscate: true)
  static String freeDeliveryAmount = _Env.freeDeliveryAmount;

  @EnviedField(varName: 'APP_ID', defaultValue: '', obfuscate: true)
  static String otpLessAppId = _Env.otpLessAppId;
}
