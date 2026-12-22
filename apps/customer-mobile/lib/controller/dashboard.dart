import 'package:carousel_slider/carousel_controller.dart';
import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/banner.dart' as banner;
import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/model/categories.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/model/dashboard_items.dart';
import 'package:dukannwalaa/model/paging_response.dart';
import 'package:dukannwalaa/model/product.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/repository/cart_repository.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/admob.dart';
import 'package:dukannwalaa/services/app_links_service.dart';
import 'package:dukannwalaa/services/cart.dart';
import 'package:dukannwalaa/services/dashboard.dart';
import 'package:dukannwalaa/services/product.dart';
import 'package:dukannwalaa/services/unified_session_service.dart';
import 'package:dukannwalaa/services/vendor.dart';
import 'package:dukannwalaa/ui/select_address.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class DashboardController extends GetxController {
  var cartRepository = CartRepository();
  late RxList<Vendor> vendors = <Vendor>[].obs;
  final scrollController = ScrollController();
  final vendorScrollController = ScrollController();
  RxBool showSearchIcon = false.obs;
  final double searchBoxHeight = 10.h;
  NativeAd? nativeAd;
  bool isAdLoaded = false;

  var isLoading = false;

  List<DashboardProduct> dashboardProducts = [];
  List<banner.Banner> banners = [];
  int currentBannerIndex = 0;
  final CarouselSliderController carouselController =
      CarouselSliderController();
  Categories categories =
      Categories(categories: []); // Initialize with empty categories
  DashboardProduct? dashboardItems; // Make nullable instead of late

  static const _pageSize = 10; // Number of items per page
  final PagingController<int, Product> _pagingController =
      PagingController(firstPageKey: 1);

  PagingController<int, Product> get pagingController => _pagingController;

  @override
  void onInit() async {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await loadCustomerData();
      //Validate and implement deeplink
      AppLinksService().openDeepLink(vendors);
    });

    _pagingController.addPageRequestListener((pageKey) {
      _fetchPage(pageKey);
    });
  }

  // Method to fetch the next page of products
  Future<void> _fetchPage(int pageKey) async {
    try {
      final PagingData response = await ProductService.searchProducts(
          page: pageKey, pageSize: _pageSize);

      final hasNextPage =
          response.metadata.hasNextPage; // Check if there are more items
      if (hasNextPage) {
        final nextPageKey = pageKey + 1;
        _pagingController.appendPage(response.data, nextPageKey);
      } else {
        _pagingController.appendLastPage(response.data);
      }
      update();
    } catch (error) {
      _pagingController.error = error;
    }
  }

  Future<void> getCategories() async {
    try {
      var result = await DashboardService.getCategories();
      categories = result;
      update();
    } catch (e) {
      kPrint('Error loading categories: $e');
    }
  }

  Future<void> getDashboardItems() async {
    try {
      dashboardProducts = await DashboardService.getDashboardProducts();
      kPrint(dashboardProducts.length);
    } catch (e) {
      kPrint('Error loading dashboard items: $e');
    }
  }

  Future<void> getBanners({forceRefresh}) async {
    try {
      banners = await DashboardService.getBanners(forceRefresh: forceRefresh);
    } catch (e) {
      kPrint('Error loading dashboard items: $e');
    }
  }

  Future<void> refreshData() async {
    try {
      isLoading = true;
      update();
      await DashboardService.clearCache();
      loadData(forceRefresh: true);
    } catch (e) {
      kPrint('Error refreshing data: $e');
    }
  }

  Future<void> upsertCartItem(int qty, Product product,
      {String action = StringConstant.cartUpdate}) async {
    try {
      Cart cart = Cart(
          id: product.id,
          vendorId: UserConstant.currentVendor.id,
          cartItem: product,
          quantity: qty,
          gst: product.taxRate,
          price: double.parse(product.price ?? '0'),
          discountPrice: double.parse(product.discountPrice ?? '0'));

      if (action == StringConstant.cartInsert) {
        await cartRepository.insertCartItem(cart);
      } else if (action == StringConstant.cartUpdate) {
        await cartRepository.updateCartItem(cart);
      } else if (action == StringConstant.cartDelete) {
        await cartRepository.deleteCartItem(cart);
      }

      CartService.updateCartCard();
      update();
    } catch (e) {
      kPrint('Error in upsertCartItem: $e');
      showSnackBar('Failed to update cart');
    }
  }

  Future<void> loadCustomerData() async {
    try {
      await UnifiedSessionService.to.syncUnifiedAccount();
      if (UserConstant.customer.addressList?.isNotEmpty ?? false) {
        if (UserConstant.customer.addressList![0].latitude == null ||
            UserConstant.customer.addressList![0].longitude == null) {
          await loadVendors(lat: 27.1667, lng: 80.3500);
        } else {
          await loadVendors(
            lat: UserConstant.customer.addressList![0].latitude!,
            lng: UserConstant.customer.addressList![0].longitude!,
          );
          await loadAd();
          update();
        }
      } else {
        await loadVendors(lat: 27.1667, lng: 80.3500);
      }
    } catch (e) {
      kPrint('Error in loadCustomerData: $e');
      showSnackBar('Failed to load customer data');
    }
  }

  openSelectAddressBottomSheet() {
    Get.bottomSheet(const SelectAddress(),
            backgroundColor: MyColor.transparent,
            isScrollControlled: true,
            enableDrag: false,
            isDismissible: false)
        .then(
      (value) async => {
        if (value != null && value is Address)
          {
            Get.back(),
            UserConstant.customer.addressList ??= [value],
            loadVendors(),
            update()
          }
      },
    );
  }

  Future<void> loadVendors({double lat = 27.1667, double lng = 80.3500}) async {
    isLoading = true;
    update();
    final hasAddr = UserConstant.customer.addressList?.isNotEmpty ?? false;
    final queryLat = hasAddr && UserConstant.customer.addressList![0].latitude != null
        ? UserConstant.customer.addressList![0].latitude!
        : lat;
    final queryLng = hasAddr && UserConstant.customer.addressList![0].longitude != null
        ? UserConstant.customer.addressList![0].longitude!
        : lng;

    var loaded = await UnifiedSessionService.to.fetchPublicNearbyStores(
      lat: queryLat,
      lng: queryLng,
    );
    if (loaded.isEmpty && UnifiedSessionService.to.isLoggedIn) {
      loaded = await VendorService().loadNearbyVendors(queryLat, queryLng);
    }
    vendors.value = loaded;
    if (vendors.isNotEmpty) {
      UserConstant.localVendors = vendors;
      if (UserConstant.currentVendor.id?.isNotEmpty ?? false) {
        try {
          Vendor currentVendor = vendors.firstWhere(
              (element) => element.id == UserConstant.currentVendor.id);
          await changeVendor(currentVendor);
          return;
        } catch (e) {
          await changeVendor(vendors[0]);
          return;
        }
      }
      await changeVendor(vendors[0]);
    }
    isLoading = false;
    update();
  }

  changeVendor(Vendor vendor) async {
    isLoading = true;
    update();
    UserConstant.currentVendor = vendor;
    vendors.refresh();
    CacheManager().writeVendor(vendor);
    await loadData();
    if (vendorScrollController.hasClients) {
      vendorScrollController.animateTo(0,
          duration: const Duration(milliseconds: 500), curve: Curves.easeIn);
    }
  }

  loadData({forceRefresh = false}) async {
    _pagingController.refresh();
    CartService.updateCartCard();
    await getCategories();
    await getDashboardItems();
    await getBanners(forceRefresh: forceRefresh);
    isLoading = false;
    update();
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  void editAddress() {
    Get.toNamed(Routes.editAccount)?.then(
      (value) async {
        if (value != null && value is Address) {
          UserConstant.customer.addressList = [value];
          CacheManager().writeUser(UserConstant.customer);
          await loadVendors();
        }
      },
    );
  }

  void handleScroll(ScrollNotification scrollNotification) {
    if (scrollNotification is ScrollUpdateNotification) {
      if (scrollController.offset > searchBoxHeight) {
        showSearchIcon.value = true;
      } else {
        showSearchIcon.value = false;
      }
    }
  }

  Future<void> handleClickOnBanner(banner.Banner banner) async {
    switch (banner.actionType) {
      case 'VENDOR':
        try {
          Vendor? vendor =
              vendors.firstWhere((element) => element.id == banner.actionValue);
          changeVendor(vendor);
        } catch (e) {
          kPrint(e);
        }
        break;
      case 'IMAGE':
        //Open Image

        break;

      case 'CATEGORY':
        try {
          Get.toNamed(Routes.category, arguments: {'id': banner.actionValue});
        } catch (e) {
          kPrint(e);
        }
      case 'PRODUCT':
        try {
          Product product = await ProductService.getProductFromId(
              pid: banner.actionValue ?? "");
          Get.toNamed(Routes.product, arguments: product);
        } catch (e) {
          kPrint(e);
        }
        break;
      default:
        break;
    }
  }

  void updateCurrentBannerIndex(int index) {
    currentBannerIndex = index;
    update();
  }

  loadAd() async {
    nativeAd = await AdmobService.nativeAdDashboardBanner(onAdLoaded: (ad) {
      isAdLoaded = true;
      update();
    }, onAdFailedToLoad: (ad, error) {
      isAdLoaded = false;
      update();
    });
  }
}
