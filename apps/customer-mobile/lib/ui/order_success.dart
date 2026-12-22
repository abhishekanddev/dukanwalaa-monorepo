import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/model/order.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class OrderSuccess extends StatelessWidget {
  const OrderSuccess({super.key});

  @override
  Widget build(BuildContext context) {
    Order order = Get.arguments['order'];
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
            child: Center(
          child: Padding(
            padding: EdgeInsets.all(5.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                loadLottieAsset('lt_order_complete', width: 80.w, height: 30.h),
                boldDynamic(Strings.orderPlacedTitle,
                    textSize: 22.sp, textAlign: TextAlign.center),
                SizedBox(
                  height: 1.h,
                ),
                regularDynamic(
                    Strings.orderPlacedDescription(order.name ?? 'Unknown', order.id ?? 'N/A'),
                    textSize: 15.sp,
                    textColor: MyColor.grey46,
                    textAlign: TextAlign.center),
                SizedBox(
                  height: 10.h,
                ),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                  child: flatButtonMedium(borderRadius: 4.w, Strings.trackOrderButton, () {
                    Get.until(
                      (route) => Get.currentRoute == Routes.dashboard,
                    );
                    Get.toNamed(Routes.order);
                  }, bgColor: MyColor.green616, height: 6.h, fontSize: 16.sp),
                ),
                Container(
                    padding: EdgeInsets.only(top: 1.h, bottom: 5.h),
                    child: InkWell(
                      onTap: () {
                        Get.until(
                          (route) => Get.currentRoute == Routes.dashboard,
                        );
                      },
                      child: Center(
                        child: regularDynamic(
                          textSize: 16.sp,
                          Strings.backToHome,
                        ),
                      ),
                    ))
              ],
            ),
          ),
        )),
      ),
    );
  }
}
