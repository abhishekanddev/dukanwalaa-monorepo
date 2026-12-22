import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/order.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/order.dart';
import 'package:dukannwalaa/model/order.dart' as o;
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class Order extends GetView<OrderController> {
  const Order({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColor.blueEC,
      appBar: appBar('Your orders', centerTitle: false),
      body: SafeArea(
        child: RefreshIndicator(
            onRefresh: () async {
              controller.pagingOrderController.refresh();
            },
            child: Column(
              children: [
                SingleChildScrollView(
                    child: Obx(() =>
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          Padding(
                            padding: EdgeInsets.all(2.w),
                            child: Column(children: [
                              // Horizontal Scrollable Chips
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: controller.statusData.map((data) {
                                    return Padding(
                                      padding: EdgeInsets.only(right: 2.w),
                                      child: ChoiceChip(
                                        checkmarkColor: MyColor.white,
                                        padding: const EdgeInsets.all(0),
                                        label: Row(
                                          children: [
                                            mediumDynamic(
                                              '${data['name']} ',
                                              textColor: data['isSelected']
                                                  ? Colors.white
                                                  : Colors.black,
                                              textSize: 14.sp,
                                            ),
                                            // Container for count
                                            if (data['count'] > 0)
                                              Container(
                                                width: 6.w,
                                                height: 6.w,
                                                decoration: BoxDecoration(
                                                  color: MyColor.blueD5,
                                                  // Color of the count container
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          3.w),
                                                ),
                                                child: Center(
                                                  child: regularDynamic(
                                                      '${data['count']}',
                                                      textColor: MyColor.white,
                                                      textSize: 15.sp),
                                                ),
                                              ),
                                          ],
                                        ),
                                        selected: data['isSelected'],
                                        onSelected: (selected) {
                                          controller.toggleSelection(controller
                                              .statusData
                                              .indexOf(data));
                                        },
                                        backgroundColor: MyColor.white,
                                        // White for unselected
                                        selectedColor: MyColor
                                            .primaryColorBlue, // Blue for selected
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ]),
                          ),
                        ]))),
                Expanded(child: _pagingView(controller.pagingOrderController)),
              ],
            )),
      ),
    );
  }

  Widget _pagingView(PagingController<int, o.Order> pagingController) {
    return PagedListView(
        shrinkWrap: true,
        pagingController: pagingController,
        // physics: const BouncingScrollPhysics(),
        builderDelegate: PagedChildBuilderDelegate<o.Order>(
          itemBuilder: (context, item, index) => orderRow(item),
          firstPageErrorIndicatorBuilder: (context) => Center(
            child: SizedBox(
                width: deviceWidth(),
                height: deviceHeight(),
                child: const Center(child: Text('Error loading Orders'))),
          ),
          noItemsFoundIndicatorBuilder: (context) => Center(
            child: SizedBox(
                width: deviceWidth(),
                height: deviceHeight(),
                child: const Center(child: Text('No Orders found'))),
          ),
          firstPageProgressIndicatorBuilder: (context) =>
              loadingScreen(height: 40.h),
          newPageProgressIndicatorBuilder: (context) =>
              loadingScreen(height: 40.h),
        ));
  }
}
