import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:vendor/services/api_service.dart';
import 'package:vendor/services/notification/notification.dart';
import 'package:vendor/utils/alert_box.dart';
import 'package:vendor/utils/cache_manager.dart';

class Downloader {
  static final Downloader _instance = Downloader._internal();

  static Downloader get instance => _instance;

  Downloader._internal();

  static Future<Map<String, String>> getHeaders() async {
    final token = CacheManager().readString(key: CacheManager.authToken);

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // Add any other headers you need
    };
  }

  Future<Map<String, dynamic>> downloadReceipt(String orderId) async {
    try {
      // Request permissions
      if (Platform.isAndroid) {
        final storageStatus = await getStoragePermission();
        final notificationStatus = await Permission.notification.request();

        if (!storageStatus) {
          alertBoxConfirmation(
              title: 'Permission Denied',
              middleText: 'Please give storage permission from setting',
              textConfirm: 'Open Setting',
              cancelText: 'Back',
              onCancel: () => Get.back(),
              yes: () {
                openAppSettings();
              });
        }
        if (!storageStatus || !notificationStatus.isGranted) {
          return {
            'success': false,
            'error': 'Required permissions not granted',
            'filePath': null
          };
        }
      }

      // Make the API request
      final headers = await getHeaders();
      headers['Accept'] = 'application/pdf';

      final response = await http.get(
        Uri.parse('${ApiService.baseUrlV1}order/$orderId/receipt'),
        headers: headers,
      );

      if (response.statusCode != 200) {
        // await _showErrorNotification('Download failed');
        return {
          'success': false,
          'error': 'Server returned ${response.statusCode}',
          'filePath': null
        };
      }

      // Get download directory
      final downloadPath = await _getDownloadPath();
      final timestamp = DateTime
          .now()
          .millisecondsSinceEpoch
          .toString();
      final fileName = 'receipt_${orderId}_$timestamp.pdf';
      final filePath = '$downloadPath/$fileName';

      // Save the file
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      // Show success notification
      NotificationService().showFileNotification(
          title: 'Receipt Downloaded',
          body: '$fileName Tap to view',
          fileLocation: file.path);

      return {'success': true, 'error': null, 'filePath': filePath};
    } catch (e) {
      NotificationService().showFileNotification(
          title: 'Receipt Download failed', body: '', fileLocation: '');
      return {'success': false, 'error': e.toString(), 'filePath': null};
    }
  }

  static Future<String> _getDownloadPath() async {
    return "/storage/emulated/0/Download";
  }

  Future<void> downloadToDownloads(String orderId) async {
    if (await Permission.manageExternalStorage
        .request()
        .isGranted ||
        await Permission.storage
            .request()
            .isGranted) {
      // Permissions are granted
    } else {
      // Handle the case where permissions are not granted
    }
    PermissionStatus status = await Permission.storage.request();
    // Request storage permissions
    if (await Permission.manageExternalStorage.isGranted ||
        await Permission.storage.isGranted) {
      Directory? downloadsDirectory = Directory('/storage/emulated/0/Download');

      if (downloadsDirectory.existsSync()) {
        final headers = await getHeaders();
        headers['Accept'] = 'application/pdf';
        final timestamp = DateTime
            .now()
            .millisecondsSinceEpoch
            .toString();
        final fileName = 'receipt_${orderId}_$timestamp.pdf';
        final filePath = '${downloadsDirectory.path}/$fileName';
        final response = await http.get(
          Uri.parse('${ApiService.baseUrlV1}order/$orderId/receipt'),
          headers: headers,
        );
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        print('File saved to Downloads folder: $filePath');
        // Show success notification
        NotificationService().showFileNotification(
            title: 'Receipt Downloaded',
            body: '$fileName Tap to view',
            fileLocation: file.path);
      } else {
        print('Downloads directory not found');
      }
    } else {
      // Request permissions
      final permissionStatus = await Permission.storage.request();
      if (permissionStatus.isGranted) {
        downloadToDownloads(orderId);
      } else {
        print('Storage permission denied');
      }
    }
  }
}

Future<bool> getStoragePermission() async {
  AndroidDeviceInfo build = await DeviceInfoPlugin().androidInfo;
  if (build.version.sdkInt >= 30) {
    var re = await Permission.manageExternalStorage.request();
    return re.isGranted;
  } else {
    var result = await Permission.storage.request();
    return result.isGranted;
  }
}