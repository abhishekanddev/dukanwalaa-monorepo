import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/buttons.dart';
import 'package:vendor/common/widgets/product.dart';
import 'package:vendor/common/widgets/text_fields.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/controller/search_product.dart';
import 'package:vendor/model/product.dart';
import 'package:vendor/utils/utility.dart';

class SearchProduct extends GetView<SearchProductController> {
  const SearchProduct({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColor.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                SizedBox(
                  height: 2.h,
                ),
                Row(
                  children: [
                    SizedBox(
                        width: deviceWidth() * .12,
                        child: Center(
                            child: backArrowButton(color: MyColor.black))),
                    Expanded(
                      child: searchTextField(
                          margin: EdgeInsets.only(right: 5.w),
                          textController: controller.searchTextController,
                          onSubmit: (e) {
                            if (e.toString().isNotEmpty) {
                              controller.onSearch();
                            }
                          }),
                    ),
                    InkWell(
                      onTap: () => {
                        if (controller.searchTextController.text.isNotEmpty)
                          controller.onSearch()
                      },
                      child: Container(
                        height: 5.h,
                        margin: EdgeInsets.only(right: 5.w),
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                            color: MyColor.green3C,
                            borderRadius: BorderRadius.circular(2.w)),
                        child: Center(
                          child: mediumDynamic('Search',
                              textSize: 15.sp, textColor: MyColor.white),
                        ),
                      ),
                    )
                  ],
                ),
                Obx(
                  () => Visibility(
                    visible: controller.isDataVisible.value,
                    child: Expanded(
                      child: PagedListView<int, Product>(
                        padding: EdgeInsets.only(bottom: 10.h),
                        pagingController: controller.pagingController,
                        builderDelegate: PagedChildBuilderDelegate<Product>(
                          itemBuilder: (context, item, index) => productRow(
                              item,
                              controller.toggleProductStatus,
                              controller.handleProductMenuSelection,
                              editProduct: controller.onEditProduct,
                              updateProductCategory:
                                  controller.updateProductCategory),
                          firstPageErrorIndicatorBuilder: (context) =>
                              const Center(
                                  child: Text('Error loading products')),
                          noItemsFoundIndicatorBuilder: (context) {
                            final query = controller.searchTextController.text;

                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Illustration or Icon
                                Icon(
                                  Icons.search_off,
                                  size: 80,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 20),

                                // Friendly Header Message
                                boldDynamic(
                                  "Oops! No Results Found for '$query'.",
                                  textColor: MyColor.grey46,
                                  textSize: 18.sp,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),

                                // Subtext Suggestions
                                Text(
                                  "Try the following:\n- Check your spelling.\n- Use a different keyword.\n- Explore categories.",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),

                                const SizedBox(height: 20),

                                // Optional Divider for Aesthetic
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
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
