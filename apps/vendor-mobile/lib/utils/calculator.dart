import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class Calculator {
  static double distanceBetweenLatLong(
      {required double lat1,
      required double lon1,
      required double lat2,
      required double lon2}) {
    return (Geolocator.distanceBetween(lat1, lon1, lat2, lon2)/1000).toPrecision(1); // Distance in KM
  }
}
