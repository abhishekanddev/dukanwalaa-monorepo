import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: 'assets/.env')
abstract class Env {
  @EnviedField(varName: 'BASE_URL_V1', obfuscate: true)
  static String baseUrlV1 = _Env.baseUrlV1;

  @EnviedField(varName: 'GOOGLE_MAP_KEY', obfuscate: true)
  static String mapKey = _Env.mapKey;
  @EnviedField(varName: 'RAZORPAY_KEY_ID', obfuscate: true)
  static String rPayKey = _Env.rPayKey;

  @EnviedField(varName: 'RAZORPAY_KEY_ID_LIVE', obfuscate: true)
  static String rPayKeyProd = _Env.rPayKeyProd;
}
