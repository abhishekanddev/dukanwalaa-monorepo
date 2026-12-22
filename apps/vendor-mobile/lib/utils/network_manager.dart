import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkManager {
  static Future<bool> checkInternet() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult.contains(ConnectivityResult.none)) {
      return false;
    }
    return true;
  }
}
