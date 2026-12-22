import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/order.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/controller/order.dart';
import 'package:vendor/model/order.dart' as o;
import 'package:vendor/utils/utility.dart';

class Order extends GetView<OrderController> {
  const Order({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: MyColor.white,
        appBar: AppBar(
            title: mediumDynamic('Orders'),
            backgroundColor: MyColor.greenED,
            elevation: 10,
            bottom: TabBar(
              controller: controller.tabController,
              tabs: [
                Tab(child: mediumDynamic('New', textSize: 16.sp)),
                Tab(child: mediumDynamic('Pending', textSize: 16.sp)),
                Tab(child: mediumDynamic('All ', textSize: 16.sp))
              ],
              // Tabs defined above
              indicatorColor: MyColor.green3C, // Custom indicator color
            )),
        body: SafeArea(
          child: TabBarView(
            controller: controller.tabController,
            children: [
              RefreshIndicator(
                onRefresh: () async {
                  controller.pagingNewOrderController.refresh();
                },
                child: _pagingView(controller.pagingNewOrderController),
              ),
              RefreshIndicator(
                onRefresh: () async {
                  controller.pagingPendingOrderController.refresh();
                },
                child: _pagingView(controller.pagingPendingOrderController),
              ),
              RefreshIndicator(
                onRefresh: () async {
                  controller.pagingAllOrderController.itemList = [];
                  controller.pagingAllOrderController.refresh();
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
                                      children:
                                          controller.statusData.map((data) {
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
                                                          textColor:
                                                              MyColor.white,
                                                          textSize: 15.sp),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            selected: data['isSelected'],
                                            onSelected: (selected) {
                                              controller.toggleSelection(
                                                  controller.statusData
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
                    Expanded(
                        child:
                            _pagingView(controller.pagingAllOrderController)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pagingView(PagingController<int, o.Order> pagingController) {
    return PagedListView(
        shrinkWrap: true,
        pagingController: pagingController,
        builderDelegate: PagedChildBuilderDelegate<o.Order>(
          itemBuilder: (context, item, index) => orderRow(
              item, (item) => controller.updateOrderStatus(order: item)),
          firstPageErrorIndicatorBuilder: (context) => Center(
            child: SizedBox(
                width: deviceWidth(),
                height: deviceHeight(),
                child:  Center(child: regularDynamic('Error loading Orders'))),
          ),
          noItemsFoundIndicatorBuilder: (context) => Center(
            child: SizedBox(
                width: deviceWidth(),
                height: deviceHeight(),
                child:  Center(child: regularDynamic('No Orders found'))),
          ),
          firstPageProgressIndicatorBuilder: (context) =>
              loadingScreen(height: 40.h),
          newPageProgressIndicatorBuilder: (context) =>
              loadingScreen(height: 40.h),
        ));
  }
}
