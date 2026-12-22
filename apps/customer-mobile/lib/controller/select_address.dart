import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/auth_service.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/permission_handler.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class SelectAddressController extends GetxController with WidgetsBindingObserver {
  CacheManager cacheManager = CacheManager();
  Position? position;
  List<Placemark> placeMarks = [];
  bool isLoading = false;

  // Flag to track if we're waiting for permission
  bool isWaitingForPermission = false;

  bool isCustomerHasValidAddress = false;

  //Address
  Customer? customer;

  @override
  void onInit() {
    super.onInit();
    // Register for lifecycle events
    WidgetsBinding.instance.addObserver(this);
    customer = CacheManager().readUser();
    updateAddressValidityStatus();
  }

  @override
  void onClose() {
    // Unregister from lifecycle events
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When app resumes and we were waiting for permission
    if (state == AppLifecycleState.resumed && isWaitingForPermission) {
      isWaitingForPermission = false;
      // Check if permission is now granted
      _checkPermissionAndGetLocation();
    }
  }

  // Check if permission is granted and get location
  Future<void> _checkPermissionAndGetLocation() async {
    final status = await PermissionHandler.checkLocationStatus();
    if (status == LocationStatus.granted) {
      // Permission granted, continue with location fetching
      getCurrentLocation();
    }
  }

  // Update the address validity status based on current customer data
  void updateAddressValidityStatus() {
    isCustomerHasValidAddress = customer?.addressList != null &&
        (customer?.addressList?.isNotEmpty ?? false) &&
        customer?.addressList?.first.longitude != null;
    update();
  }

  //Use Current Location
  Future<void> userCurrentLocation(Customer? customer) async {
    // Update the customer reference
    this.customer = customer;
    // Start the location fetching process
    await getCurrentLocation();
    // The rest is handled by _fetchLocation and _createAndSaveAddress
  }

  //On Select Address
  Future<void> onSelectAddress() async {
    Get.offAllNamed(Routes.dashboard);
  }

  getCurrentLocation() async {
    isLoading = true;
    update();
    try {
      // First check current permission status
      final status = await PermissionHandler.checkLocationStatus();
      if (status == LocationStatus.granted) {
        // Permission already granted, get location directly
        await _fetchLocation();
      } else {
        // Need to request permission
        isWaitingForPermission = true;
        bool res = await PermissionHandler.requestLocationPermission();
        if (res) {
          // Permission granted immediately
          isWaitingForPermission = false;
          await _fetchLocation();
        } else {
          // Permission denied or will be handled on resume
          isLoading = false;
          update();
        }
      }
    } catch (e) {
      isWaitingForPermission = false;
      showSnackBar(Strings.somethingWentWrongPlTryAgain);
      isLoading = false;
      update();
    }
  }

  // Helper method to fetch location
  Future<void> _fetchLocation() async {
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 5)),
      );
      placeMarks = await placemarkFromCoordinates(
          position?.latitude ?? 0.0, position?.longitude ?? 0.0);
      isLoading = false;
      update();

      // If we have a customer, proceed with creating the address
      if (customer != null && position != null) {
        await _createAndSaveAddress();
      }
    } catch (e) {
      showSnackBar(Strings.somethingWentWrongPlTryAgain);
      isLoading = false;
      update();
    }
  }

  // Helper method to create and save address
  Future<void> _createAndSaveAddress() async {
    if (position == null || placeMarks.isEmpty || customer == null) return;

    // Create a local variable to ensure customer is not null throughout the method
    Customer currentCustomer = customer!;

    Address address = Address(
      //line 1 is empty for choosing current location so I can check at checkout
      line1: "",
      line2: placeMarks.first.subLocality,
      city: placeMarks.first.locality,
      state: placeMarks.first.administrativeArea,
      country: placeMarks.first.country,
      postalCode: placeMarks.first.postalCode,
      latitude: position?.latitude,
      longitude: position?.longitude,
      customerId: cacheManager.readUser()?.id,
    );

    // Add to existing addresses instead of replacing them
    if (currentCustomer.addressList == null) {
      currentCustomer.addressList = [address];
    } else {
      // Check if we already have a current location address (empty line1)
      int existingIndex = currentCustomer.addressList!.indexWhere(
          (a) => a.line1 == null || a.line1!.isEmpty);

      if (existingIndex >= 0) {
        // Replace the existing current location
        currentCustomer.addressList![existingIndex] = address;
      } else {
        // Add as a new address
        currentCustomer.addressList!.add(address);
      }
    }

    await cacheManager.writeUser(currentCustomer);
    updateAddressValidityStatus();
    Get.back(result: address);
    await AuthService.updateAddress(address);
  }

  navigateToPlacePickerAndHandleAddress() {
    Get.toNamed(Routes.placePicker)?.then(
      (value) {
        kPrint(value);
        if (value != null && value is Address) {
          _navigateToEditAccountAndHandleAddress(value);
        }
      },
    );
  }

  _navigateToEditAccountAndHandleAddress(Address address) {
    Get.toNamed(Routes.editAccount, arguments: address)?.then(
      (value) {
        if (value != null && value is Address) {
          // Find if this address already exists in the list
          int existingIndex = -1;
          if (customer?.addressList != null) {
            existingIndex = customer!.addressList!.indexWhere(
                (a) => a.id == address.id);
          }

          // Update or add the address
          if (existingIndex >= 0) {
            customer!.addressList![existingIndex] = value;
          } else if (customer?.addressList != null) {
            customer!.addressList!.add(value);
          } else {
            customer?.addressList = [value];
          }

          CacheManager().writeUser(customer);
          updateAddressValidityStatus();
          Get.back(result: value);
        }
      },
    );
  }
}
