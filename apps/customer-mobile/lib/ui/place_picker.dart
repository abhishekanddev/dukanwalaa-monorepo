import 'package:dukannwalaa/controller/place_picker.dart';
import 'package:dukannwalaa/env/env.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';

class PlacePickerView extends GetView<PlacePickerController> {
  const PlacePickerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PlacePicker(
        resizeToAvoidBottomInset: false,
        apiKey: Env.mapKey,
        initialPosition: controller.latLong,
        useCurrentLocation: true,
        selectInitialPosition: true,
        automaticallyImplyAppBarLeading: true,
        hintText: "Find a place ...",
        searchingText: "Please wait ...",
        selectText: "Select place",
        zoomGesturesEnabled: true,
        zoomControlsEnabled: true,
        ignoreLocationPermissionErrors: true,
        onMapCreated: (GoogleMapController controller) {
          kPrint("Map created");
        },
        onMapTypeChanged: (MapType mapType) {
          kPrint("Map type changed to ${mapType.toString()}");
        },
        onPlacePicked: (result) async {
          kPrint("Place picked: ${result.formattedAddress}");
          String? line1;
          String? line2;
          String? city;
          String? state;
          String? postalCode;
          String? country;
          for (var component in result.addressComponents ?? []) {
            if (component.types.contains('street_number')) {
              line1 = component.longName;
            }
            if (component.types.contains('route')) {
              line1 = '${line1 ?? ''} ${component.longName}'.trim();
            }
            if (component.types.contains('sublocality') ||
                component.types.contains('sublocality_level_1')) {
              line2 = component.longName;
            }
            if (component.types.contains('locality')) {
              city = component.longName;
            }
            if (component.types.contains('administrative_area_level_1')) {
              state = component.longName;
            }
            if (component.types.contains('postal_code')) {
              postalCode = component.longName;
            }
            if (component.types.contains('country')) {
              country = component.longName;
            }
          }
          if (postalCode?.isEmpty ?? true) {
            var address = await getAddressModelFromLatLng(LatLng(
                result.geometry!.location.lat, result.geometry!.location.lng));
            Address address1 = Address.fromGoogleJson(address);
            postalCode = address1.postalCode;
          }
          Address address = Address(
            line1: line1 ?? '',
            line2: line2 ?? '',
            city: city ?? '',
            state: state ?? '',
            postalCode: postalCode ?? '',
            country: country ?? '',
            latitude: result.geometry?.location.lat,
            longitude: result.geometry?.location.lng,
          );

          Get.back(result: address);
        },
        onTapBack: () {
          Get.back();
        },
      ),
    );
  }
}
