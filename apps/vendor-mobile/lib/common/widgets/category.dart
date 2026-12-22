import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/model/categories.dart';
import 'package:vendor/utils/custom_image_widgets.dart';
import 'package:vendor/utils/popup_menu_utility.dart';
import 'package:vendor/utils/utility.dart';

categoryRow(Category category, toggleCategoryStatus, handleMenuSelection,onEditCategory) {
  return InkWell(
    onTap: ()=>onEditCategory(category.id),
    child: Card(
      color: MyColor.white,
      child: Container(
        margin: EdgeInsets.all(1.w),
        padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: .5.w),
        child: Row(
          children: [
            loadNetworkImage(
                url: category.imageUrl ?? '',
                width: 20.w,
                height: 20.w,
                boxFit: BoxFit.scaleDown),
            SizedBox(width: 1.w),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  mediumDynamic(category.name,
                      textSize: 15.sp,
                      textAlign: TextAlign.start,
                      maxLines: 2,
                      textOverFlow: TextOverflow.ellipsis,
                      textColor: MyColor.black1B),

                  // SizedBox(height: 1.w),
                  // regularDynamic(category.totalProducts,
                  //     textSize: 15.sp, textColor: MyColor.black1B),
                  SizedBox(height: 1.w),
                  mediumDynamic(category.isActive == true ? 'Active' : 'Hidden',
                      textSize: 15.sp,
                      textColor: category.isActive == true
                          ? MyColor.green616
                          : MyColor.red40),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Transform.scale(
                  scale: 0.75,
                  child: Switch.adaptive(
                      value: category.isActive == true,
                      onChanged: (res) {
                        toggleCategoryStatus(category, res);
                      },
                      activeColor: MyColor.white,
                      activeTrackColor: MyColor.green616,
                      inactiveThumbColor: MyColor.grey7D,
                      inactiveTrackColor: MyColor.grey5C),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.share,
                        size: 6.w,
                      ),
                      onPressed: () async {
                        final String message =
                            'Check out this category: dukanwalaa://app/category/${category.id}';
                        // final String url = 'https://wa.me/+918318627817?text=${Uri.encodeComponent(message)}';
                        // await launchUrl(Uri.parse(url));
                        shareText(message);
                      },
                    ),
                    PopupMenuUtility.buildPopupMenuButton(
                        onSelected: (name) =>
                            handleMenuSelection(name, category.id),
                        menuItems: PopupMenuUtility.categoryMenuItems)
                  ],
                ),
              ],
            )
          ],
        ),
      ),
    ),
  );
}
