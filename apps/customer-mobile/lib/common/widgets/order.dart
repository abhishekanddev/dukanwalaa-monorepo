import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/model/order.dart';
import 'package:dukannwalaa/routes/routes.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/date.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

Widget orderRow(
  Order? order,
) {
  return InkWell(
    onTap: () => Get.toNamed(Routes.orderDetail, arguments: {'order': order}),
    child: Card(
      margin: EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2.w),
          side: const BorderSide(width: 1, color: MyColor.grey7D)),
      color: MyColor.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              border: Border.all(color: MyColor.grey7D, width: 1),
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(2.w),
                  topRight: Radius.circular(2.w)),
              color: MyColor.greyFA,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12.w,
                      height: 12.w,
                      decoration: BoxDecoration(
                          color: MyColor.white,
                          borderRadius: BorderRadius.circular(6.w)),
                      child: Icon(
                        Icons.local_grocery_store,
                        color: MyColor.grey7D,
                        size: 8.w,
                      ),
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        mediumDynamic(
                            'Order #..${order?.id?.substring(order.id!.length - 8, order.id!.length)}'
                                .toUpperCase(),
                            textColor: MyColor.black1B,
                            textSize: 15.sp),
                        SizedBox(
                          height: .5.w,
                        ),
                        regularDynamic('Total Amount - ₹${order?.totalAmount}',
                            textColor: MyColor.grey75, textSize: 14.sp),
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  width: 5.w,
                ),
                _orderStatus(order?.orderStatus ?? ''),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(2.w),
                    bottomRight: Radius.circular(2.w))),
            padding: EdgeInsets.all(1.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                regularDynamic('${order?.products?.length} items',
                    textSize: 14.sp, textColor: MyColor.grey75),
                regularDynamic(
                    '----------------------------------------------------------------------------------------------',
                    maxLines: 1,
                    textSize: 17.sp,
                    textColor: MyColor.greyF0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    regularDynamic(
                        'Placed on ${toDateFromTimeStamp(order?.createdAt ?? 0, format: 'EE, dd MMM yy, hh:mm a').toLowerCase()}',
                        textSize: 14.sp,
                        textColor: MyColor.grey75),
                    boldDynamic('View details >',
                        textSize: 14.sp, textColor: MyColor.green48),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _orderStatus(status) {
  Color bgColor = MyColor.greyEB;
  Color textColor = MyColor.grey9B;

  if ([
    StringConstant.orderAwaitingConfirmation,
    StringConstant.orderInProgress,
    StringConstant.orderPacked,
    StringConstant.orderOutForDelivery,
  ].contains(status)) {
    bgColor = MyColor.green3E;
    textColor = MyColor.white;
  } else if (StringConstant.orderCompleted == status) {
    bgColor = MyColor.greyEB;
    textColor = MyColor.green3E;
  }

  return Flexible(
    child: Container(
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
          border: Border.all(color: bgColor, width: 1),
          color: bgColor,
          borderRadius: BorderRadius.circular(1.w)),
      child: semiBoldDynamic(getOrderStatusName(status),
          maxLines: 2,
          textAlign: TextAlign.center,
          textColor: textColor,
          textSize: 14.sp,
          textOverFlow: TextOverflow.ellipsis),
    ),
  );
}

Widget rowOrderProduct(Products product) => Container(
      padding: EdgeInsets.all(2.w),
      child: InkWell(
        onTap: () => Get.toNamed(Routes.product, arguments: {'id': product.id}),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          // crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  mediumDynamic('${product.quantity}x', textSize: 16.sp),
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1.h),
                        border: Border.all(color: MyColor.greyF0)),
                    child: loadNetworkImage(
                        height: 15.w,
                        width: 15.w,
                        url: product.image ?? '',
                        boxFit: BoxFit.scaleDown),
                  ),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        mediumDynamic(product.name,
                            textColor: MyColor.black,
                            maxLines: 2,
                            textSize: 14.sp,
                            textAlign: TextAlign.start),
                        regularDynamic(product.unit??'1')
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 3.w,
            ),
            boldDynamic('₹${product.discountPrice}',
                textSize: 15.sp, textColor: MyColor.black),
          ],
        ),
      ),
    );
