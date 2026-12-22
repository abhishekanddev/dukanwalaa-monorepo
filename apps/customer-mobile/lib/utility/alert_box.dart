import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

alertBoxConfirmation(
    {String? title,
    String? middleText,
    String? textConfirm,
    String? cancelText,
    required Function yes,
    Function? onCancel,
    barrierDismissible = true}) {
  return showDialog(
    context: Get.context!,

    barrierDismissible: barrierDismissible,
    // Prevent tapping outside to close the dialog
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2.w), // Rounded corners
        ),
        elevation: 0,
        backgroundColor: Colors.white, // Transparent background for custom UI
        child: PopScope(
          canPop: barrierDismissible,
          child: Padding(
            padding: const EdgeInsets.all(20.0), // Padding inside the dialog
            child: Column(
              mainAxisSize: MainAxisSize.min,
              // Automatically adjust the size based on content
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                mediumDynamic(
                  title ?? 'Confirm Action',
                  textSize: 16.sp,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 1.h),
                regularDynamic(
                  middleText ?? 'Are you sure you want to proceed?',
                  textColor: MyColor.grey46,
                  textSize: 15.sp,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 3.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Cancel Button
                    flatButton(
                      fontSize: 16.sp,
                      cancelText ?? 'No',
                      () {
                        if (onCancel != null) onCancel();
                        Navigator.of(context).pop(); // Close the dialog
                      },
                      bgColor: MyColor.grey7D.withOpacity(0.2),
                      textColor: MyColor.black,
                      borderColor: MyColor.grey7D.withOpacity(0.4),
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.w),
                      borderRadius: 10.0,
                    ),
                    SizedBox(width: 2.w), // Space between buttons
                    // Confirm Button
                    flatButton(
                      fontSize: 16.sp,
                      textConfirm ?? 'Yes',
                      () {
                        yes();
                        Navigator.of(context).pop(); // Close the dialog
                      },
                      bgColor: MyColor.green3E,
                      textColor: MyColor.white,
                      borderColor: MyColor.green3E,
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.w),
                      borderRadius: 10.0,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

alertBox({String? title, String? middleText, barrierDismissible = true}) {
  return showDialog(
    context: Get.context!,
    barrierDismissible: barrierDismissible,
    // Prevent tapping outside to close the dialog
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2.w), // Rounded corners
        ),
        elevation: 0,
        backgroundColor: Colors.white, // Transparent background for custom UI
        child: PopScope(
          canPop: barrierDismissible,
          child: Padding(
            padding: const EdgeInsets.all(20.0), // Padding inside the dialog
            child: Column(
              mainAxisSize: MainAxisSize.min,
              // Automatically adjust the size based on content
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                mediumDynamic(
                  title ?? '',
                  textSize: 16.sp,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 1.h),
                regularDynamic(
                  middleText ?? '',
                  textColor: MyColor.grey46,
                  textSize: 15.sp,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 3.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    flatButton(
                      fontSize: 16.sp,
                      'OK',
                      () {
                        Navigator.of(context).pop(); // Close the dialog
                      },
                      bgColor: MyColor.green3E,
                      textColor: MyColor.white,
                      borderColor: MyColor.green3E,
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.w),
                      borderRadius: 10.0,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
