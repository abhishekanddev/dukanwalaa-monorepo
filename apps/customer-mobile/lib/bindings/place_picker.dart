import 'package:dukannwalaa/controller/place_picker.dart';
import 'package:get/get.dart';

class PlacePickerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PlacePickerController());
  }
}
