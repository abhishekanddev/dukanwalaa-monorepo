import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/model/product.dart';
import 'package:dukannwalaa/repository/cart_repository.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/alert_box.dart';
import 'package:dukannwalaa/utility/controller.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/type_converter.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

Widget productAddRemoveCard(bool isAddedInCart,
    Function(int qty, String action) updateProduct, int qty) {
  return Container(
    width: 22.w,
    height: 4.h,
    decoration: BoxDecoration(
        color: isAddedInCart && qty.isGreaterThan(0)
            ? MyColor.green616
            : MyColor.white,
        borderRadius: BorderRadius.all(Radius.circular(1.5.w)),
        border: Border.all(color: MyColor.green616)),
    child: isAddedInCart && qty.isGreaterThan(0)
        ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
                Expanded(
                  child: InkWell(
                    onTap: () =>
                        updateProduct(qty + 1, StringConstant.cartUpdate),
                    child: Icon(
                      Icons.add,
                      size: 7.w,
                      color: MyColor.white,
                    ),
                  ),
                ),
                Center(
                    child: regularDynamic(qty.toString(),
                        textColor: MyColor.white, textSize: 15.sp)),
                Expanded(
                  child: InkWell(
                      onTap: () => qty == 1
                          ? alertBoxConfirmation(
                              title: 'Confirm Delete?',
                              yes: () =>
                                  updateProduct(qty, StringConstant.cartDelete))
                          : updateProduct(qty - 1, StringConstant.cartUpdate),
                      child: Icon(
                        qty == 1 ? Icons.delete : Icons.remove,
                        size: 7.w,
                        color: MyColor.white,
                      )),
                )
              ])
        : Center(
            child: InkWell(
                onTap: () => updateProduct(1, StringConstant.cartInsert),
                child: SizedBox(
                  width: 18.w,
                  height: 3.h,
                  child: Center(
                    child: mediumDynamic('ADD',
                        textSize: 16.sp, textColor: MyColor.green616),
                  ),
                ))),
  );
}

Widget productAddRemoveCardBig(bool isAddedInCart,
    Function(int qty, String action) updateProduct, int qty) {
  return Container(
    width: 30.w,
    height: 5.h,
    padding: EdgeInsets.symmetric(horizontal: 2.w),
    decoration: BoxDecoration(
        color: MyColor.green616,
        borderRadius: BorderRadius.all(Radius.circular(3.w))),
    child: isAddedInCart && qty.isGreaterThan(0)
        ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
                InkWell(
                  onTap: () =>
                      updateProduct(qty + 1, StringConstant.cartUpdate),
                  child: Icon(
                    Icons.add,
                    size: 6.w,
                    color: MyColor.white,
                  ),
                ),
                Center(
                    child: regular16(qty.toString(), textColor: MyColor.white)),
                InkWell(
                    onTap: () => qty == 1
                        ? alertBoxConfirmation(
                            title: 'Confirm Delete?',
                            yes: () =>
                                updateProduct(qty, StringConstant.cartDelete))
                        : updateProduct(qty - 1, StringConstant.cartUpdate),
                    child: Icon(
                      qty == 1 ? Icons.delete : Icons.remove,
                      size: 6.w,
                      color: MyColor.white,
                    ))
              ])
        : Center(
            child: InkWell(
                onTap: () => updateProduct(1, StringConstant.cartInsert),
                child: SizedBox(
                  width: 30.w,
                  height: 5.h,
                  child: Center(
                    child: boldDynamic('Add to Cart',
                        textSize: 15.sp, textColor: MyColor.white),
                  ),
                ))),
  );
}

Widget gridViewProduct(
  Product product,
  Function(int qty, String action) updateProduct,
) {
  var cartRepository = CartRepository();
  return FutureBuilder<Cart?>(
    future: cartRepository.getCartById(product.id ?? ''),
    builder: (context, snapshot) {
      return InkWell(
        onTap: () => Get.toNamed(Routes.product, arguments: {
          'id': product.id,
          'isAddedInCart': (snapshot.data != null ? true : false),
          'cartQty': snapshot.data?.quantity ?? 0
        }),
        child: Card(
          margin: EdgeInsets.all(1.w),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(1.w))),
          color: MyColor.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 10.h,
                child: Stack(
                  children: [
                    Visibility(
                      visible: doubleStringToInt(product.offPercentage)
                          .isGreaterThan(0), // if product has discount
                      child: Center(
                        child: loadNetworkImage(
                            height: 10.h,
                            url: product.images?.firstOrNull ?? '',
                            boxFit: BoxFit.fitWidth),
                      ),
                    ),
                    Container(
                      width: 13.w,
                      height: 3.h,
                      decoration: BoxDecoration(
                          color: MyColor.black.withOpacity(.6),
                          borderRadius:
                              BorderRadius.only(topLeft: Radius.circular(1.w))),
                      child: Center(
                        child: regularDynamic(
                            '${doubleStringToInt(product.offPercentage)}% OFF',
                            textColor: MyColor.white,
                            textSize: 14.sp),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: mediumDynamic(product.name,
                    textColor: MyColor.black, maxLines: 2, textSize: 15.sp),
              ),
              SizedBox(
                height: 1.h,
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        boldDynamic('₹${product.discountPrice} ',
                            textSize: 16.sp, textColor: MyColor.black),
                        regularDynamic('${product.price}',
                            textColor: MyColor.black3D,
                            textSize: 13.sp,
                            textDecoration: TextDecoration.lineThrough),
                      ],
                    ),
                    productAddRemoveCard(
                        snapshot.hasData ? snapshot.data != null : false,
                        updateProduct,
                        snapshot.hasData ? snapshot.data?.quantity ?? 0 : 0)
                  ],
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget dashboardItemProductView(
  Product product,
  Function(int qty, String action) updateProduct,
) {
  var cartRepository = CartRepository();
  return FutureBuilder<Cart?>(
    future: cartRepository.getCartById(product.id ?? ''),
    builder: (context, snapshot) {
      return InkWell(
        onTap: () => Get.toNamed(Routes.product, arguments: {
          'id': product.id,
          'isAddedInCart': (snapshot.data != null ? true : false),
          'cartQty': snapshot.data?.quantity ?? 0
        })?.whenComplete(
          () {
            getDashboardController().update();
          },
        ),
        child: SizedBox(
          width: deviceWidth() * .45,
          child: Card(
            margin: EdgeInsets.all(1.w),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(1.w))),
            color: MyColor.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 13.h,
                  child: Stack(
                    children: [
                      Center(
                        child: loadNetworkImage(
                            // height: 10.h,
                            url: product.mainImageUrl ?? '',
                            boxFit: BoxFit.fill),
                      ),
                      Visibility(
                        visible: product.offPercentage!='0.0',
                        child: Container(
                          width: 13.w,
                          height: 2.5.h,
                          decoration: BoxDecoration(
                              color: MyColor.red40.withOpacity(.8),
                              borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(1.w))),
                          child: Center(
                            child: regularDynamic(
                                '${doubleStringToInt(product.offPercentage)}% OFF',
                                textColor: MyColor.white,
                                textSize: 13.sp),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                SizedBox(
                  height: 1.w,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: mediumDynamic(product.name,
                      textColor: MyColor.black,
                      maxLines: 2,
                      textSize: 14.sp,
                      textAlign: TextAlign.start),
                ),
                SizedBox(
                  height: 1.w,
                ),
                const Spacer(),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                boldDynamic('₹${product.discountPrice} ',
                                    textSize: 15.sp, textColor: MyColor.black),
                                Visibility(
                                  visible: product.offPercentage!='0.0',
                                  child: regularDynamic('${product.price}',
                                      textColor: MyColor.black3D,
                                      textSize: 12.sp,
                                      textDecoration: TextDecoration.lineThrough),
                                ),
                              ],
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: boldDynamic(product.unit,
                                  textSize: 13.sp, textColor: MyColor.grey46),
                            )
                          ],
                        ),
                      ),
                      Visibility(
                          visible: product.stock == 0,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 1.w),
                            height: 4.h,
                            decoration: BoxDecoration(
                              color: MyColor.grey7D,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(1.5.w)),
                            ),
                            child: Center(
                              child: regularDynamic('Out of stock',
                                  textSize: 14.sp, textColor: MyColor.black),
                            ),
                          )),
                      Visibility(
                        visible: product.stock != 0,
                        child: productAddRemoveCard(
                            snapshot.hasData ? snapshot.data != null : false,
                            updateProduct,
                            snapshot.hasData
                                ? snapshot.data?.quantity ?? 0
                                : 0),
                      )
                    ],
                  ),
                ),
                SizedBox(
                  height: 1.w,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
