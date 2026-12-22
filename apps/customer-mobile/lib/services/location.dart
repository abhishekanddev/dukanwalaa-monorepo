import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/utility/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position?> getCurrentLocation() async {
    Position? position;
    try {
      bool res = await PermissionHandler.requestLocationPermission();
      if (res) {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 5)),
        );
      }
      return position;
    } catch (e) {
      showSnackBar(e);
      return position;
    }
  }
}
