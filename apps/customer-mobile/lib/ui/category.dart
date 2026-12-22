import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/cart.dart';
import 'package:dukannwalaa/common/widgets/product.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/category.dart';
import 'package:dukannwalaa/model/product.dart'; // Importing the Product model
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart'; // Importing the pagination library

class CategoryScreen extends GetView<CategoryController> {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoryController>(builder: (controller) {
      return Scaffold(
        backgroundColor: MyColor.white,
        appBar: appBar(
          backArrow: true,
          controller.pageTitle,
        ),
        body: Stack(
          children: [
            Column(
              children: [
                SizedBox(
                  height: 1.h,
                ),
                Expanded(
                  child: PagedGridView<int, Product>(
                    padding: EdgeInsets.only(bottom: 15.h),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // Fixed number of columns
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.9,
                    ),
                    pagingController: controller.pagingController,
                    builderDelegate: PagedChildBuilderDelegate<Product>(
                      itemBuilder: (context, item, index) => dashboardItemProductView(
                        item,
                        (qty, action) => controller.upsertCartItem(qty, item,
                            action: action),
                      ),
                      firstPageErrorIndicatorBuilder: (context) =>
                          const Center(child: Text('Error loading products')),
                      noItemsFoundIndicatorBuilder: (context) =>
                          const Center(child: Text('No products found')),
                    ),
                  ),
                ),
              ],
            ),
            cartCard(onResume: () => controller.update()),
          ],
        ),
      );
    });
  }
}
