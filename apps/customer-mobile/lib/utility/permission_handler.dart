import 'dart:async';
import 'dart:io';

import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/alert_box.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

class PermissionHandler {
  static Future<Directory?> requestDownloadsDirectory() async {
    return await getExternalStorageDirectory();
  }

  static Future<LocationStatus> checkLocationStatus() async {
    // Check if location services are enabled
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationStatus.serviceDisabled;
    }

    // Check permission status
    final permission = await Geolocator.checkPermission();
    switch (permission) {
      case LocationPermission.denied:
        return LocationStatus.permissionDenied;
      case LocationPermission.deniedForever:
        return LocationStatus.permissionDeniedForever;
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        return LocationStatus.granted;
      default:
        return LocationStatus.permissionDenied;
    }
  }

  static Future<bool> requestLocationPermission() async {
    final status = await checkLocationStatus();

    switch (status) {
      case LocationStatus.serviceDisabled:
        return await _handleServiceDisabled();

      case LocationStatus.permissionDenied:
        return await _handlePermissionDenied();

      case LocationStatus.permissionDeniedForever:
        return await _handlePermissionDeniedForever();

      case LocationStatus.granted:
        return true;
    }
  }

  static Future<bool> _handleServiceDisabled() async {
    final completer = Completer<bool>();

    await alertBoxConfirmation(
        barrierDismissible: true,
        yes: () async {
          await Geolocator.openLocationSettings();
          // Wait for a moment to let the user enable the service
          await Future.delayed(const Duration(seconds: 1));
          // Recheck status after settings opened
          final newStatus = await checkLocationStatus();
          completer.complete(newStatus == LocationStatus.granted);
        },
        title: 'Location Service Required',
        middleText: 'Please enable location service to continue',
        onCancel: () {
          completer.complete(false);
        },
        cancelText: 'Cancel',
        textConfirm: 'Open Settings');

    return completer.future;
  }

  static Future<bool> _handlePermissionDenied() async {
    final permission = await Geolocator.requestPermission();
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  static Future<bool> _handlePermissionDeniedForever() async {
    final completer = Completer<bool>();

    await showDialog(
        context: Get.context!,
        barrierDismissible: false,
        routeSettings:
            const RouteSettings(name: Routes.locationPermissionDialog),
        builder: (context) => alertBoxConfirmation(yes: () async {
              await Geolocator.openAppSettings();
              Get.back();
              // Wait for a moment to let the user change settings
              await Future.delayed(const Duration(seconds: 1));
              // Recheck status after settings opened
              final newStatus = await checkLocationStatus();
              completer.complete(newStatus == LocationStatus.granted);
            })
        );

    return completer.future;
  }
}

enum LocationStatus {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  granted
}
