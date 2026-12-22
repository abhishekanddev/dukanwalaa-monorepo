import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/controller/home.dart';
import 'package:vendor/model/dashboard.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/custom_image_widgets.dart';

class Home extends GetView<HomeController> {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColor.white,
      appBar: AppBar(
        backgroundColor: MyColor.white,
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
        title: mediumDynamic(CacheManager().readVendor()!.businessName,
            textSize: 16.sp),
        elevation: 1,
      ),
      body: Obx(
        () => RefreshIndicator(
          onRefresh: () async => await controller.loadDashboard(),
          child: ListView(
            children: [
              _analytics(controller.dashboard),
              Card(
                color: MyColor.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2.w),
                    side: const BorderSide(color: MyColor.grey7D)),
                margin: EdgeInsets.all(5.w),
                child: Column(
                  children: [
                    // New Orders
                    InkWell(
                      onTap: () => controller.toNewOrders(),
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Row(
                          children: [
                            Container(
                              margin: EdgeInsets.all(2.w),
                              width: 10.w,
                              height: 10.w,
                              decoration: BoxDecoration(
                                color: MyColor.redE9,
                                borderRadius: BorderRadius.circular(2.w),
                              ),
                              child: Icon(Icons.shopping_cart,
                                  size: 7.w, color: MyColor.red81),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  mediumDynamic(
                                      '${controller.dashboard.newOrderCount ?? 'No'} New Order',
                                      textAlign: TextAlign.start,
                                      textColor: MyColor.black1B,
                                      textSize: 16.sp),
                                  Visibility(
                                    visible:
                                        controller.dashboard.newOrderCount !=
                                            null,
                                    child: regularDynamic(
                                        'Worth ₹${controller.dashboard.newOrdersWorth}',
                                        textAlign: TextAlign.start,
                                        textColor: MyColor.grey46,
                                        textSize: 14.sp),
                                  ),
                                ],
                              ),
                            ),
                            controller.isLoading.value
                                ? loadingScreen()
                                : Visibility(
                                    visible:
                                        controller.dashboard.newOrderCount !=
                                            null,
                                    child: loadLottieAsset('anim_red_dot')),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    InkWell(
                      onTap: () => controller.toNewOrders(),
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Row(
                          children: [
                            Container(
                              margin: EdgeInsets.all(2.w),
                              width: 10.w,
                              height: 10.w,
                              decoration: BoxDecoration(
                                color: MyColor.saffronAC,
                                borderRadius: BorderRadius.circular(2.w),
                              ),
                              child: Icon(
                                Icons.delivery_dining,
                                size: 7.w,
                                color: MyColor.saffron24,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  mediumDynamic(
                                      '${controller.dashboard.inProcessOrders ?? 'No'} In Progress Order',
                                      textAlign: TextAlign.start,
                                      textColor: MyColor.black1B,
                                      textSize: 16.sp),
                                  Visibility(
                                    visible:
                                        controller.dashboard.inProcessOrdersWorth !=
                                            null,
                                    child: regularDynamic(
                                        'Worth ₹${controller.dashboard.inProcessOrdersWorth ?? 0}',
                                        textAlign: TextAlign.start,
                                        textColor: MyColor.grey46,
                                        textSize: 14.sp),
                                  ),
                                ],
                              ),
                            ),
                            Obx(
                              () => controller.isLoading.value
                                  ? loadingScreen()
                                  : Visibility(
                                      visible: controller
                                              .dashboard.inProcessOrders !=
                                          null,
                                      child: loadLottieAsset('anim_red_dot')),
                            )
                          ],
                        ),
                      ),
                    ),
                    Visibility(
                      visible: false,
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Row(
                          children: [
                            Container(
                              margin: EdgeInsets.all(2.w),
                              width: 10.w,
                              height: 10.w,
                              decoration: BoxDecoration(
                                color: MyColor.blueEFF,
                                borderRadius: BorderRadius.circular(2.w),
                              ),
                              child: Icon(
                                Icons.ballot_outlined,
                                size: 7.w,
                                color: MyColor.blue5B,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  mediumDynamic('No Reject/Cancelled Orders',
                                      textAlign: TextAlign.start,
                                      textColor: MyColor.blue5B,
                                      textSize: 17.sp),
                                  Visibility(
                                    visible: false,
                                    child: regularDynamic('Worth ₹4510',
                                        textAlign: TextAlign.start,
                                        textColor: MyColor.grey46,
                                        textSize: 15.sp),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: MyColor.grey75,
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _analytics(Dashboard dashboard) {
    return Visibility(
      visible: controller.isLoading.value == false &&
          dashboard.totalOrders?.isEqual(0) == false,
      child: Container(
        margin: EdgeInsets.all(4.w),
        child: Column(
          children: [
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2.w),
                  side: const BorderSide(color: MyColor.grey7D)),
              color: MyColor.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                      decoration: BoxDecoration(
                          border:
                              Border.all(color: MyColor.grey7D, width: .3.w),
                          color: MyColor.green3C.withOpacity(.1),
                          borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(2.w),
                              topRight: Radius.circular(2.w))),
                      width: 100.w,
                      child: mediumDynamic('Lifetime Sale',
                          textSize: 17.sp, textColor: MyColor.green3C)),
                  _detailRow('Total Sales', '₹${dashboard.totalSale}'),
                  Container(
                    margin:
                        EdgeInsets.symmetric(vertical: 1.w, horizontal: 2.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: regularDynamic('Total Orders',
                                textSize: 16.sp)),
                        Expanded(
                            child: mediumDynamic('#${dashboard.totalOrders}',
                                textSize: 16.sp, textAlign: TextAlign.start)),
                      ],
                    ),
                  )
                ],
              ),
            ),
            Visibility(
              visible: dashboard.currentMonthOrders?.isEqual(0) == false,
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2.w),
                    side: const BorderSide(color: MyColor.grey7D)),
                margin: EdgeInsets.only(top: 5.w),
                color: MyColor.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                        decoration: BoxDecoration(
                            border: Border.all(color: MyColor.grey7D),
                            color: MyColor.red81.withOpacity(.1),
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(2.w),
                                topRight: Radius.circular(2.w))),
                        width: 100.w,
                        child: mediumDynamic('This Month',
                            textSize: 17.sp, textColor: MyColor.red81)),
                    _detailRow('Sales', '₹${dashboard.currentMonthSale}'),
                    Container(
                      margin:
                          EdgeInsets.symmetric(vertical: 1.w, horizontal: 2.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: regularDynamic('Orders', textSize: 16.sp)),
                          Expanded(
                              child: mediumDynamic(
                                  '#${dashboard.currentMonthOrders}',
                                  textSize: 16.sp,
                                  textAlign: TextAlign.start)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  _detailRow(String key, dynamic value) {
    if (value != null) {
      return Container(
        margin: EdgeInsets.symmetric(vertical: 1.w, horizontal: 2.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
                child: regularDynamic(key,
                    textSize: 17.sp, textColor: MyColor.grey42)),
            Expanded(
                child: mediumDynamic(value.toString().toUpperCase(),
                    textSize: 17.sp,
                    textColor: MyColor.black1B,
                    textAlign: TextAlign.start))
          ],
        ),
      );
    }
    return null;
  }
}
