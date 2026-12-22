import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/order.dart';
import 'package:dukannwalaa/common/widgets/text_fields.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/order_detail.dart';
import 'package:dukannwalaa/model/coupon.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/date.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class OrderDetail extends GetView<OrderDetailController> {
  const OrderDetail({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColor.greyF6,
      appBar: appBar('Order Summary', centerTitle: false),
      body: SafeArea(
        child: GetBuilder<OrderDetailController>(builder: (controller) {
          return controller.updateLoader
              ? loadingScreen()
              : Container(
                  padding: EdgeInsets.all(2.w),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        orderStatus(controller.order.orderStatus),
                        // _cancelOrder(),
                        // _address(),

                        _items(),
                        _couponDetail(),
                        _billDetails(),
                        _orderDetails(),
                        _cancelOrder(),
                        SizedBox(
                          height: 10.h,
                        ),
                      ],
                    ),
                  ),
                );
        }),
      ),
    );
  }

  Widget _items() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      color: MyColor.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(1.h),
            child: mediumDynamic(
                '${controller.order.products?.length} items in this order',
                textColor: MyColor.black,
                textSize: 16.sp),
          ),
          Flexible(
            fit: FlexFit.loose,
            child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) =>
                    rowOrderProduct(controller.order.products![index]),
                itemCount: controller.order.products?.length),
          )
        ],
      ),
    );
  }

  Widget _couponDetail() {
    if (controller.order.coupon?.code == null ||
        controller.order.coupon!.code.isEmpty) {
      return const SizedBox(); // Don't show if no coupon applied
    }

    return Container(
      margin: EdgeInsets.only(top: 3.w),
      width: double.infinity,
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: MyColor.blueEC,
        borderRadius: BorderRadius.circular(2.h),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Coupon applied header row

          mediumDynamic('Coupon Applied : ${controller.order.coupon?.code}',
              textColor: MyColor.black, textSize: 15.sp),

          SizedBox(height: 1.h),

          // Free product list if exists
          if (controller.order.coupon?.rewardProductId?.isNotEmpty == true) ...{
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _freeProductCartRow(controller.order.coupon!),
              ],
            )
          } else
            Container(
              padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 2.w),
              decoration: BoxDecoration(
                color: MyColor.greenLight.withOpacity(0.1),
                borderRadius: BorderRadius.circular(1.5.h),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left side — Coupon name
                  regularDynamic(
                    'Coupon (${controller.order.coupon?.code ?? ""})',
                    textColor: Colors.green,
                    textSize: 15.sp,
                  ),

                  // Right side — Amount or Free Product
                  regularDynamic(
                    '- ₹${controller.order.coupon!.discountAmount}',
                    textSize: 15.sp,
                    textColor: Colors.green,
                  ),
                ],
              ),
            )
        ],
      ),
    );
  }

  Widget _freeProductCartRow(Coupon coupon) {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: MyColor.green5A.withOpacity(0.05),
        borderRadius: BorderRadius.circular(2.w),
      ),
      child: Row(
        children: [
          loadNetworkImage(
            url: coupon.rewardProductImage ?? '',
            height: 10.w,
            width: 10.w,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                boldDynamic(coupon.rewardProductName ?? 'Free Item',
                    textSize: 14.sp, textColor: MyColor.green5A),
                SizedBox(height: .5.h),
                lightDynamic('Congratulations! You’ve unlocked a free item.',
                    textSize: 12.sp, textColor: MyColor.grey46),
              ],
            ),
          ),
          Icon(Icons.card_giftcard, color: MyColor.green5A, size: 6.w),
        ],
      ),
    );
  }

  Widget _cancelOrder() {
    return Visibility(
      visible: controller.order.orderStatus ==
              StringConstant.orderAwaitingConfirmation ||
          controller.order.orderStatus == StringConstant.orderInProgress,
      child: Container(
        width: double.infinity,
        color: MyColor.white,
        padding: EdgeInsets.symmetric(vertical: 5.w, horizontal: 2.w),
        margin: EdgeInsets.symmetric(vertical: 3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                controller.isCancelVisible.value =
                    !controller.isCancelVisible.value;
              },
              child: regularDynamic('Cancel Order',
                  textColor: MyColor.primaryColorBlue),
            ),
            Obx(() => Visibility(
                  visible: controller.isCancelVisible.value,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      textField(
                          labelText: 'Enter reason for cancel order',
                          textController:
                              controller.cancelReasonTextController),
                      SizedBox(height: 2.h),
                      flatButtonMedium(
                          'Submit', () => {controller.cancelOrder()},
                          height: 4.h,
                          borderColor: MyColor.red49,
                          fontSize: 15.sp,
                          width: 25.w,
                          bgColor: MyColor.greyFC,
                          textColor: MyColor.red49)
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _billDetails() {
    return Container(
      color: MyColor.white,
      padding: EdgeInsets.symmetric(vertical: 5.w, horizontal: 2.w),
      margin: EdgeInsets.symmetric(vertical: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          boldDynamic('Bill Details',
              textColor: MyColor.black, textSize: 17.sp),
          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              regularDynamic('Items Total',
                  textColor: MyColor.grey46, textSize: 15.sp),
              regularDynamic('₹${controller.order.subTotal}',
                  textSize: 15.sp, textColor: MyColor.grey46),
            ],
          ),
          SizedBox(
            height: 1.h,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              mediumDynamic('Product Discount',
                  textSize: 15.sp, textColor: MyColor.blueD5),
              mediumDynamic(
                  controller.order.discount == null
                      ? 'Free'
                      : '-₹${controller.order.discount ?? ''}',
                  textSize: 15.sp,
                  textColor: controller.order.deliveryCharge == null
                      ? MyColor.green616
                      : MyColor.grey46),
            ],
          ),
          SizedBox(
            height: 1.h,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              regularDynamic('Delivery Charges',
                  textColor: MyColor.grey46, textSize: 15.sp),
              regularDynamic(
                  controller.order.deliveryCharge == null ||
                          controller.order.deliveryCharge == 0
                      ? 'Free'
                      : '+₹${controller.order.deliveryCharge}',
                  textSize: 15.sp,
                  textColor: controller.order.deliveryCharge == null ||
                          controller.order.deliveryCharge == 0
                      ? MyColor.green616
                      : MyColor.grey46),
            ],
          ),
          SizedBox(
            height: 1.5.h,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              regularDynamic('Platform Fee',
                  textColor: MyColor.grey46, textSize: 15.sp),
              regularDynamic(
                  controller.order.platformFee == null ||
                          controller.order.platformFee == 0
                      ? 'Free'
                      : '+₹${controller.order.platformFee}',
                  textSize: 15.sp,
                  textColor: controller.order.platformFee == null ||
                          controller.order.platformFee == 0
                      ? MyColor.green616
                      : MyColor.grey46),
            ],
          ),

          // Coupon Discount Row — only when applied
          if (controller.order.coupon?.code != "" &&
              controller.order.coupon != null) ...[
            SizedBox(height: 1.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                regularDynamic(
                  'Coupon (${controller.order.coupon?.code})',
                  textColor: Colors.green,
                  textSize: 15.sp,
                ),
                controller.order.coupon!.discountType == 'free_product'
                    ? regularDynamic(
                        'Free Product Added 🎁',
                        textSize: 15.sp,
                        textColor: Colors.green,
                      )
                    : regularDynamic(
                        '- ₹${controller.order.coupon!.discountAmount}',
                        textSize: 15.sp,
                        textColor: Colors.green,
                      ),
              ],
            ),
          ],

          const Divider(color: MyColor.whiteF2),
          SizedBox(
            height: 1.5.h,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              boldDynamic('Bill Total',
                  textColor: MyColor.black, textSize: 17.sp),
              boldDynamic('₹${controller.order.totalAmount}',
                  textColor: MyColor.black, textSize: 17.sp),
            ],
          ),
        ],
      ),
    );
  }

  Widget _orderDetails() {
    return Container(
      width: double.infinity,
      color: MyColor.white,
      padding: EdgeInsets.symmetric(vertical: 5.w, horizontal: 2.w),
      margin: EdgeInsets.symmetric(vertical: 3.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          boldDynamic('Order Details',
              textColor: MyColor.black, textSize: 17.sp),
          SizedBox(height: 1.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              mediumDynamic('Order id',
                  textColor: MyColor.grey81, textSize: 15.sp),
              SizedBox(
                height: 1.w,
              ),
              regularDynamic('${controller.order.id}'.toUpperCase(),
                  textSize: 14.sp, textColor: MyColor.black),
            ],
          ),
          SizedBox(
            height: 2.h,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              mediumDynamic('Payment',
                  textColor: MyColor.grey81, textSize: 15.sp),
              SizedBox(
                height: 1.w,
              ),
              regularDynamic('COD', textSize: 14.sp, textColor: MyColor.black),
            ],
          ),
          SizedBox(
            height: 2.h,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              mediumDynamic('Deliver to',
                  textColor: MyColor.grey81, textSize: 15.sp),
              SizedBox(
                height: 1.w,
              ),
              regularDynamic('${controller.order.address?.replaceAll('@', '')}',
                  textSize: 14.sp, textColor: MyColor.black),
            ],
          ),
          SizedBox(
            height: 2.h,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              mediumDynamic('Order placed',
                  textColor: MyColor.grey81, textSize: 15.sp),
              SizedBox(
                height: 1.w,
              ),
              regularDynamic(
                  'placed on ${toDateFromTimeStamp(controller.order.createdAt ?? 0, format: 'EE, dd MMM yy, hh:mm a')}',
                  textSize: 14.sp,
                  textColor: MyColor.black),
            ],
          ),
        ],
      ),
    );
  }

  Widget orderStatus(status) {
    String statusName = getOrderStatusName(status);
    String title = '';
    String subTitle = '';
    Color textColor = MyColor.green3E;
    Widget? icon = Icon(Icons.check_circle, color: MyColor.green3E, size: 5.w);

    if (StringConstant.orderInProgress == status ||
        StringConstant.orderPacked == status) {
      title = 'Order ${statusName.toLowerCase()}';
      subTitle = statusName.toLowerCase();
      icon = Icon(Icons.telegram_sharp, color: MyColor.green3E, size: 5.w);
    } else if (StringConstant.orderCompleted == status) {
      textColor = MyColor.black;
      title = 'Order Successfully Delivered';
      subTitle =
          'Delivered on ${toDateFromTimeStamp(controller.order.deliveryDate ?? 0, format: 'EE, dd MMM yy')}';
    } else if (StringConstant.orderCancelled == status ||
        StringConstant.orderReject == status) {
      textColor = MyColor.red49;
      icon = const SizedBox();
      title = 'Order ${statusName.toLowerCase()}';
      subTitle =
          '${statusName.toLowerCase()} on ${toDateFromTimeStamp(controller.order.updatedAt ?? 0, format: 'EE, dd MMM yy').toLowerCase()}\nReason: ${controller.order.reason ?? ''}';
    } else if (StringConstant.orderOutForDelivery == status) {
      textColor = MyColor.green3E;
      icon =
          Icon(Icons.access_alarms_outlined, color: MyColor.green3E, size: 5.w);
      title = 'Order is ${statusName.toLowerCase()}';
      subTitle =
          '${statusName.toLowerCase()} on ${toDateFromTimeStamp(controller.order.updatedAt ?? 0, format: 'EE, dd MMM yy').toLowerCase()}';
    } else if (StringConstant.orderAwaitingConfirmation == status) {
      title = 'Order ${statusName.toLowerCase()}';
      subTitle = 'Waiting for seller confirmation';
      icon = Icon(Icons.telegram_sharp, color: MyColor.green3E, size: 5.w);
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 2.w),
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      color: MyColor.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              icon,
              SizedBox(width: 1.w),
              boldDynamic(title, textColor: textColor, textSize: 16.sp)
            ],
          ),
          SizedBox(height: 1.w),
          regularDynamic(subTitle, textSize: 15.sp, textColor: MyColor.grey75),
          // SizedBox(height: 1.h),
          Visibility(
            visible: StringConstant.orderCompleted == status,
            child: InkWell(
              onTap: () async {
                controller.updateLoader = true;
                controller.update();
                controller.downloadInvoice(controller.order.id ?? '');
                controller.updateLoader = false;
                controller.update();
              },
              child: Row(
                children: [
                  mediumDynamic('Download Receipt',
                      textSize: 16.sp, textColor: MyColor.green3E),
                  const Icon(
                    Icons.arrow_drop_down_outlined,
                    color: MyColor.green3E,
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
