import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/add_product.dart';
import 'package:vendor/common/widgets/buttons.dart';
import 'package:vendor/common/widgets/text_fields.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/controller/add_product.dart';
import 'package:vendor/utils/image_display_with_actions.dart';
import 'package:vendor/utils/photo_upload.dart';

class AddProduct extends GetView<AddProductController> {
  const AddProduct({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar('Add Product'),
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
                    mediumDynamic('Product Information', textSize: 16.sp),
                    regularDynamic(
                        textSize: 14.sp,
                        textColor: MyColor.grey5C,
                        'Easily input essential details like name , price and more to showcase your product'),
                    SizedBox(height: 2.w),
                    addDetailRow('Product Name*', controller.productName),
                    selectCategory(
                        context: context,
                        categoryList: controller.categoryList,
                        selectedCategories: controller.selectedCategories,
                        createCategory: controller.createCategory),
                    SizedBox(height: 2.w),
                    selectUnit(
                        context: context,
                        selectedUnit: controller.selectedUnit,
                        units: controller.units,
                        unitText: controller.unitText),
                    SizedBox(height: 2.w),
                    selectProductType(
                        selectedProductType: controller.selectedProductType,
                        productTypes: controller.productTypes,
                        context: context),
                    Row(
                      children: [
                        Expanded(
                            child: addDetailRow('Price*', controller.priceText,
                                keyboardType: TextInputType.number)),
                        SizedBox(width: 2.w),
                        Expanded(
                            child: addDetailRow(
                                'Discount Price*', controller.discountPriceText,
                                keyboardType: TextInputType.number)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: addDetailRow(
                                'Stock Count*', controller.inventoryCountText,
                                keyboardType: TextInputType.number)),
                        SizedBox(width: 2.w),
                        Expanded(
                            child: addDetailRow('Tax Rate', controller.taxRate,
                                keyboardType: TextInputType.number)),
                      ],
                    ),
                    addDetailRow('Description*', controller.descriptionText,
                        maxLines: 5),
                    _uploadPhoto(),
                    _productAttributes(),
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
              child: Visibility(
                // visible: controller.isProductValid(),
                child: flatButton('Submit', () {
                  controller.insertProduct();
                },
                    fontSize: 17.sp,
                    bgColor: MyColor.green3E,
                    height: 6.h,
                    borderRadius: 2.w),
              ))
        ],
      ),
    );
  }

  Widget _uploadPhoto() {
    return Container(
      height: 40.w,
      decoration: BoxDecoration(
        border: Border.all(color: MyColor.grey7D),
        borderRadius: BorderRadius.circular(2.w),
      ),
      margin: EdgeInsets.symmetric(vertical: 5.w),
      padding: EdgeInsets.all(5.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          mediumDynamic('Product Media',
              textSize: 15.sp, textColor: MyColor.black),
          SizedBox(height: 2.w),
          Expanded(
            child: Obx(
              () => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PhotoUpload(
                    multipleChoose: true,
                    onUpload: (imageUrl) {
                      controller.imageList.addAll(imageUrl);
                    },
                    height: 20.w,
                    width: 20.w,
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: controller.imageList.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 1.w),
                          child: ImageDisplayWithActions(
                              width: 25.w,
                              height: 25.w,
                              onDelete: (imageUrl) {
                                controller.imageList.remove(imageUrl);
                              },
                              imageUrl: controller.imageList.reversed
                                  .toList()[index]),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _productAttributes() {
    return Container(
      decoration: BoxDecoration(
          border: Border.all(color: MyColor.grey7D),
          borderRadius: BorderRadius.circular(2.w)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 100.w,
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                  color: MyColor.grey7D,
                  borderRadius: BorderRadius.only(
                      topRight: Radius.circular(2.w),
                      topLeft: Radius.circular(2.w))),
              child: mediumDynamic('Product Attributes (Optional)',
                  textSize: 16.sp, textAlign: TextAlign.start)),
          SizedBox(height: 2.h),
          Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              child: Visibility(
                visible: controller.attributes.isNotEmpty,
                child: ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.attributes.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    String key =
                        controller.attributes.entries.toList()[index].key;
                    String value =
                        controller.attributes.entries.toList()[index].value;
                    return addDetailRow(key, TextEditingController(text: value),
                        onChange: (e) {
                          controller.attributes[key] = e;
                        },
                        maxLines: 2,
                        onRemove: () {
                          controller.attributes.remove(key);
                        });
                  },
                ),
              )),
          addNewField()
        ],
      ),
    );
  }

  addNewField() {
    var newFieldText = TextEditingController(text: '');
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
          // color: MyColor.blueD7,
          borderRadius: BorderRadius.circular(2.w)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
              child: textField(
                  textController: newFieldText,
                  labelText: 'Add new attribute')),
          InkWell(
            onTap: () {
              if (newFieldText.text.isEmpty) {
                showSnackBar('Please enter attribute name');
                return;
              }
              controller.attributes[newFieldText.text] = '';
              newFieldText.clear();
            },
            child: Container(
              width: 8.w,
              height: 8.w,
              margin: EdgeInsets.only(left: 2.w),
              decoration: BoxDecoration(
                  color: MyColor.blueD7,
                  borderRadius: BorderRadius.circular(5.w)),
              child: const Icon(
                Icons.add,
                color: MyColor.white,
              ),
            ),
          )
        ],
      ),
    );
  }
}
