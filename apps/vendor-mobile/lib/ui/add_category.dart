import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/buttons.dart';
import 'package:vendor/common/widgets/text_fields.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/controller/add_category.dart';
import 'package:vendor/utils/image_display_with_actions.dart';
import 'package:vendor/utils/photo_upload.dart';

class AddCategory extends GetView<AddCategoryController> {
  const AddCategory({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: appBar('Add Category'),
      backgroundColor: MyColor.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.all(5.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    mediumDynamic('Category Information', textSize: 16.sp),
                    regularDynamic(
                        textSize: 14.sp,
                        textColor: MyColor.grey5C,
                        'Easily input essential details like name and Image to showcase your Category'),
                    SizedBox(height: 2.w),
                    _addDetailRow(
                        'Category Name*', controller.categoryNameText),
                    _uploadPhoto(),
                    SizedBox(height: 10.h)
                  ],
                ),
              ),
            ),
          ),
          Positioned(
              bottom: 2.w,
              left: 5.w,
              right: 5.w,
              child: Obx(
                () => controller.isLoading.value
                    ? loadingScreen()
                    : flatButton( 'Submit',
                        () => controller.createCategory(),
                        fontSize: 17.sp,
                        bgColor: controller.categoryImage.value.isNotEmpty &&
                                controller.categoryNameText.text.isNotEmpty
                            ? MyColor.green3E
                            : MyColor.grey7D,
                        height: 6.h,
                        borderRadius: 2.w),
              ))
        ],
      ),
    );
  }

  Widget _uploadPhoto() {
    return Container(
      height: 45.w,
      decoration: BoxDecoration(
        border: Border.all(color: MyColor.grey7D),
        borderRadius: BorderRadius.circular(2.w),
      ),
      margin: EdgeInsets.symmetric(vertical: 5.w),
      padding: EdgeInsets.all(5.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          mediumDynamic('Category Media',
              textSize: 15.sp, textColor: MyColor.black),
          SizedBox(height: 2.w),
          Expanded(
            child: Obx(
              () => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  controller.categoryImage.value.isEmpty
                      ? PhotoUpload(
                          multipleChoose: false,
                          folderName: 'category',
                          onUpload: (image) {
                            controller.categoryImage.value = image;
                          },
                        )
                      : ImageDisplayWithActions(
                          onDelete: (imageUrl) {
                            controller.categoryImage.value = '';
                          },
                          imageUrl: controller.categoryImage.value,
                          boxFit: BoxFit.scaleDown)
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addDetailRow(title, textController, {keyboardType, maxLines = 1}) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 2.w),
      child: textField(
          fontSize: 14.sp,
          maxLines: maxLines,
          textController: textController,
          onChange: (e) {
            controller.categoryImage.refresh();
          },
          labelText: title,
          keyboardType: keyboardType,
          textInputAction: TextInputAction.next),
    );
  }
}
