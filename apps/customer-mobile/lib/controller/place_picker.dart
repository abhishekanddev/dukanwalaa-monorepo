import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class PlacePickerController extends GetxController {
  late LatLng latLong;

  @override
  void onInit() {
    super.onInit();
    latLong = const LatLng(26.8467, 80.9462);
    var location = Get.arguments;
    if (location != null) {
      latLong = LatLng(location['lat'], location['long']);
    }
  }
}
