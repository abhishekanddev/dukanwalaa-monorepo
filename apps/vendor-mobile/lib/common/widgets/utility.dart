
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/buttons.dart';
import 'package:vendor/common/widgets/texts.dart';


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



Widget loadingScreen({double? height,width}) => SizedBox(
      height: height,width: width,
      child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(MyColor.green616),
        color: MyColor.yellow1C,
      )),
    );

closeProgressDialog() => Get.back();

Widget noItemFound({itemName = 'Product', refresh}) => Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          regularDynamic('No $itemName Found',textSize: 18.sp),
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
          ? InkWell(
              onTap: () => Get.back(),
              child: Container(
                padding: EdgeInsets.only(left: 5.w),
                // color: MyColor.blueEC,
                child: Icon(
                  Icons.arrow_back_ios,
                  color: MyColor.black,
                  size: 5.w,
                ),
              ),
            )
          : null,
      leadingWidth: 7.w,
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


