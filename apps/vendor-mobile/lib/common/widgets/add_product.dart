import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/buttons.dart';
import 'package:vendor/common/widgets/text_fields.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/model/categories.dart';

Widget selectCategory(
    {required RxList<Category> selectedCategories,
    required RxList<Category> categoryList,
    context,
    createCategory}) {
  return Column(
    children: [
      Obx(
        () => Visibility(
          visible: selectedCategories.isNotEmpty,
          child: Column(
            children: [
              SizedBox(height: 1.w),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  mediumDynamic('Selected Categories*',
                      textColor: MyColor.grey5C, textSize: 15.sp),
                  // InkWell(
                  //   onTap: () => createCategory(),
                  //   child: mediumDynamic('Create Category',
                  //       textColor: MyColor.blueD7,
                  //       textSize: 14.sp,
                  //       decoration: TextDecoration.underline),
                  // ),
                ],
              ),
            ],
          ),
        ),
      ),
      Obx(
        () => categoryList.isEmpty
            ? loadingScreen()
            : InkWell(
                onTap: () {
                  showCategorySelectionDialog(
                      onSelected: (categories) {
                        selectedCategories.value = categories;
                      },
                      context: context,
                      categories: categoryList,
                      selectedCategoryIds: selectedCategories);
                },
                child: Container(
                    width: 100.w,
                    height: 6.h,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4.w),
                        color: MyColor.white,
                        border: Border.all(color: MyColor.grey7D, width: 1.5)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        selectedCategories.isEmpty
                            ? Expanded(
                                child: Container(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 2.w),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      regularDynamic('Select Categories*',
                                          textColor: MyColor.grey75,
                                          textSize: 15.sp),
                                    ],
                                  ),
                                ),
                              )
                            : Expanded(
                                child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    physics: const BouncingScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: selectedCategories.length,
                                    itemBuilder: (context, index) => Center(
                                          child: Container(
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 1.w),
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 1.w),
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(1.w),
                                                color: MyColor.blueFF,
                                                border: Border.all(
                                                    color: MyColor.blueD7,
                                                    width: 1.5)),
                                            child: regularDynamic(
                                                selectedCategories[index].name),
                                          ),
                                        )),
                              ),
                        Visibility(
                          visible: false,
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: 1.w),
                            child: flatButton("Create New",
                                () => {Get.back(), createCategory()},
                                width: 26.w,
                                height: 4.h,
                                fontSize: 15.sp,
                                textColor: MyColor.white,
                                bgColor: MyColor.grey75,
                                borderRadius: 2.w),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(2.w),
                                  bottomRight: Radius.circular(2.w)),
                              color: MyColor.grey7D,
                              border: Border.all(
                                  color: MyColor.grey7D, width: 1.5)),
                          width: 10.w,
                          height: 6.h,
                          child: const Icon(Icons.arrow_drop_down_outlined),
                        )
                      ],
                    )),
              ),
      ),
    ],
  );
}

Widget selectUnit(
    {context,
    units,
    required RxString selectedUnit,
    required TextEditingController unitText}) {
  return Obx(
    () => InkWell(
      onTap: () {
        showUnitSelectionDialog(
            context: context,
            units: units,
            onUnitSelected: (e) {
              selectedUnit.value = e;
            });
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: addDetailRow('Unit*', unitText,
                keyboardType: TextInputType.number, onChange: (e) {
              selectedUnit.refresh();
            }),
          ),
          Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              margin: EdgeInsets.symmetric(horizontal: 2.w),
              decoration: BoxDecoration(
                  color: MyColor.grey7D,
                  borderRadius: BorderRadius.circular(2.w)),
              height: 6.h,
              child: Row(
                children: [
                  regularDynamic(selectedUnit.value.isEmpty
                      ? 'Select Unit'
                      : selectedUnit),
                  const Icon(Icons.arrow_drop_down_outlined)
                ],
              )),
          Visibility(
            visible: selectedUnit.value.isNotEmpty && unitText.text.isNotEmpty,
            child: Expanded(
              child: Row(
                children: [
                  boldDynamic('=', textSize: 20.sp),
                  Expanded(
                      child: Container(
                    margin: EdgeInsets.only(left: 2.w),
                    height: 6.h,
                    decoration: BoxDecoration(
                        color: MyColor.grey7D,
                        borderRadius: BorderRadius.circular(2.w)),
                    child: Center(
                        child: mediumDynamic(
                            '${unitText.text}${selectedUnit.value}',
                            textSize: 16.sp)),
                  )),
                ],
              ),
            ),
          )
        ],
      ),
    ),
  );
}

Widget selectProductType(
    {context, productTypes, required RxString selectedProductType}) {
  return Obx(
    () => InkWell(
      onTap: () {
        showProductTypeSelectionDialog(
            context: context,
            productTypes: productTypes,
            onProductTypeSelected: (e) {
              selectedProductType.value = e;
            });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Visibility(
            visible: selectedProductType.value.isNotEmpty,
            child: mediumDynamic('Selected Product Type*',
                textColor: MyColor.grey5C, textSize: 15.sp),
          ),
          Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              margin: EdgeInsets.only(bottom: 2.w),
              decoration: BoxDecoration(
                  border: Border.all(color: MyColor.grey7D),
                  color: MyColor.white,
                  borderRadius: BorderRadius.circular(2.w)),
              height: 6.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  regularDynamic(selectedProductType.value.isEmpty
                      ? 'Select Product Type'
                      : selectedProductType),
                  const Icon(Icons.arrow_drop_down_outlined)
                ],
              )),
        ],
      ),
    ),
  );
}

Widget addDetailRow(title, textController,
    {keyboardType, maxLines = 1, enable, onChange, onRemove}) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 2.w),
    child: Row(
      children: [
        Expanded(
          child: textField(
              enable: enable,
              fontSize: 14.sp,
              maxLines: maxLines,
              textController: textController,
              labelText: title,
              keyboardType: keyboardType,
              onChange: onChange,
              textInputAction: TextInputAction.next),
        ),
        Visibility(
          visible: onRemove != null,
          child: InkWell(
            onTap: onRemove,
            child: Container(
              width: 8.w,
              height: 8.w,
              margin: EdgeInsets.only(left: 2.w),
              decoration: BoxDecoration(
                  color: MyColor.grey5C,
                  borderRadius: BorderRadius.circular(5.w)),
              child: const Icon(
                Icons.remove,
                color: MyColor.white,
              ),
            ),
          ),
        )
      ],
    ),
  );
}

void showCategorySelectionDialog({
  required BuildContext context,
  required List<Category> categories,
  required List<Category> selectedCategoryIds,
  required void Function(List<Category> selectedIds) onSelected,
}) {
  List<Category> tempSelectedIds = List.from(selectedCategoryIds);

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: MyColor.white,
        title: mediumDynamic("Select Categories",
            textColor: MyColor.black, textSize: 16.sp),
        content: StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              child: ListBody(
                children: categories.map((category) {
                  return CheckboxListTile(
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 0.0, horizontal: 2.w),
                    title: regularDynamic(category.name ?? '',
                        textSize: 15.sp, textColor: MyColor.grey75),
                    value: tempSelectedIds.contains(category),
                    onChanged: (isChecked) {
                      setState(() {
                        if (isChecked == true) {
                          tempSelectedIds.add(category);
                        } else {
                          tempSelectedIds.remove(category);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            );
          },
        ),
        actions: [
          flatButton("CANCEL", () => {Get.back()},
              width: 22.w,
              fontSize: 16.sp,
              textColor: MyColor.grey5C,
              bgColor: MyColor.greyFA,
              borderRadius: 2.w,
              borderColor: MyColor.grey7D),
          flatButton("DONE", () => {onSelected(tempSelectedIds), Get.back()},
              width: 22.w,
              fontSize: 16.sp,
              textColor: MyColor.white,
              bgColor: MyColor.black,
              borderColor: MyColor.black,
              borderRadius: 2.w),
        ],
      );
    },
  );
}

void showUnitSelectionDialog({
  required BuildContext context,
  required List<String> units,
  required void Function(String selectedUnit) onUnitSelected,
}) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: MyColor.white,
      title: mediumDynamic("Select Unit",
          textColor: MyColor.black, textSize: 16.sp),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: units.length,
          itemBuilder: (context, index) {
            final unit = units[index];
            return ListTile(
              // contentPadding:
              // EdgeInsets.symmetric(vertical: 0.0, horizontal: 2.w),
              title: regularDynamic(unit,
                  textSize: 15.sp, textColor: MyColor.grey75),
              onTap: () {
                Navigator.of(context).pop(); // Close the dialog
                onUnitSelected(unit); // Callback with the selected unit
              },
            );
          },
        ),
      ),
      actions: [
        flatButton("CANCEL", () => {Get.back()},
            width: 22.w,
            fontSize: 16.sp,
            textColor: MyColor.grey5C,
            bgColor: MyColor.greyFA,
            borderRadius: 2.w,
            borderColor: MyColor.grey7D),
      ],
    ),
  );
}

void showProductTypeSelectionDialog({
  required BuildContext context,
  required List<String> productTypes,
  required void Function(String selectedUnit) onProductTypeSelected,
}) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: MyColor.white,
      title: mediumDynamic("Select Product Type",
          textColor: MyColor.black, textSize: 16.sp),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: productTypes.length,
          itemBuilder: (context, index) {
            final unit = productTypes[index];
            return ListTile(
              // contentPadding:
              // EdgeInsets.symmetric(vertical: 0.0, horizontal: 2.w),
              title: regularDynamic(unit,
                  textSize: 15.sp, textColor: MyColor.grey75),
              onTap: () {
                Navigator.of(context).pop(); // Close the dialog
                onProductTypeSelected(unit); // Callback with the selected unit
              },
            );
          },
        ),
      ),
      actions: [
        flatButton("CANCEL", () => {Get.back()},
            width: 22.w,
            fontSize: 16.sp,
            textColor: MyColor.grey5C,
            bgColor: MyColor.greyFA,
            borderRadius: 2.w,
            borderColor: MyColor.grey7D),
      ],
    ),
  );
}
