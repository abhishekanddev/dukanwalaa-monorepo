import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:vendor/routes/routes.dart';
import 'package:vendor/utils/file_handler.dart';
import 'package:vendor/utils/utility.dart';
import 'package:get/get.dart';
import 'package:flutter/widgets.dart';

class AppLinksService extends GetxService {
  late AppLinks _appLinks;
  Uri? _initialLink;
  
  Future<void> init() async {
    _appLinks = AppLinks();

    // Store initial link to handle after GetMaterialApp is initialized
    _initialLink = await _appLinks.getInitialLink();

    // Handle app links while app is running
    _appLinks.uriLinkStream.listen(
      (uri) {
        // ignore: unnecessary_null_comparison
        if (uri != null) {
          handleAppLink(uri);
        }
      },
      onError: (err) {
        kPrint('Error handling app link: $err');
      },
    );
  }

  // Call this method after GetMaterialApp is initialized
  void handleInitialLink() {
    if (_initialLink != null) {
      handleAppLink(_initialLink!);
      _initialLink = null;
    }
  }

  void handleAppLink(Uri uri) {
    // Ensure navigation happens after GetMaterialApp is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pathSegments = uri.pathSegments;
      
      if (pathSegments.isEmpty) return;

      switch (pathSegments[0]) {
        case 'product':
          if (pathSegments.length > 1) {
            final productId = pathSegments[1];
            Get.toNamed(Routes.product, arguments: {'id': productId});
          }
          break;

        
        case 'order':
          if (pathSegments.length > 1) {
            final orderId = pathSegments[1];
            // Replace current order detail screen with new one to ensure fresh data
            if (Get.currentRoute == Routes.orderDetail) {
              Get.offNamed(Routes.orderDetail, arguments: {'id': orderId});
            } else {
              Get.toNamed(Routes.orderDetail, arguments: {'id': orderId});
            }
          }
          break;



          case 'file':
          // Handle search queries from the URL parameters
          final query = uri.queryParameters['query'];
          if (query != null || query!.isNotEmpty) {
            FileHandler.openFile(File(query));
          }
          break;
      }
    });
  }
}
