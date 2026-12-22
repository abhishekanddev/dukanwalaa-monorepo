import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/model/dashboard_items.dart';
import 'package:vendor/model/product.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/custom_image_widgets.dart';
import 'package:vendor/utils/popup_menu_utility.dart';

productRow(Product product, toggleProductStatus, handleMenuSelection,
    {editProduct,updateProductCategory}) {
  return InkWell(
    onTap: ()=>editProduct(product.id),
    child: Container(
      margin: EdgeInsets.all(1.w),
      padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: .5.w),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(1.w),
                child: loadNetworkImage(
                    url: product.mainImageUrl ?? '',
                    width: 20.w,
                    height: 20.w,
                    boxFit: BoxFit.scaleDown),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    mediumDynamic(product.name,
                        textSize: 14.sp,
                        textAlign: TextAlign.start,
                        maxLines: 2,
                        textOverFlow: TextOverflow.ellipsis,
                        textColor: MyColor.black1B),
                    Row(
                      children: [
                        semiBoldDynamic('₹${product.discountPrice}',
                            textSize: 15.sp, textColor: MyColor.black1B),
                        SizedBox(width: 1.w),
                        lightDynamic(product.price,
                            strikeThrough: true, textColor: MyColor.black1B),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 1.w),
                          width: 1.5.w,
                          height: 1.5.w,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(1.w),
                              color: MyColor.grey5C),
                        ),
                        regularDynamic(product.unit,
                            textSize: 14.sp, textColor: MyColor.black1B),
                      ],
                    ),
                    regularDynamic('GST- ${product.taxRate}%'),
                    // regularDynamic('Shelf Life- ${product.attributes?['Shelf Life']}')
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.share,
                          size: 6.w,
                        ),
                        onPressed: () {},
                      ),
                      Visibility(
                        visible: handleMenuSelection != null,
                        child: PopupMenuUtility.buildPopupMenuButton(
                          menuItems: PopupMenuUtility.defaultMenuItems,
                          onSelected: (name) => handleMenuSelection(name, product.id),
                        ),
                      ),
                    ],
                  ),
                  Visibility(
                    visible: toggleProductStatus != null,
                    child: Row(
                      children: [
                        mediumDynamic(product.isActive == true ? 'Active' : 'Hidden',
                            textSize: 15.sp,
                            textColor: product.isActive == true
                                ? MyColor.green616
                                : MyColor.red40),
                        Transform.scale(
                          scale: 0.75,
                          child: Switch.adaptive(
                              value: product.isActive == true,
                              onChanged: (res) {
                                toggleProductStatus(product, res);
                              },
                              activeColor: MyColor.white,
                              activeTrackColor: MyColor.green616,
                              inactiveThumbColor: MyColor.grey7D,
                              inactiveTrackColor: MyColor.grey5C),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            ],
          ),
          Visibility(
            visible: updateProductCategory!=null,
            child: Row(
              children: [
                buildCategoryNames(product),
                IconButton(onPressed: (){
                  updateProductCategory(product);
                }, icon: const Icon(Icons.edit,color: MyColor.blue5B,))
              ],
            ),
          )
        ],
      ),
    ),
  );
}

Widget buildCategoryNames(Product product) {
  final categoryIds = product.categoryIds;

  if (categoryIds == null || categoryIds.isEmpty) {
    return const SizedBox.shrink(); // Return an empty widget if no categories
  }

  final categoryNames = <String>[];
  for (final categoryId in categoryIds) {
    late final String? categoryName;
    try {
       categoryName = CacheManager().readCategoryNameById(categoryId);
    }catch(e){
      categoryName = null;
    }
    if (categoryName != null) {
      categoryNames.add(categoryName);
    }
  }

  if (categoryNames.isEmpty) {
    return const SizedBox.shrink(); // Return an empty widget if no names found
  }

  return Expanded(
    child: regularDynamic(
      categoryNames.join(', '), // Join the names with a comma and space
      maxLines: 1,
    ),
  );
}

Widget dashboardProductRow({
  required Product product,
  required Rx<DashboardProduct> dashboardProduct,
}) {
  return Obx(
    () => CheckboxListTile(
      title: Row(
        children: [
          loadNetworkImage(
            url: product.mainImageUrl ?? '',
            width: 15.w,
            height: 15.w,
            boxFit: BoxFit.scaleDown,
          ),
          SizedBox(width: 1.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                mediumDynamic(
                  product.name,
                  textSize: 14.sp,
                  textAlign: TextAlign.start,
                  maxLines: 2,
                  textOverFlow: TextOverflow.ellipsis,
                  textColor: MyColor.black1B,
                ),
                Row(
                  children: [
                    semiBoldDynamic(
                      '₹${product.discountPrice}',
                      textSize: 15.sp,
                      textColor: MyColor.black1B,
                    ),
                    SizedBox(width: 1.w),
                    lightDynamic(
                      product.price,
                      strikeThrough: true, textSize: 14.sp,
                      textColor: MyColor.black1B,
                    ),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 1.w),
                      width: 1.5.w,
                      height: 1.5.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1.w),
                        color: MyColor.grey5C,
                      ),
                    ),
                    regularDynamic(
                      product.unit,
                      textSize: 14.sp,
                      textColor: MyColor.black1B,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      value:
          isProductSelected(dashboardProduct.value.products ?? [], product.id),
      onChanged: (bool? value) {
        final products = dashboardProduct.value.products ?? [];
        if (value == true &&
            !isProductSelected(
                dashboardProduct.value.products ?? [], product.id)) {
          products.add(product);
        } else if (value == false &&
            isProductSelected(
                dashboardProduct.value.products ?? [], product.id)) {
          products.remove(product);
        }
        dashboardProduct.value.products =
            products; // Reassign the updated list.
        dashboardProduct.refresh();
      },
    ),
  );
}

bool isProductSelected(List<Product> products, id) {
  for (var element in products) {
    if (element.id == id) {
      return true;
    }
  }
  return false;
}
