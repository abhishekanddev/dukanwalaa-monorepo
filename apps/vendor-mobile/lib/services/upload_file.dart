import 'dart:io';

import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:vendor/services/api_service.dart';

class UploadFileService {
  static Future<Map<String, dynamic>> uploadFile({
    required String endpoint,
    required File file,
    required String folderName,
  }) async {
    try {
      final String fileName = file.path.split('/').last;

      // Get the MIME type of the file
      final String? mimeType = lookupMimeType(file.path);

      // Validate file type before uploading
      if (mimeType == null || !_isAllowedFileType(mimeType)) {
        return {
          'status': false,
          'message':
              'Invalid file type. Allowed types are: JPEG, PNG, GIF, PDF, and WebP',
        };
      }

      var data = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
          contentType: MediaType.parse(mimeType),
        ),
      });

      var response = await ApiService.instance
          .postRequest(endpoint: 'file/$folderName', data: data);
      return response;
    } catch (e) {
      return {
        'status': false,
        'message': 'Upload failed: $e',
      };
    }
  }

  static bool _isAllowedFileType(String mimeType) {
    final allowedTypes = {
      'image/jpeg',
      'image/jpg',
      'image/png',
      'image/gif',
      'application/pdf',
      'image/webp',
    };
    return allowedTypes.contains(mimeType);
  }
}
