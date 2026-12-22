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
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class Dashboard extends GetView<DashboardController> {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColor.white,
      appBar: AppBar(
        backgroundColor: MyColor.greenED,
        shadowColor: MyColor.white,
        surfaceTintColor: MyColor.green5A,
        leadingWidth: 20.w,
        leading: Container(
          margin: EdgeInsets.only(left: 2.w),
          child: loadSvgAsset(
              fileName: 'app_logo_o_green',
              height: 7.w,
              width: 7.w,
              subFolder: 'logo'),
        ),
        actions: [
          Obx(() => Visibility(
                visible: controller.showSearchIcon.value,
                child: InkWell(
                  onTap: () {
                    Get.toNamed(Routes.searchProduct)?.then(
                      (value) => CartService.updateCartCard(),
                    );
                  },
                  child: Container(
                      margin: EdgeInsets.only(right: 3.w),
                      child: Icon(
                        Icons.search_rounded,
                        color: MyColor.black,
                        size: 7.w,
                      )),
                ),
              )),
          InkWell(
            onTap: () {
              Get.toNamed(Routes.account);
            },
            child: Container(
                margin: EdgeInsets.only(right: 3.w),
                child: loadSvgAsset(
                    fileName: 'ic_user_2', width: 6.w, height: 6.w)),
          )
        ],
        title: GetBuilder<DashboardController>(builder: (context) {
          return mediumDynamic(
              'Delivery to -\n${UserConstant.customer.addressList?[0].city ?? ''}',
              textAlign: TextAlign.start,
              textSize: 16.sp);
        }),
        elevation: 1,
        bottom: vendorCard(controller, bottomBarHeight: 16.w),
      ),
      body: GetBuilder<DashboardController>(builder: (controller) {
        if (controller.isLoading) {
          return loadingScreen();
        } else if (controller.vendors.isEmpty &&
            (UserConstant.customer.addressList?.isEmpty ?? true)) {
          return noAddressFound();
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
                        SliverToBoxAdapter(child: _carousel()),
                        SliverToBoxAdapter(child: _categories()),
                        SliverToBoxAdapter(child: dashboardItems()),
                        SliverToBoxAdapter(
                            child: Visibility(
                          visible: controller
                                  .pagingController.itemList?.isNotEmpty ??
                              false,
                          child: Container(
                              margin: EdgeInsets.only(bottom: 2.h, left: 3.w),
                              color: MyColor.white,
                              child: Row(
                                children: [
                                  boldDynamic('All Products',
                                      textSize: 16.sp,
                                      textColor: MyColor.black1B),
                                ],
                              )),
                        )),
                        allProductList(),
                        SliverToBoxAdapter(child: SizedBox(height: 10.h)),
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

  Widget _searchBox() {
    return InkWell(
      onTap: () => Get.toNamed(Routes.searchProduct)?.then(
        (value) => CartService.updateCartCard(),
      ),
      child: Container(
          margin: EdgeInsets.only(top: 4.w),
          child: searchTextField(enable: false)),
    );
  }

  Widget _carousel() {
    return GetBuilder<DashboardController>(builder: (context) {
      return Container(
        // height: 27.h,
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
