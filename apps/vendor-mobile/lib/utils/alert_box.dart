import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/buttons.dart';
import 'package:vendor/common/widgets/text_fields.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/utils/utility.dart';

Future alertBoxConfirmation({
  String? title,
  String? middleText,
  String? textConfirm,
  String? cancelText,
  required Function yes,
  Function? onCancel,
}) {
  return showDialog(
    context: Get.context!,
    barrierDismissible: false, // Prevent tapping outside to close the dialog
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // Rounded corners
        ),
        elevation: 0,
        backgroundColor: Colors.white, // Transparent background for custom UI
        child: Padding(
          padding: const EdgeInsets.all(20.0), // Padding inside the dialog
          child: Column(
            mainAxisSize: MainAxisSize.min,
            // Automatically adjust the size based on content
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title ?? 'Confirm Action',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600, // Semi-bold title
                  color: MyColor.black,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 1.h),
              Text(
                middleText ?? 'Are you sure you want to proceed?',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: MyColor.black
                      .withOpacity(0.7), // Slight opacity for the middle text
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 3.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Cancel Button
                  flatButton(
                    cancelText ?? 'No',
                    () {
                      if (onCancel != null) onCancel();
                      Navigator.of(context).pop(); // Close the dialog
                    },
                    bgColor: MyColor.grey7D.withOpacity(0.2),
                    textColor: MyColor.black,
                    borderColor: MyColor.grey7D.withOpacity(0.4),
                    // padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                    borderRadius: 10.0,
                  ),
                  SizedBox(width: 2.w), // Space between buttons
                  // Confirm Button
                  flatButton(
                    textConfirm ?? 'Yes',
                    () {
                      yes();
                      Navigator.of(context).pop(); // Close the dialog
                    },
                    bgColor: MyColor.green3E,
                    textColor: MyColor.white,
                    borderColor: MyColor.green3E,
                    // padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                    borderRadius: 10.0,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future rejectOrderAlertBox(Function(String e)? updateRejectOrder) {
  TextEditingController rejectTextController = TextEditingController();

  return showDialog(
    context: Get.context!, // Get the context from GetX
    barrierDismissible: true, // Prevent closing dialog by tapping outside
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // Rounded corners
        ),
        elevation: 0,
        // Remove default shadow
        backgroundColor: Colors.white,
        // Make background transparent for custom UI
        child: Padding(
          padding: const EdgeInsets.all(20.0), // Padding inside the dialog
          child: Column(
            mainAxisSize: MainAxisSize.min,
            // Automatically adjust height based on content
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Please enter the reason for rejecting the order to the customer',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: MyColor.black,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 2.h),
              textField(
                labelText: 'Reason',
                fontSize: 15.sp,
                textController: rejectTextController,
                enable: true,
                maxLines: 5,
                // Allow multi-line input
                textInputAction: TextInputAction.done,
              ),
              SizedBox(height: 3.h),
              Center(
                child: flatButton(
                  'Submit',
                  () {
                    if (rejectTextController.text.isEmpty) {
                      showSnackBar('Please enter reason');
                      return;
                    }
                    updateRejectOrder!(rejectTextController.text);
                    Get.back();
                  },
                  bgColor: MyColor.green3E,
                  textColor: MyColor.white,
                  borderColor: MyColor.grey7D,
                  // padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                  borderRadius: 10.0,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
