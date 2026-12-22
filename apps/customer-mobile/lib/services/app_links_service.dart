import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:dukannwalaa/common/constant/constant.dart';
import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/controller/dashboard.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/utility/controller.dart';
import 'package:dukannwalaa/utility/file_handler.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../routes/routes.dart';

class AppLinksService extends GetxService {
  late AppLinks _appLinks;
  Uri? _initialLink;

  Future<void> init() async {
    // Store initial link to handle after GetMaterialApp is initialized
    _initialLink = await getInitialLink();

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

  Future<Uri?> getInitialLink() async {
    try {
      // Initialize _appLinks only if it hasn't been initialized yet
      if (!_isInitialized()) {
        _appLinks = AppLinks();
      }
      return await _appLinks.getInitialLink();
    } catch (e) {
      kPrint('Error getting initial link: $e');
      return null;
    }
  }

  bool _isInitialized() {
    try {
      // Check if _appLinks is initialized
      return _appLinks != null;
    } catch (e) {
      return false;
    }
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
      // Check if there's a vendorId in the query parameters
      String? vendorId = uri.queryParameters['vendorId'];
      if (vendorId != null) {
        // Get the dashboard controller and check if vendors are loaded
        DashboardController dashboardController = getDashboardController();
        if (dashboardController.vendors.isNotEmpty) {
          // Find the vendor with the matching ID
          Vendor? vendor = dashboardController.vendors
              .firstWhereOrNull((element) => element.id == vendorId);
          if (vendor != null) {
            // Change to the selected vendor
            if (UserConstant.currentVendor.id != vendorId) {
              dashboardController.changeVendor(vendor);
            }
            dashboardController.changeVendor(vendor);
          }
        }
      }

      final pathSegments = uri.pathSegments;

      if (pathSegments.isEmpty) return;

      switch (pathSegments[0]) {
        case 'product':
          if (pathSegments.length > 1) {
            final productId = pathSegments[1];
            Get.toNamed(Routes.product, arguments: {'id': productId});
          }
          break;

        case 'category':
          if (pathSegments.length > 1) {
            final categoryId = pathSegments[1];
            Get.toNamed(Routes.category, arguments: {'id': categoryId});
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

        case 'banner':
          if (pathSegments.length > 1) {
            final bannerId = pathSegments[1];
            // Navigate to banner/promotion screen with the banner ID
            Get.toNamed(Routes.dashboard, arguments: {'bannerId': bannerId});
          }
          break;

        case 'search':
          // Handle search queries from the URL parameters
          final query = uri.queryParameters['query'];
          if (query != null) {
            Get.toNamed(Routes.searchProduct, arguments: {'query': query});
          }
          break;

        case 'url':
          final url = uri.queryParameters['url'];
          if (url != null) {
            launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);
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

  openDeepLink(List<Vendor> vendors) {
    if (Constant.deepLink == null) return;
    Uri? uri = Uri.tryParse(Constant.deepLink!);
    if (uri != null) {
      handleAppLink(uri);
      Constant.deepLink = null;
    }
  }
}
