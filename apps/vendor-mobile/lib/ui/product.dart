import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/buttons.dart';
import 'package:vendor/common/widgets/category.dart';
import 'package:vendor/common/widgets/product.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/controller/product.dart';
import 'package:vendor/model/product.dart' as p;
import 'package:vendor/routes/routes.dart';
import 'package:vendor/services/product.dart';
import 'package:vendor/utils/alert_box.dart';
import 'package:vendor/utils/strings.dart';

class Product extends GetView<ProductController> {
  const Product({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: MyColor.white,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            controller.fabText.value == Strings.addProduct
                ? Get.toNamed(Routes.addProduct)?.then((value) => {
                      if (value == true) {controller.pagingController.refresh()}
                    })
                : controller.fabText.value == Strings.addCategory
                    ? Get.toNamed(Routes.addCategory)?.then((value) => {
                          if (value == true)
                            {controller.getCategories(isForced: true)}
                        })
                    : Get.toNamed(Routes.addDashboardProduct)?.then((value) => {
                          if (value == true)
                            {controller.getDashboardItems(isForced: true)}
                        });
          },
          label: Obx(
            () => semiBoldDynamic(controller.fabText.value,
                textSize: 15.sp,
                textColor: MyColor.greenED,
                textAlign: TextAlign.center),
          ),
          backgroundColor: MyColor.green3C,
          // Customize color
          elevation: 4,
          // Customize shadow

          extendedPadding: EdgeInsets.symmetric(
              horizontal: 3.w, vertical: 0), // Adjust text size
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        appBar: AppBar(
            actions: [
              IconButton(
                  onPressed: () => Get.toNamed(Routes.searchProduct),
                  icon: Icon(
                    Icons.search,
                    size: 7.w,
                  ))
            ],
            backgroundColor: MyColor.greenED,
            title: mediumDynamic('Products'),
            bottom: TabBar(
              controller: controller.tabController,
              tabs: [
                Tab(child: mediumDynamic('All Product', textSize: 16.sp)),
                Tab(child: mediumDynamic('Category', textSize: 16.sp)),
                Tab(child: mediumDynamic('Dashboard', textSize: 16.sp)),
              ],
              // Tabs defined above
              indicatorColor: MyColor.green3C, // Custom indicator color
            )),
        body: TabBarView(
          controller: controller.tabController,
          children: [
            Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async =>
                        controller.pagingController.refresh(),
                    child: PagedListView(
                        padding: EdgeInsets.only(bottom: 10.h),
                        shrinkWrap: true,
                        pagingController: controller.pagingController,
                        builderDelegate: PagedChildBuilderDelegate<p.Product>(
                          itemBuilder: (context, item, index) => productRow(
                              item,
                              controller.toggleProductStatus,
                              controller.handleProductMenuSelection,
                              editProduct: controller.onEditProduct,
                              updateProductCategory:
                                  controller.updateProductCategory),
                          firstPageErrorIndicatorBuilder: (context) =>
                              const Center(
                            child: Text('Error loading products'),
                          ),
                          noItemsFoundIndicatorBuilder: (context) =>
                              const Center(
                            child: Text('No products found'),
                          ),
                          firstPageProgressIndicatorBuilder: (context) =>
                              loadingScreen(height: 40.h),
                          newPageProgressIndicatorBuilder: (context) =>
                              loadingScreen(height: 40.h),
                        )),
                  ),
                ),
              ],
            ),
            _categories(),
            _dashboardProduct()
          ],
        ),
      ),
    );
  }

  Widget _categories() {
    return Obx(
      () => controller.isCategoryLoading.value
          ? loadingScreen(height: 40.h)
          : controller.categories.categories?.isEmpty ?? true
              ? Center(
                  child: regularDynamic('No Category Found', textSize: 16.sp),
                )
              : RefreshIndicator(
                  onRefresh: () async =>
                      controller.getCategories(isForced: true),
                  child: ListView.builder(
                    padding: EdgeInsets.only(top: 2.h, bottom: 10.h),
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: controller.categories.categories?.length ?? 0,
                    itemBuilder: (context, index) => categoryRow(
                        controller.categories.categories![index],
                        controller.toggleCategoryStatus,
                        controller.handleCategoryMenuSelection,
                        controller.onEditCategory),
                  ),
                ),
    );
  }

  Widget _dashboardProduct() {
    return Obx(() => controller.isDashboardProductsLoading.value
        ? loadingScreen(height: 40.h)
        : controller.dashboardProducts.isEmpty
            ? Center(
                child: InkWell(
                  onTap: () {
                    Get.toNamed(Routes.addDashboardProduct)?.then((value) => {
                          if (value == true)
                            {controller.getDashboardItems(isForced: true)}
                        });
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      regularDynamic(
                          'No Dashboard Items\nClick here to create One',
                          textAlign: TextAlign.center,
                          textSize: 16.sp),
                      SizedBox(height: 10.h),
                      flatButton(
                          width: 30.w,
                          'Refresh',
                          fontSize: 15.sp,
                          bgColor: MyColor.white,
                          textColor: MyColor.black,
                          borderRadius: 2.w,
                          borderColor: MyColor.grey7D, () {
                        controller.getDashboardItems(isForced: true);
                      })
                    ],
                  ),
                ),
              )
            : RefreshIndicator(
                onRefresh: () async =>
                    controller.getDashboardItems(isForced: true),
                child: ListView.builder(
                  padding: EdgeInsets.only(bottom: 10.h),
                  shrinkWrap: true,
                  // physics: const BouncingScrollPhysics(),
                  itemCount: controller.dashboardProducts.length,
                  itemBuilder: (context, index1) => Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 100.w,
                          height: 5.h,
                          color: MyColor.blueFF,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              boldDynamic(
                                  controller.dashboardProducts[index1].title,
                                  textSize: 17.sp,
                                  textColor: MyColor.blue5B),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () {
                                      Get.toNamed(Routes.addDashboardProduct,
                                              arguments: controller
                                                  .dashboardProducts[index1])
                                          ?.then(
                                        (value) => {
                                          if (value == true)
                                            {
                                              controller.getDashboardItems(
                                                  isForced: true)
                                            }
                                        },
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () async {
                                      alertBoxConfirmation(
                                          title: 'Delete Dashboard',
                                          middleText: 'Are you sure?',
                                          yes: () async {
                                            var res = await ProductService
                                                .deleteDashboardProduct(
                                                    controller
                                                            .dashboardProducts[
                                                                index1]
                                                            .id ??
                                                        '');
                                            if (res) {
                                              controller.dashboardProducts
                                                  .removeAt(index1);
                                              controller.dashboardProducts
                                                  .refresh();
                                            }
                                          });
                                    },
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(top: 2.h),
                          child: ListView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: controller.dashboardProducts[index1]
                                    .products?.length ??
                                0,
                            itemBuilder: (context, index2) => productRow(
                                controller.dashboardProducts[index1]
                                    .products![index2],
                                null,
                                null),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ));
  }
}
