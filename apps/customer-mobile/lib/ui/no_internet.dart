import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../utility/network_manager.dart';

class NoInternetScreen extends StatefulWidget {
  const NoInternetScreen({super.key});

  @override
  NoInternetScreenState createState() => NoInternetScreenState();
}

class NoInternetScreenState extends State<NoInternetScreen> {
  bool _isLoading = false;

  Future<void> _retryConnection() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final isConnected = await NetworkManager.checkInternet();
      if (isConnected) {
        Get.back(); // Go back if connected
      } else {
        showSnackBar('Still no internet connection.');
      }
    } catch (e) {
      showSnackBar('Error checking connection: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off,
                size: 100,
                color: Colors.grey,
              ),
              const SizedBox(height: 20),
              semiBoldDynamic('No Internet Connection', textSize: 20.sp),
              const SizedBox(height: 10),
              regularDynamic(
                  'Please check your internet connection and try again.',
                  textAlign: TextAlign.center,
                  textSize: 15.sp),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _retryConnection,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 3),
                      )
                    : mediumDynamic('Retry', textSize: 16.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
