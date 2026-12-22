import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/services/api_service.dart';

class MaintenanceScreen extends StatefulWidget {
  final String? message;

  const MaintenanceScreen({super.key, this.message});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  bool _isChecking = false;

  Future<void> _showExitDialog() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Exit App',
            style: TextStyle(
              fontSize: 18.sp,
              color: MyColor.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Do you want to exit the application?',
            style: TextStyle(
              fontSize: 16.sp,
              color: MyColor.black,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'No',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: MyColor.grey81,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                'Yes',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: MyColor.green5A,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldExit ?? false) {
      if (Platform.isAndroid) {
        SystemNavigator.pop();
      } else if (Platform.isIOS) {
        exit(0);
      }
    }
  }

  Future<void> _checkServerAndRetry() async {
    if (_isChecking) return;

    setState(() {
      _isChecking = true;
    });

    try {
      final isHealthy = await ApiService.instance.checkServerHealth();

      if (!mounted) return;

      if (isHealthy) {
        Get.back(); // Return to previous screen if server is healthy
      } else {
        showSnackBar(
            'Server is still under maintenance. Please try again later.');
      }
    } catch (e) {
      if (!mounted) return;
      showSnackBar('Unable to check server status. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _showExitDialog();
        }
      },
      child: Scaffold(
        backgroundColor: MyColor.white,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                loadSvgAsset(
                  fileName: 'ic_empty_location',
                  height: 30.h,
                  width: 30.h,
                ),
                SizedBox(height: 4.h),
                boldDynamic(
                  'Under Maintenance',
                  textSize: 24.sp,
                  textColor: MyColor.black,
                ),
                SizedBox(height: 2.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: mediumDynamic(
                    widget.message ??
                        'We are currently performing maintenance. Please try again later.',
                    textSize: 16.sp,
                    textColor: MyColor.grey81,
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 4.h),
                _isChecking
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _checkServerAndRetry,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MyColor.green5A,
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 1.5.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: mediumDynamic(
                          'Try Again',
                          textSize: 16.sp,
                          textColor: MyColor.white,
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
