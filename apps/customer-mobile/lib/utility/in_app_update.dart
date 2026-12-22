import 'dart:io';

import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/services.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> checkForUpdate() async {
  PackageInfo packageInfo = await PackageInfo.fromPlatform();
  if (packageInfo.version == '1.0.0') return;
  AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();
  if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
    await InAppUpdate.performImmediateUpdate().catchError((e) {
      kPrint("Update canceled or failed: $e");
      showSnackBar("Update is required. Closing app.");
      Future.delayed(const Duration(seconds: 2), () {
        if (Platform.isAndroid) {
          exit(0); // Force close on Android
        } else if (Platform.isIOS) {
          SystemNavigator.pop(); // Closes app on iOS (may not always work)
        }
      });
      return e;
    });
  }
}
