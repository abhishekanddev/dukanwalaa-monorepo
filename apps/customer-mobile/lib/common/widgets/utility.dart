import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/model/order.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

showSnackBar(msg,
    {actionName, actionCallBack, BuildContext? context, duration, backgroundColor}) {
  Future(() {
    ScaffoldMessenger.of(context ?? Get.context!).showSnackBar(SnackBar(
        showCloseIcon: true,
        behavior: SnackBarBehavior.floating,
        backgroundColor:  backgroundColor?? MyColor.black,
        elevation: 1,
        duration: Duration(seconds: duration ?? 2),
        closeIconColor: MyColor.white,
        content: mediumDynamic(msg,
            textColor: MyColor.white,
            textSize: 15.sp,
            textAlign: TextAlign.start),
        action: SnackBarAction(
          label: actionName ?? '',
          onPressed: actionCallBack ?? () => {},
        )));
  });
}

Widget loadingScreen({double? height, double? width}) => SizedBox(
      height: height,
      width: width,
      child: const Center(
          child: CircularProgressIndicator(
        color: MyColor.green616,
      )),
    );

closeProgressDialog() => Get.back();

Widget noItemFound({itemName = 'Product', refresh}) => Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          regularDynamic('No $itemName Found', textSize: 18.sp),
          SizedBox(
            height: 2.h,
          ),
          Visibility(
              visible: refresh != null,
              child: flatButton(
                  width: 50.w, 'Refresh', () => refresh(), borderRadius: 1.h))
        ],
      ),
    );

AppBar appBar(title, {action, backArrow = true, bottom, centerTitle = true}) =>
    AppBar(
      actions: action,
      backgroundColor: MyColor.white,
      shadowColor: MyColor.white,
      surfaceTintColor: MyColor.green5A,
      elevation: 1,
      titleSpacing: 0.0,
      bottom: bottom,
      leading: backArrow
          ? IconButton(
              onPressed: () {
                Get.back();
              },
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: MyColor.black,
              ))
          : null,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      title: InkWell(
          onTap: () => Get.back(),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            // color: Colors.blue,
            child: mediumDynamic(title,
                textColor: MyColor.green616, textSize: 17.sp),
          )),
    );

AppBar appBarWithBackArrowOnly() => AppBar(
      backgroundColor: MyColor.white,
      shadowColor: MyColor.white,
      surfaceTintColor: MyColor.green5A,
      elevation: 0,
      titleSpacing: 0.0,
      bottom: null,
      leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: MyColor.black,
          )),
      centerTitle: true,
      automaticallyImplyLeading: false,
    );

Widget orderStatusDropdown({list, required Order order, update}) {
  return DropdownButton<String>(
    value: order.orderStatus,
    icon: const Icon(Icons.arrow_drop_down_outlined),
    elevation: 16,
    isExpanded: true,
    style: regularTextStyle(textColor: MyColor.black),
    underline: Container(height: 0),
    onChanged: (String? value) {
      order.orderStatus = value;
      update();
    },
    items: list.map<DropdownMenuItem<String>>((String value) {
      return DropdownMenuItem<String>(
        value: value,
        child: boldDynamic(value, textSize: 15.sp),
      );
    }).toList(),
  );
}
