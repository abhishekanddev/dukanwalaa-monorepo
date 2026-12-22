import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/services/upload_file.dart';

class PhotoUpload extends StatefulWidget {
  final Function(dynamic) onUpload; // Callback to return uploaded file URL(s)
  final bool multipleChoose;
  final String? folderName;
  final double? width;
  final double? height;

  const PhotoUpload({
    super.key,
    required this.onUpload,
    this.multipleChoose = false,
    this.folderName,
    this.width,
    this.height,
  });

  @override
  _PhotoUploadState createState() => _PhotoUploadState();
}

class _PhotoUploadState extends State<PhotoUpload> {
  List<String>? filePaths; // To store the selected file paths
  bool isUploading = false; // Show upload progress

  /// Handles file selection and validation for both single and multiple files.
  Future<void> _selectFiles({required ImageSource source}) async {
    final ImagePicker picker = ImagePicker();

    try {
      if (widget.multipleChoose && source == ImageSource.gallery) {
        // Allow multiple image selection from gallery
        final List<XFile>? images = await picker.pickMultiImage();
        if (images != null) {
          await _processFiles(images.map((image) => image.path).toList());
        }
      } else {
        // Single image selection (gallery or camera)
        final XFile? image = await picker.pickImage(source: source);
        if (image != null) {
          await _processFiles([image.path]);
        }
      }
    } catch (e) {
      _showError('Failed to select files: $e');
    }
  }

  /// Validates and processes the selected files.
  Future<void> _processFiles(List<String> paths) async {
    final validPaths = paths.where((path) {
      final mimeType = lookupMimeType(path);
      if (mimeType == null ||
          !['image/jpeg', 'image/png', 'image/gif'].contains(mimeType)) {
        _showError('Unsupported file type: $path');
        return false;
      }
      return true;
    }).toList();

    if (validPaths.isEmpty) return;

    setState(() {
      filePaths = validPaths;
    });

    await _uploadFiles(filePaths!);
  }

  /// Uploads files to the server and triggers the callback.
  Future<void> _uploadFiles(List<String> paths) async {
    setState(() => isUploading = true);

    try {
      final uploadedUrls = <String>[];

      for (final path in paths) {
        final file = File(path);
        final response = await UploadFileService.uploadFile(
          endpoint: 'file/category', // Replace with your folder name
          file: file,
          folderName: widget.folderName ?? 'default',
        );

        if (response['status'] == true) {
          uploadedUrls.add(response['data']['fileUrl']);
        } else {
          _showError('File upload failed: ${response['message']}');
        }
      }

      widget
          .onUpload(widget.multipleChoose ? uploadedUrls : uploadedUrls.first);
    } catch (e) {
      _showError('An error occurred during upload: $e');
    } finally {
      setState(() => isUploading = false);
    }
  }

  /// Displays an error message in a SnackBar.
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  /// Displays a dialog for the user to choose between gallery or camera.
  void _showImageSourceDialog() {
    showModalBottomSheet(
      backgroundColor: MyColor.white,
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _selectFiles(source: ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _selectFiles(source: ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isUploading ? null : _showImageSourceDialog,
      child: Container(
        width: widget.width ?? 25.w,
        height: widget.height ?? 25.w,
        decoration: BoxDecoration(
          color: MyColor.grey7D,
          borderRadius: BorderRadius.circular(2.w),
        ),
        child: isUploading
            ? Padding(
                padding: EdgeInsets.all(5.w),
                child: loadingScreen(),
              )
            : Icon(
                Icons.camera_alt_outlined,
                color: MyColor.greyAC,
                size: widget.height == null ? 20.w : (widget.height! * .7),
              ),
      ),
    );
  }
}
