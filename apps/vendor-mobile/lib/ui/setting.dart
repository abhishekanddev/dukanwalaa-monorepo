import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/buttons.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/controller/setting.dart';
import 'package:vendor/model/vendor.dart';
import 'package:vendor/routes/routes.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/rich_text.dart';
import 'package:vendor/utils/type_converter.dart';
import 'package:vendor/utils/utility.dart';

class Setting extends GetView<SettingController> {
  const Setting({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      height: 30.h,
                      width: deviceWidth(),
                      color: MyColor.green3E,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          mediumDynamic('Dukanwalaa Credits',
                              textSize: 17.sp, textColor: MyColor.white),
                          SizedBox(height: 3.w),
                          regularDynamic(
                              'Supercharge your business by using credits for',
                              textSize: 15.sp,
                              textColor: MyColor.white),
                          SizedBox(height: 2.w),
                          Row(
                            children: [
                              Container(
                                width: 5.w,
                                height: 5.w,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5.w),
                                    border:
                                        Border.all(color: MyColor.yellow1C)),
                                child: Icon(
                                  Icons.electric_bolt,
                                  color: MyColor.yellow1C,
                                  size: 4.w,
                                ),
                              ),
                              SizedBox(width: 1.w),
                              regularDynamic('Transaction fees',
                                  textSize: 15.sp, textColor: MyColor.white),
                            ],
                          ),
                          SizedBox(height: 7.h),
                        ],
                      ),
                    ),
                    Obx(
                      () => SizedBox(
                        height: 60.h,
                        // Set a fixed height for scrollable area
                        child: controller.vendor.value.id == null
                            ? loadingScreen()
                            : _myStoreView(controller.vendor.value),
                      ),
                    ),
                  ],
                ),
              ),
              Obx(() => controller.vendor.value.id == null
                  ? loadingScreen()
                  : _creditView(controller.vendor.value))
            ],
          )
        ],
      ),
    );
  }

  Widget _creditView(Vendor vendor) {
    return Card(
      color: MyColor.white,
      margin: EdgeInsets.only(top: 25.h, left: 5.w, right: 5.w),
      child: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  regularDynamic('Remaining Amount',
                      textSize: 15.sp, textColor: MyColor.grey81),
                  SizedBox(height: 1.w),
                  boldDynamic(
                      '₹${doubleStringToInt(vendor.balanceAmount?.toString() ?? '0.00')}',
                      textSize: 20.sp),
                ],
              ),
            ),
            const Divider(
              color: MyColor.grey7D,
              height: 2,
            ),
            Visibility(
              visible: false,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 2.w,
                ),
                margin: EdgeInsets.symmetric(vertical: 2.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                        child: flatButton(
                      'Add Credits',
                      () {},
                      borderRadius: 2.w,
                      fontSize: 15.sp,
                      bgColor: MyColor.green3E,
                    )),
                    SizedBox(width: 2.w),
                    Expanded(
                        child: flatButton('View History', () {},
                            borderRadius: 2.w,
                            fontSize: 15.sp,
                            bgColor: MyColor.white,
                            borderColor: MyColor.grey7D,
                            textColor: MyColor.black1B))
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  _myStoreView(Vendor vendor) {
    return Card(
      elevation: 5,
      color: MyColor.white,
      margin: EdgeInsets.only(left: 5.w, right: 5.w, top: 8.h),
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(2.w),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(Icons.store, size: 10.w, color: MyColor.green3C),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        semiBoldDynamic(vendor.businessName,
                            textColor: MyColor.green3C, textSize: 16.sp),
                        regularDynamic('+91 ${vendor.businessMobile}',
                            textSize: 15.sp, textColor: MyColor.green3C),
                      ],
                    ),
                  ),
                ],
              ),
              RichTextUtil.buildRichText([
                TextData(
                    text: vendor.businessAddress ?? '',
                    style: regularTextStyle(
                        textColor: MyColor.green3C, fontSize: 16.sp)),
                TextData(
                    text: ', ${vendor.businessPinCode ?? 0}',
                    style: regularTextStyle(
                        textColor: MyColor.green3C, fontSize: 16.sp)),
              ]),
              SizedBox(height: 2.w),
              _vendorDetailRow('FSSAI', vendor.fssai),
              _vendorDetailRow('GSTIN', vendor.gstin),
              _vendorDetailRow('Free Delivery Order Amount',
                  '₹${vendor.freeDeliveryOrderAmount}'),
              _vendorDetailRow(
                  'Min Order Amount', '₹${vendor.minOrderSizeAmount}'),
              _vendorDetailRow(
                  'Delivery Charges(if order amount is less that ₹${vendor.freeDeliveryOrderAmount})',
                  '₹${vendor.deliveryCharge}'),
              _logout()
            ],
          ),
        ),
      ),
    );
  }

  _vendorDetailRow(String key, dynamic value) {
    if (value != null) {
      return Container(
        padding: EdgeInsets.all(2.w),
        margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: .5.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
                child: regularDynamic(key,
                    textSize: 14.sp, textColor: MyColor.grey5C)),
            Expanded(
                child: mediumDynamic(value.toString().toUpperCase(),
                    textSize: 15.sp,
                    textColor: MyColor.grey5C,
                    textAlign: TextAlign.end))
          ],
        ),
      );
    }
    return null;
  }

  _logout() {
    return customButton(
        bgColor: MyColor.green16,
        padding: EdgeInsets.only(top: 3.h),
        onPressed: () async {
          await logout();
        },
        textWidget:
            mediumDynamic('Logout', textSize: 16.sp, textColor: MyColor.white));
  }
}
