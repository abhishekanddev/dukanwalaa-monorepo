import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/services.dart';

class ConnectionStatusChange {
  static final ConnectionStatusChange _instance =
      ConnectionStatusChange._internal();

  ConnectionStatusChange._internal();

  factory ConnectionStatusChange() {
    return _instance;
  }

  String connectionStatus = 'none';
  final Connectivity _connectivity = Connectivity();

  Future<void> initConnectivity() async {
    List<ConnectivityResult> result =
        await (Connectivity().checkConnectivity());
    // Platform messages may fail, so we use a try/catch PlatformException.
    try {
      result = await _connectivity.checkConnectivity();
    } on PlatformException catch (e) {
      kPrint(e.toString());
    }
    _connectivity.onConnectivityChanged.listen((updateConnectionStatus) {});

    return updateConnectionStatus(result);
  }

  Future<void> updateConnectionStatus(
      List<ConnectivityResult> connectivityResult) async {
    if (connectivityResult.contains(ConnectivityResult.none)) {
      connectionStatus = 'none';
      // Get.to(const NoInternetConnectionScreen());
    } else if (connectivityResult.contains(ConnectivityResult.wifi) ||
        connectivityResult.contains(ConnectivityResult.mobile)) {
      connectionStatus = 'mobile';
    }
  }
}
