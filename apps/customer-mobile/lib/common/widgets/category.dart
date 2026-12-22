import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/model/categories.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

Widget category(Category category) {
  return InkWell(
    onTap: () => Get.toNamed(Routes.category,
        arguments: {'title': category.name, 'id': category.id ?? ''}),
    child: Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2.w),
          side: const BorderSide(width: 1, color: MyColor.greenB2 )),
      color: MyColor.greenED,
      child: Column(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              // width: 25.w,
              // height: 25.w,
              child: loadNetworkImage(
                  url: category.imageUrl ?? '', boxFit: BoxFit.scaleDown),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: semiBoldDynamic(category.name ?? '',
                textSize: 13.sp,
                maxLines: 2,
                textColor: MyColor.green3C,
                textOverFlow: TextOverflow.ellipsis,
                textAlign: TextAlign.center),
          ),
        ],
      ),
    ),
  );
}
