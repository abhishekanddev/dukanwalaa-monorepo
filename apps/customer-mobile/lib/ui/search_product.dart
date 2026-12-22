import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/cart.dart';
import 'package:dukannwalaa/common/widgets/product.dart';
import 'package:dukannwalaa/common/widgets/text_fields.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/controller/search_product.dart';
import 'package:dukannwalaa/model/product.dart'; // Importing the Product model
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart'; // Importing the pagination library
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:url_launcher/url_launcher.dart'; // Importing url_launcher

class SearchProduct extends GetView<SearchProductController> {
  const SearchProduct({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: MyColor.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                        width: deviceWidth() * .12,
                        child:
                            Center(child: backArrowButton(color: MyColor.black))),
                    Expanded(
                      child: searchTextFieldNew(
                        isLoading: controller.isLoading,
                          debounceDuration: const Duration(seconds: 1),
                          margin: EdgeInsets.only(right: 5.w),
                          textController: controller.searchTextController.value,
                          onChange: (e) {
                            String trimmedInput = e.trim();
                            if (trimmedInput != controller.lastSearchQuery && trimmedInput.length > 2) {
                              controller.lastSearchQuery = trimmedInput; // Update the last search query.
                              controller.onSearch();
                            }
                          },
                          onSubmit: (e) {
                            if (e.toString().trim().length < 3) {
                              controller.onSearch();
        
                            }
                          }),
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                Obx(
                  () => Expanded(
                    child: Visibility(
                      visible: controller.searchTextController.value.text.isNotEmpty,
                      child: PagedGridView<int, Product>(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(bottom: 12.h),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // Fixed number of columns
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: .9,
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
                          noItemsFoundIndicatorBuilder: (context) {
                            final query = controller.searchTextController.value.text;
        
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Illustration or Icon
                                Icon(
                                  Icons.search_off,
                                  size: 20.w,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 20),
        
                                // Friendly Header Message
                                boldDynamic(
                                  "Oops! No Results Found for '$query'.",
                                  textColor: MyColor.grey46,
                                  textSize: 16.sp,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),
        
                                // Subtext Suggestions
                                regularDynamic(
                                  "Try the following:\n- Check your spelling.\n- Use a different keyword.\n- Explore categories.",
                                 textSize: 15.sp,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
        
                                // Share on WhatsApp Button
                                ElevatedButton.icon(
                                  onPressed: () {
                                    final whatsappUrl =
                                        "https://wa.me/+918318627817?text=I%20couldn't%20find%20any%20products%20for%20the%20query:%20$query";
                                    launchUrl(Uri.parse(whatsappUrl));
                                  },
                                  icon: const FaIcon(FontAwesomeIcons.whatsapp,
                                      color: Colors.white),
                                  label: regular16('Share on WhatsApp',
                                      textColor: Colors.white),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal,
                                    padding:  EdgeInsets.symmetric(
                                        horizontal: 5.w, vertical: 3.w),
                                  ),
                                ),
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
            cartCard(onResume: () => controller.update()),
          ],
        ),
      ),
    );
  }
}
