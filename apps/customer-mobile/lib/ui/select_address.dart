import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/controller/select_address.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class SelectAddress extends GetView<SelectAddressController> {
  const SelectAddress({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Container(
        padding: EdgeInsets.only(left: 2.w, right: 2.w, top: 2.w, bottom: 20.w),
        // margin: EdgeInsets.symmetric(horizontal: 1.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(1.w)),
        ),
        child: GetBuilder<SelectAddressController>(builder: (context) {
          return Container(
            margin: EdgeInsets.only(bottom: 10.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 2.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    mediumDynamic('Select delivery location', textSize: 17.sp),
                    IconButton(
                      icon: Icon(Icons.close, color: MyColor.grey5C),
                      onPressed: () => Get.back(),
                      tooltip: 'Close',
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                // Quick Actions Card
                Card(
                  color: MyColor.white,
                  elevation: 2,
                  margin: EdgeInsets.symmetric(vertical: 1.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(2.w),
                        child: mediumDynamic('Quick Options',
                            textSize: 15.sp, textColor: MyColor.grey5C),
                      ),
                      controller.isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                  color: MyColor.green616))
                          : Column(
                              children: [
                                InkWell(
                                  onTap: () {
                                    controller.userCurrentLocation(
                                        controller.customer);
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(3.w),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.my_location,
                                          color: MyColor.green616,
                                          size: 5.w,
                                        ),
                                        SizedBox(width: 3.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              mediumDynamic(
                                                  Strings.useCurrentLocation,
                                                  textColor: MyColor.green616,
                                                  textSize: 16.sp),
                                              SizedBox(height: 0.5.h),
                                              regularDynamic(
                                                  'Use your device GPS for accurate location',
                                                  textColor: MyColor.grey5C,
                                                  textSize: 14.sp),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: Colors.grey[200]),
                                addNewAddress(),
                              ],
                            ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget addNewAddress() {
    return Column(
      children: [
        const Divider(),
        InkWell(
          onTap: () {
            controller.navigateToPlacePickerAndHandleAddress();
          },
          child: Container(
            padding: EdgeInsets.all(2.w),
            child: Row(
              children: [
                Icon(
                  Icons.add,
                  color: MyColor.green616,
                  size: 5.w,
                ),
                SizedBox(width: 2.w),
                mediumDynamic('Add new address',
                    textColor: MyColor.green616, textSize: 16.sp),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
