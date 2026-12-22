import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/cart.dart';
import 'package:dukannwalaa/common/widgets/category.dart';
import 'package:dukannwalaa/common/widgets/dashboard.dart';
import 'package:dukannwalaa/common/widgets/dashboard_page_slider.dart';
import 'package:dukannwalaa/common/widgets/product.dart';
import 'package:dukannwalaa/common/widgets/text_fields.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/dashboard.dart';
import 'package:dukannwalaa/model/product.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/services/cart.dart';
import 'package:dukannwalaa/services/unified_session_service.dart';
import 'package:dukannwalaa/ui/seller_studio_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class Dashboard extends GetView<DashboardController> {
  const Dashboard({super.key});

  Future<void> _handleModeSwitch() async {
    final session = UnifiedSessionService.to;
    if (!session.isLoggedIn) {
      Get.toNamed(Routes.login);
      showSnackBar('Sign in with your Gmail or mobile to open Seller Studio');
      return;
    }
    if (session.hasStore.value) {
      final ok = await session.switchToSellerMode();
      if (!ok) showSnackBar('Could not switch to Seller Studio');
      return;
    }
    _showCreateStoreSheet(session);
  }

  void _showCreateStoreSheet(UnifiedSessionService session) {
    final nameCtrl = TextEditingController();
    final addrCtrl = TextEditingController(
        text: 'Kachhauna, Balamau, Hardoi, Uttar Pradesh');
    final pinCtrl = TextEditingController(text: '241126');
    bool saving = false;

    Get.bottomSheet(
      StatefulBuilder(builder: (context, setModalState) {
        return Container(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Launch Your Store on Dukanwalaa',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'Manage products, orders, and deliveries from the same app.',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Shop / Business Name *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: addrCtrl,
                decoration: const InputDecoration(
                  labelText: 'Store Address *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: pinCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Pincode *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF065F46),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) {
                            showSnackBar('Enter shop name');
                            return;
                          }
                          setModalState(() => saving = true);
                          final ok = await session.createUnifiedStore(
                            businessName: nameCtrl.text.trim(),
                            businessAddress: addrCtrl.text.trim(),
                            pincode:
                                int.tryParse(pinCtrl.text.trim()) ?? 241126,
                          );
                          if (ok) {
                            Get.back();
                            showSnackBar('Store live in Seller Studio!');
                          } else {
                            setModalState(() => saving = false);
                            showSnackBar('Failed to create store');
                          }
                        },
                  child: Text(saving ? 'Creating...' : 'Open Seller Studio →'),
                ),
              ),
            ],
          ),
        );
      }),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = UnifiedSessionService.to;
    return Obx(() {
      if (session.isSellerMode.value) {
        return const Scaffold(
          backgroundColor: Color(0xFFF8FAFC),
          body: SellerStudioView(),
        );
      }
      return _buildBuyerScaffold(context, session);
    });
  }

  Widget _buildBuyerScaffold(
      BuildContext context, UnifiedSessionService session) {
    final cityText = (UserConstant.customer.addressList?.isNotEmpty ?? false)
        ? '${UserConstant.customer.addressList![0].city ?? 'Kachhauna'}, ${UserConstant.customer.addressList![0].postalCode ?? '241126'}'
        : 'Kachhauna, Balamau • 241126';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0.5,
        titleSpacing: 14,
        title: InkWell(
          onTap: () => controller.openSelectAddressBottomSheet(),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF065F46),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.location_on_rounded,
                    color: Colors.white, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            cityText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            size: 18, color: Color(0xFF475569)),
                      ],
                    ),
                    const Text(
                      'Local Bazaar • 25–45 mins delivery',
                      style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: _handleModeSwitch,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.storefront_rounded,
                        size: 15, color: Color(0xFF065F46)),
                    const SizedBox(width: 4),
                    Obx(() => Text(
                          session.hasStore.value ? 'Seller' : 'Sell',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF065F46),
                          ),
                        )),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              if (session.isLoggedIn) {
                Get.toNamed(Routes.account);
              } else {
                Get.toNamed(Routes.login);
              }
            },
            icon: const Icon(Icons.account_circle_outlined,
                color: Color(0xFF0F172A), size: 26),
          ),
        ],
      ),
      body: GetBuilder<DashboardController>(builder: (controller) {
        if (controller.isLoading && controller.vendors.isEmpty) {
          return loadingScreen();
        } else if (controller.vendors.isEmpty) {
          return noVendorAtThisLocation(editAddress: () {
            controller.editAddress();
          });
        } else {
          return SafeArea(
            child: Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollNotification) {
                    controller.handleScroll(scrollNotification);
                    return true;
                  },
                  child: RefreshIndicator(
                    onRefresh: () => controller.refreshData(),
                    child: CustomScrollView(
                      controller: controller.scrollController,
                      slivers: [
                        SliverToBoxAdapter(child: _searchBox()),
                        SliverToBoxAdapter(child: _localShopsStrip(session)),
                        SliverToBoxAdapter(child: _carousel()),
                        SliverToBoxAdapter(child: _categories()),
                        SliverToBoxAdapter(child: dashboardItems()),
                        SliverToBoxAdapter(
                          child: Visibility(
                            visible: controller
                                    .pagingController.itemList?.isNotEmpty ??
                                false,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  boldDynamic(
                                      '${UserConstant.currentVendor.businessName ?? "Store"} Catalog',
                                      textSize: 16.sp,
                                      textColor: MyColor.black1B),
                                  Text(
                                    'PIN ${UserConstant.currentVendor.businessPinCode ?? 241126}',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF64748B),
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        allProductList(),
                        SliverToBoxAdapter(child: SizedBox(height: 12.h)),
                      ],
                    ),
                  ),
                ),
                cartCard()
              ],
            ),
          );
        }
      }),
    );
  }

  Widget _localShopsStrip(UnifiedSessionService session) {
    final cards = session.nearbyStoreCards;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Local Shops Nearby (${controller.vendors.length})',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A)),
              ),
              const Text(
                'Tap store to switch',
                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 114,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: controller.vendors.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, idx) {
              final v = controller.vendors[idx];
              final isSelected = UserConstant.currentVendor.id == v.id;
              final meta = idx < cards.length ? cards[idx] : null;
              final pCount = meta?['productCount'] ?? '';
              final dist = meta?['distanceKm'] ?? '';
              final isOpen = v.isStoreOpen ?? true;
              return InkWell(
                onTap: () => controller.changeVendor(v),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 215,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF065F46) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF065F46)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withOpacity(0.18)
                                  : const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(Icons.store_rounded,
                                size: 18,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF065F46)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              v.businessName ?? 'Shop',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        v.businessAddress ?? 'Kachhauna, Hardoi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSelected
                              ? Colors.white.withOpacity(0.8)
                              : const Color(0xFF64748B),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${dist != '' ? "$dist km • " : ""}${pCount != '' ? "$pCount items" : ""}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? const Color(0xFFA7F3D0)
                                  : const Color(0xFF047857),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isOpen
                                  ? (isSelected
                                      ? Colors.white.withOpacity(0.2)
                                      : const Color(0xFFDCFCE7))
                                  : Colors.red.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isOpen ? 'OPEN' : 'PAUSED',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: isOpen
                                    ? (isSelected
                                        ? Colors.white
                                        : const Color(0xFF15803D))
                                    : Colors.red.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _searchBox() {
    return InkWell(
      onTap: () => Get.toNamed(Routes.searchProduct)?.then(
        (value) => CartService.updateCartCard(),
      ),
      child: Container(
          margin: const EdgeInsets.only(top: 12),
          child: searchTextField(enable: false)),
    );
  }

  Widget _carousel() {
    return GetBuilder<DashboardController>(builder: (context) {
      return Container(
        margin: EdgeInsets.symmetric(vertical: 2.w),
        child: DashboardPageSlider(
          items: controller.banners,
        ),
      );
    });
  }

  Widget _categories() {
    return Visibility(
      visible: controller.categories.categories?.isNotEmpty ?? false,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 2.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              fit: FlexFit.loose,
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.categories.categories?.length ?? 0,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4, childAspectRatio: .8),
                itemBuilder: (context, index) =>
                    category(controller.categories.categories![index]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardItems() {
    return Visibility(
      visible: controller.dashboardProducts.isNotEmpty,
      child: Container(
        color: MyColor.blueEC,
        child: GetBuilder<DashboardController>(builder: (controller) {
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.dashboardProducts.length,
            itemBuilder: (context, index1) => Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  boldDynamic(controller.dashboardProducts[index1].title,
                      textSize: 16.sp, textColor: MyColor.black),
                  Container(
                    margin: EdgeInsets.only(top: 2.h),
                    height: 26.h,
                    child: ListView.builder(
                      shrinkWrap: true,
                      scrollDirection: Axis.horizontal,
                      itemCount: controller
                              .dashboardProducts[index1].products?.length ??
                          0,
                      itemBuilder: (context, index2) =>
                          dashboardItemProductView(
                              controller
                                  .dashboardProducts[index1].products![index2],
                              (qty, action) => controller.upsertCartItem(
                                  qty,
                                  controller.dashboardProducts[index1]
                                      .products![index2],
                                  action: action)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget allProductList() {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      sliver: PagedSliverGrid<int, Product>(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.8,
        ),
        pagingController: controller.pagingController,
        builderDelegate: PagedChildBuilderDelegate<Product>(
          itemBuilder: (context, item, index) => dashboardItemProductView(
            item,
            (qty, action) =>
                controller.upsertCartItem(qty, item, action: action),
          ),
          firstPageErrorIndicatorBuilder: (context) => Center(
            child: regularDynamic('Error loading products'),
          ),
          noItemsFoundIndicatorBuilder: (context) => Center(
            child: noProductFound(),
          ),
          firstPageProgressIndicatorBuilder: (context) =>
              loadingScreen(height: 40.h),
          newPageProgressIndicatorBuilder: (context) =>
              loadingScreen(height: 40.h),
        ),
      ),
    );
  }
}
