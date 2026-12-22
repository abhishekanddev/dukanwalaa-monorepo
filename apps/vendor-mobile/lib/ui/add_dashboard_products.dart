import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/buttons.dart';
import 'package:vendor/common/widgets/product.dart';
import 'package:vendor/common/widgets/text_fields.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/controller/add_dashboard_products.dart';
import 'package:vendor/model/product.dart';

class AddDashboardProduct extends GetView<AddDashboardProductController> {
  const AddDashboardProduct({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: appBar('Add Dashboard Products'),
      backgroundColor: MyColor.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              margin: EdgeInsets.all(5.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  mediumDynamic('Dashboard Information', textSize: 16.sp),
                  regularDynamic(
                      textSize: 14.sp,
                      textColor: MyColor.grey5C,
                      'Easily input essential details like name and select product to enhance user experience '),
                  SizedBox(height: 2.w),
                  _addDetailRow('Title*', controller.titleText,
                      keyboardType: TextInputType.name),
                  Obx(
                    () => Visibility(
                      visible: controller.selectedDashboardProduct.value
                              .products?.isNotEmpty ??
                          false,
                      child: SizedBox(
                        height: 6.h,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount: controller.selectedDashboardProduct
                                          .value.products?.length ??
                                      0,
                                  itemBuilder: (context, index) => Center(
                                        child: Container(
                                          width: 20.w,
                                          margin: EdgeInsets.symmetric(
                                              horizontal: 1.w),
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 1.w),
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(1.w),
                                              color: MyColor.blueFF,
                                              border: Border.all(
                                                  color: MyColor.blueD7,
                                                  width: 1.5)),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: regularDynamic(
                                                    controller
                                                        .selectedDashboardProduct
                                                        .value
                                                        .products?[index]
                                                        .name,
                                                    textSize: 14.sp),
                                              ),
                                              InkWell(
                                                  onTap: () => {
                                                        controller
                                                            .selectedDashboardProduct
                                                            .value
                                                            .products
                                                            ?.removeAt(index),
                                                        controller
                                                            .selectedDashboardProduct
                                                            .refresh()
                                                      },
                                                  child: Icon(Icons.close,
                                                      size: 5.w))
                                            ],
                                          ),
                                        ),
                                      )),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 2.w),
                  searchTextFieldNew(
                      searchHint: 'Search products...',
                      debounceDuration: const Duration(seconds: 1),
                      textController: controller.searchText,
                      onSubmit: (e) {
                        controller.onSearch();
                      },
                      onChange: (e) {
                        controller.onSearch();
                      }),
                  _pagingView()
                ],
              ),
            ),
          ),
          Positioned(
              bottom: 1.h,
              left: 5.w,
              right: 5.w,
              child: Obx(
                () => Visibility(
                  visible: controller.selectedDashboardProduct.value.products
                              ?.isNotEmpty ==
                          true &&
                      controller.titleText.text.isNotEmpty,
                  child: flatButton(
                      'Submit', () => controller.createDashboardItem(),
                      fontSize: 17.sp,
                      bgColor: MyColor.green3E,
                      height: 6.h,
                      borderRadius: 2.w),
                ),
              ))
        ],
      ),
    );
  }

  Widget _addDetailRow(title, textController, {keyboardType, maxLines = 1}) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 2.w),
      child: textField(
          fontSize: 14.sp,
          maxLines: maxLines,
          textController: textController,
          onChange: (e) {
            controller.selectedDashboardProduct.value.title = e.toString();
            controller.selectedDashboardProduct.refresh();

          },
          labelText: title,
          keyboardType: keyboardType,
          textInputAction: TextInputAction.next),
    );
  }

  Widget _pagingView() {
    return Expanded(
      child: Obx(
        () => Visibility(
          visible: !controller.isLoading.value &&
              controller.searchText.text.isNotEmpty,
          child: PagedListView<int, Product>(
            padding: EdgeInsets.only(bottom: 10.h),
            pagingController: controller.pagingController,
            builderDelegate: PagedChildBuilderDelegate<Product>(
              itemBuilder: (context, item, index) => dashboardProductRow(
                  product: item,
                  dashboardProduct: controller.selectedDashboardProduct),
              firstPageErrorIndicatorBuilder: (context) =>
                  Center(child: regularDynamic('Error loading products')),
              noItemsFoundIndicatorBuilder: (context) {
                final query = controller.searchText.text;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 15.w,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 5.h),
                    mediumDynamic(
                      "Oops! No Results Found for '$query'.",
                      textColor: MyColor.grey42,
                      textSize: 16.sp,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 5.h),
                    Divider(
                        color: Colors.grey[300],
                        thickness: 1,
                        indent: 40,
                        endIndent: 40),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
