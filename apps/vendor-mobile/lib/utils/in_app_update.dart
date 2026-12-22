import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> checkForUpdate() async {
  PackageInfo packageInfo = await PackageInfo.fromPlatform();
  if (packageInfo.version == '1.0.0') return;
  AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();
  if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
    InAppUpdate.performImmediateUpdate().catchError((e) {
      return e;
      // showSnackBar(e.toString());
    }).catchError((e) {
      return e;
      // showSnackBar(e.toString());
    });
  }
}
