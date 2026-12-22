import 'dart:io';

import 'package:dukannwalaa/services/api_service.dart';
import 'package:dukannwalaa/services/notification/notification.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/file_handler.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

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

  Future<Map<String, dynamic>> downloadInvoice(String orderId) async {
    try {
      // Request permissions
      if (Platform.isAndroid) {
        final notificationStatus = await Permission.notification.request();

        if (!notificationStatus.isGranted) {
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

      // Get the app's documents directory
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final fileName = 'receipt_${orderId}_$timestamp.pdf';
      final filePath = '${directory.path}/$fileName';

      // Save the file
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);
      //open file
      FileHandler.openFile(file);
      // Show success notification
      NotificationService().showFileNotification(
          title: 'Receipt Downloaded',
          body: '$fileName Tap to view',
          fileLocation: file.path);

      return {'success': true, 'error': null, 'filePath': filePath};
    } catch (e) {
      NotificationService().showFileNotification(
          title: 'Receipt Download failed',
          body: '',
          fileLocation: '');
      return {'success': false, 'error': e.toString(), 'filePath': null};
    }
  }

  static Future<String?> downloadAndSaveFile(String url, String fileName) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        return filePath;
      } else {
        print('Failed to download image: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error downloading image: $e');
      return null;
    }
  }
}