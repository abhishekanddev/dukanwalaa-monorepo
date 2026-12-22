import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/edit_account.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../model/customer.dart';

class EditAccount extends GetView<EditAccountController> {
  const EditAccount({super.key});

  @override
  Widget build(BuildContext context) {
    controller.fetchAddressByLatLng();
    return Scaffold(
      backgroundColor: MyColor.appBarColor, // Light neutral background
      resizeToAvoidBottomInset: true,
      appBar:appBar('Edit Account',),
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              height: 100.h,
              color: MyColor.appBarColor,
              margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 5.w),
              child: GetBuilder<EditAccountController>(builder: (context) {
                return SingleChildScrollView(
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Profile avatar placeholder
                        SizedBox(height: 2.h),
                        CircleAvatar(
                          radius: 12.w,
                          backgroundColor: MyColor.white,
                          child: Icon(
                            Icons.person,
                            size: 15.w,
                            color: MyColor.grey81,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        // First Name Card
                        Card(
                          color: MyColor.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: EdgeInsets.only(bottom: 2.h),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 4.w, vertical: 1.h),
                            child: TextField(
                              controller: controller.firstNameTextController,
                              onChanged: (e) {
                                if (controller
                                    .cityTextController.text.isEmpty) {
                                  controller.firstNameError.value =
                                      'First Name is required';
                                } else {
                                  controller.firstNameError.value = '';
                                }
                              },
                              decoration: InputDecoration(
                                labelText: 'First Name*',
                                labelStyle: TextStyle(
                                  color: MyColor.grey5C,
                                  fontSize: 15.sp,
                                ),
                                border: InputBorder.none,
                                errorText:
                                    controller.firstNameError.value.isEmpty
                                        ? null
                                        : controller.firstNameError.value,
                              ),
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: MyColor.black,
                              ),
                            ),
                          ),
                        ),

                        // Last Name Card
                        Card(
                          color: MyColor.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: EdgeInsets.only(bottom: 2.h),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 4.w, vertical: 1.h),
                            child: TextField(
                              controller: controller.lastNameTextController,
                              onChanged: (e) {
                                if (controller
                                    .cityTextController.text.isEmpty) {
                                  controller.lastNameError.value =
                                      'Last Name is required';
                                } else {
                                  controller.lastNameError.value = '';
                                }
                              },
                              decoration: InputDecoration(
                                labelText: 'Last Name*',
                                labelStyle: TextStyle(
                                  color: MyColor.grey5C,
                                  fontSize: 15.sp,
                                ),
                                border: InputBorder.none,
                                errorText:
                                    controller.lastNameError.value.isEmpty
                                        ? null
                                        : controller.lastNameError.value,
                              ),
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: MyColor.black,
                              ),
                            ),
                          ),
                        ),

                        // Email Card
                        Card(
                          color: MyColor.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: EdgeInsets.only(bottom: 2.h),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 4.w, vertical: 1.h),
                            child: TextField(
                              controller: controller.emailTextController,
                              decoration: InputDecoration(
                                labelText: 'Email',
                                labelStyle: TextStyle(
                                  color: MyColor.grey5C,
                                  fontSize: 15.sp,
                                ),
                                border: InputBorder.none,
                                errorText: controller.emailError.value.isEmpty
                                    ? null
                                    : controller.emailError.value,
                              ),
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: MyColor.black,
                              ),
                            ),
                          ),
                        ),

                        // Mobile Number Card (non-editable)
                        Card(
                          color: MyColor.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: EdgeInsets.only(bottom: 2.h),
                          child: InkWell(
                            onTap: () {
                              Get.snackbar(
                                'Mobile Number',
                                'Mobile number cannot be edited. It is linked to your account.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor:
                                    MyColor.grey5C.withOpacity(0.9),
                                colorText: MyColor.white,
                                margin: const EdgeInsets.all(10),
                                duration: const Duration(seconds: 2),
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 4.w, vertical: 1.h),
                              child: TextField(
                                controller: controller.mobileTextController,
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Mobile Number',
                                  labelStyle: TextStyle(
                                    color: MyColor.grey5C,
                                    fontSize: 15.sp,
                                  ),
                                  border: InputBorder.none,
                                  suffixIcon: Icon(
                                    Icons.lock_outline,
                                    color: MyColor.greenB4B,
                                    size: 5.w,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: MyColor.grey5C,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Address Section Header
                        Container(
                          margin: EdgeInsets.only(top: 2.h, bottom: 2.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: MyColor.green5A,
                                    size: 6.w,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Address',
                                    style: TextStyle(
                                      fontSize: 17.sp,
                                      fontWeight: FontWeight.w600,
                                      color: MyColor.black,
                                    ),
                                  ),
                                ],
                              ),
                              Visibility(
                                visible: controller.isMapEditable,
                                child: InkWell(
                                  onTap: () {
                                    Get.toNamed(Routes.placePicker)
                                        ?.then((value) => {
                                              if (value is Address)
                                                {
                                                  controller
                                                      .initialiseTextController(
                                                          value)
                                                }
                                            });
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(2.w),
                                    decoration: BoxDecoration(
                                      color: MyColor.green5A.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.map,
                                          color: MyColor.green5A,
                                          size: 5.w,
                                        ),
                                        SizedBox(width: 1.w),
                                        Text(
                                          'Map',
                                          style: TextStyle(
                                            color: MyColor.green5A,
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),

                        // Address Line 1 Card
                        Card(
                          color: MyColor.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: EdgeInsets.only(bottom: 2.h),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 4.w, vertical: 1.h),
                            child: TextField(
                              controller: controller.addressLine1TextController,
                              onChanged: (e) {
                                if (controller
                                    .addressLine1TextController.text.isEmpty) {
                                  controller.line1Error.value =
                                      'Line 1 is required';
                                } else {
                                  controller.line1Error.value = '';
                                }
                              },
                              decoration: InputDecoration(
                                labelText: 'Line 1*',
                                labelStyle: TextStyle(
                                  color: MyColor.grey5C,
                                  fontSize: 15.sp,
                                ),
                                border: InputBorder.none,
                                errorText: controller.line1Error.value.isEmpty
                                    ? null
                                    : controller.line1Error.value,
                              ),
                              style: TextStyle(
                                fontSize: 15.sp,
                                color: MyColor.black,
                              ),
                            ),
                          ),
                        ),

                        // Address Line 2 Card
                        Card(
                          color: MyColor.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          margin: EdgeInsets.only(bottom: 2.h),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 4.w, vertical: 1.h),
                            child: TextField(
                              controller: controller.addressLine2TextController,
                              onChanged: (e) {
                                if (controller
                                    .addressLine2TextController.text.isEmpty) {
                                  controller.line2Error.value =
                                      'Line 2 is required';
                                } else {
                                  controller.line2Error.value = '';
                                }
                              },
                              decoration: InputDecoration(
                                labelText: 'Line 2*',
                                labelStyle: TextStyle(
                                  color: MyColor.grey5C,
                                  fontSize: 15.sp,
                                ),
                                border: InputBorder.none,
                                errorText: controller.line2Error.value.isEmpty
                                    ? null
                                    : controller.line2Error.value,
                              ),
                              style: TextStyle(
                                fontSize: 15.sp,
                                color: MyColor.black,
                              ),
                            ),
                          ),
                        ),

                        // City and Pin Code Row
                        Row(
                          children: [
                            // City Card
                            Expanded(
                              child: Card(
                                color: MyColor.white,
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                margin:
                                    EdgeInsets.only(bottom: 2.h, right: 2.w),
                                child: InkWell(
                                  onTap: () {
                                    Get.snackbar(
                                      'City',
                                      'City cannot be edited directly. Use the Map button to change your address.',
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor:
                                          MyColor.grey5C.withOpacity(0.9),
                                      colorText: MyColor.white,
                                      margin: const EdgeInsets.all(10),
                                      duration: const Duration(seconds: 2),
                                    );
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 4.w, vertical: 1.h),
                                    child: TextField(
                                      controller: controller.cityTextController,
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'City',
                                        labelStyle: TextStyle(
                                          color: MyColor.grey5C,
                                          fontSize: 15.sp,
                                        ),
                                        border: InputBorder.none,
                                        suffixIcon: Icon(
                                          Icons.lock_outline,
                                          color: MyColor.greenB4B,
                                          size: 5.w,
                                        ),
                                      ),
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        color: MyColor.grey5C,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Pin Code Card
                            Expanded(
                              child: Card(
                                color: MyColor.white,
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                margin: EdgeInsets.only(bottom: 2.h, left: 2.w),
                                child: InkWell(
                                  onTap: () {
                                    Get.snackbar(
                                      'Pin Code',
                                      'Pin Code cannot be edited directly. Use the Map button to change your address.',
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor:
                                          MyColor.grey5C.withOpacity(0.9),
                                      colorText: MyColor.white,
                                      margin: const EdgeInsets.all(10),
                                      duration: const Duration(seconds: 2),
                                    );
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 4.w, vertical: 1.h),
                                    child: TextField(
                                      controller:
                                          controller.pinCodeTextController,
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Pin Code',
                                        labelStyle: TextStyle(
                                          color: MyColor.grey5C,
                                          fontSize: 15.sp,
                                        ),
                                        border: InputBorder.none,
                                        suffixIcon: Icon(
                                          Icons.lock_outline,
                                          color: MyColor.greenB4B,
                                          size: 5.w,
                                        ),
                                      ),
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        color: MyColor.grey5C,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Country and State Row
                        Row(
                          children: [
                            // Country Card
                            Expanded(
                              child: Card(
                                color: MyColor.white,
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                margin:
                                    EdgeInsets.only(bottom: 2.h, right: 2.w),
                                child: InkWell(
                                  onTap: () {
                                    Get.snackbar(
                                      'Country',
                                      'Country cannot be edited directly. Use the Map button to change your address.',
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor:
                                          MyColor.grey5C.withOpacity(0.9),
                                      colorText: MyColor.white,
                                      margin: const EdgeInsets.all(10),
                                      duration: const Duration(seconds: 2),
                                    );
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 4.w, vertical: 1.h),
                                    child: TextField(
                                      controller:
                                          controller.countryTextController,
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Country',
                                        labelStyle: TextStyle(
                                          color: MyColor.grey5C,
                                          fontSize: 15.sp,
                                        ),
                                        border: InputBorder.none,
                                        suffixIcon: Icon(
                                          Icons.lock_outline,
                                          color: MyColor.greenB4B,
                                          size: 5.w,
                                        ),
                                      ),
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        color: MyColor.grey5C,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // State Card
                            Expanded(
                              child: Card(
                                color: MyColor.white,
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                margin: EdgeInsets.only(bottom: 2.h, left: 2.w),
                                child: InkWell(
                                  onTap: () {
                                    Get.snackbar(
                                      'State',
                                      'State cannot be edited directly. Use the Map button to change your address.',
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor:
                                          MyColor.grey5C.withOpacity(0.9),
                                      colorText: MyColor.white,
                                      margin: const EdgeInsets.all(10),
                                      duration: const Duration(seconds: 2),
                                    );
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 4.w, vertical: 1.h),
                                    child: TextField(
                                      controller:
                                          controller.stateTextController,
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'State',
                                        labelStyle: TextStyle(
                                          color: MyColor.grey5C,
                                          fontSize: 15.sp,
                                        ),
                                        border: InputBorder.none,
                                        suffixIcon: Icon(
                                          Icons.lock_outline,
                                          color: MyColor.greenB4B,
                                          size: 5.w,
                                        ),
                                      ),
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        color: MyColor.grey5C,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Add extra space at the bottom for the button
                        SizedBox(
                          height: 10.h,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            // Save Button
            Positioned(
              bottom: 2.h,
              left: 5.w,
              right: 5.w,
              child: Container(
                child: controller.isLoading.value
                    ? loadingScreen()
                    : Container(
                        width: double.infinity,
                        height: 6.h,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: MyColor.green5A.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            await controller.updateUser();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MyColor.green5A,
                            foregroundColor: MyColor.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 1.5.h),
                          ),
                          child: Text(
                            'Save',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
