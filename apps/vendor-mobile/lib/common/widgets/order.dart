import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/model/order.dart';
import 'package:vendor/model/vendor.dart';
import 'package:vendor/routes/routes.dart';
import 'package:vendor/utils/alert_box.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/call_button.dart';
import 'package:vendor/utils/custom_image_widgets.dart';
import 'package:vendor/utils/date.dart';
import 'package:vendor/utils/downloader.dart';
import 'package:vendor/utils/rich_text.dart';
import 'package:vendor/utils/string_constant.dart';
import 'package:vendor/utils/utility.dart';

Widget orderRow(Order? order, Function(dynamic item) updateOrderStatus) {
  return InkWell(
    onTap: () => Get.toNamed(Routes.orderDetail, arguments: {'order': order}),
    child: Stack(
      children: [
        Card(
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
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          // Added Expanded
                          child: Row(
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
                              SizedBox(width: 2.w),
                              Expanded(
                                // Added Expanded
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        semiBoldDynamic(
                                            'Order #..${order?.id?.substring(order.id!.length - 8, order.id!.length)}'
                                                .toUpperCase(),
                                            textColor: MyColor.black1B,
                                            textSize: 15.sp),
                                        _orderStatus(order?.orderStatus ?? ''),
                                      ],
                                    ),
                                    SizedBox(height: .5.w),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            regularDynamic(
                                                '${order?.products?.length} items',
                                                textSize: 14.sp,
                                                textColor: MyColor.grey42),
                                            Container(
                                              width: 1.w,
                                              height: 1.w,
                                              decoration: BoxDecoration(
                                                  color: MyColor.black1B,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          1.w)),
                                              margin: EdgeInsets.symmetric(
                                                  horizontal: 1.w),
                                            ),
                                            regularDynamic(
                                                toDateFromTimeStamp(
                                                        order?.createdAt ?? 0,
                                                        format:
                                                            'dd MMM yy, hh:mm a')
                                                    .toLowerCase(),
                                                textSize: 14.sp,
                                                textColor: MyColor.grey42),
                                          ],
                                        ),
                                        boldDynamic('₹${order?.totalAmount}',
                                            textColor: MyColor.black,
                                            textSize: 16.sp),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ), // SizedBox(width: 2.w), // Added spacing
                        // _orderStatus(order?.orderStatus ?? ''),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: RichTextUtil.buildRichText([
                            TextData(
                                text: order!.name!,
                                style: mediumTextStyle(
                                    fontSize: 16.sp, textColor: MyColor.black)),
                            TextData(text: ', ${order.address!}'),
                            TextData(text: ', +91${order.mobile!}')
                          ]),
                        ),
                        Visibility(
                          visible: [
                            StringConstant.orderAwaitingConfirmation,
                            StringConstant.orderInProgress,
                            StringConstant.orderOutForDelivery,
                          ].contains(order.orderStatus),
                          child: CallButton(
                            phoneNumber: order.mobile!,
                            iconSize: 8.w,
                          ),
                        ),
                        Visibility(
                          visible: order.orderStatus ==
                              StringConstant.orderCompleted,
                          child: downloadReceiptButton(order),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              orderProductRow(order),
              acceptRejectButton(order, updateOrderStatus),
              inProgressOrderButton(order, updateOrderStatus),
              outForDeliveryOrderButton(order, updateOrderStatus),
              // completeOrderView(order),
              rejectOrderView(order),
              // cancelOrderView(order),
            ],
          ),
        ),
        Positioned(
            top: 1.h,
            left: 3.w,
            height: 5.w,
            width: 5.w,
            child: Visibility(
                visible: [
                  StringConstant.orderAwaitingConfirmation,
                  StringConstant.orderInProgress,
                  StringConstant.orderOutForDelivery,
                ].contains(order.orderStatus),
                child: loadLottieAsset('anim_red_dot'))),
      ],
    ),
  );
}

Widget _orderStatus(String status) {
  Color bgColor = MyColor.greyEB;
  Color textColor = MyColor.grey9B;
  Color borderColor = MyColor.green3E;

  if ([
    StringConstant.orderAwaitingConfirmation,
    StringConstant.orderInProgress,
    StringConstant.orderPacked,
    StringConstant.orderOutForDelivery,
    StringConstant.orderCompleted
  ].contains(status)) {
    bgColor = MyColor.white;
    textColor = MyColor.green3E;
    borderColor = MyColor.green3E;
  } else if (StringConstant.orderCancelled == status ||
      StringConstant.orderRejected == status) {
    bgColor = MyColor.greyEB;
    textColor = MyColor.black;
    borderColor = MyColor.white;
  }

  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: 2.w,
    ),
    constraints: BoxConstraints(maxWidth: 35.w),
    decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 1),
        color: bgColor,
        borderRadius: BorderRadius.circular(1.w)),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: mediumDynamic(getOrderStatusName(status),
          textColor: textColor,
          textSize: 14.sp,
          maxLines: 1,
          textOverFlow: TextOverflow.ellipsis),
    ),
  );
}

Widget rowOrderProduct(OrderProduct product) => Container(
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
                        regularDynamic(product.unit??'')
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

Widget acceptRejectButton(Order order, updateOrderStatus) {
  return Visibility(
    visible: order.orderStatus == StringConstant.orderAwaitingConfirmation,
    child: Container(
      decoration: BoxDecoration(
          border: Border.all(color: MyColor.grey7D),
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(2.w),
              bottomRight: Radius.circular(2.w))),
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          downloadReceiptButton(order),
          openMap(order),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {
                  rejectOrderAlertBox((e) {
                    order.orderStatus = StringConstant.orderRejected;
                    order.reason = e;
                    updateOrderStatus(order);
                  });
                },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: mediumDynamic('REJECT',
                      textSize: 16.sp, textColor: MyColor.red3B),
                ),
              ),
              InkWell(
                onTap: () {
                  alertBoxConfirmation(
                      title: 'Accept Order Confirmation',
                      yes: () {
                        order.orderStatus = StringConstant.orderInProgress;
                        updateOrderStatus(order);
                      });
                },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  decoration: BoxDecoration(
                      color: MyColor.green3E,
                      borderRadius: BorderRadius.all(Radius.circular(1.w))),
                  child: mediumDynamic('Accept Order',
                      textSize: 16.sp, textColor: MyColor.white),
                ),
              )
            ],
          ),
        ],
      ),
    ),
  );
}

Widget inProgressOrderButton(Order order, updateOrderStatus) {
  return Visibility(
    visible: order.orderStatus == StringConstant.orderInProgress,
    child: Container(
      decoration: BoxDecoration(
          border: Border.all(color: MyColor.grey7D),
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(2.w),
              bottomRight: Radius.circular(2.w))),
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          downloadReceiptButton(order),
          openMap(order),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () {
                    alertBoxConfirmation(
                        title: 'Cancel Order Confirmation',
                        yes: () {
                          order.orderStatus = StringConstant.orderCancelled;
                          updateOrderStatus(order);
                        });
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 1.w),
                    padding: EdgeInsets.symmetric(horizontal: 2.w),
                    child: mediumDynamic('CANCEL',
                        textSize: 16.sp, textColor: MyColor.red3B),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      alertBoxConfirmation(
                          title: 'Out for delivery order confirmation',
                          yes: () {
                            order.orderStatus =
                                StringConstant.orderOutForDelivery;
                            updateOrderStatus(order);
                          });
                    },
                    child: Container(
                      margin: EdgeInsets.only(right: 2.w),
                      padding: EdgeInsets.symmetric(horizontal: 1.w),
                      decoration: BoxDecoration(
                          color: MyColor.primaryColorYellow,
                          borderRadius: BorderRadius.all(Radius.circular(1.w))),
                      child: mediumDynamic('Out For Delivery',
                          textSize: 16.sp,
                          textColor: MyColor.white,
                          maxLines: 2,
                          textOverFlow: TextOverflow.ellipsis),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget outForDeliveryOrderButton(Order order, updateOrderStatus) {
  return Visibility(
    visible: order.orderStatus == StringConstant.orderOutForDelivery,
    child: Container(
      decoration: BoxDecoration(
          border: Border.all(color: MyColor.grey7D),
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(2.w),
              bottomRight: Radius.circular(2.w))),
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              downloadReceiptButton(order),
              openMap(order),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {
                  alertBoxConfirmation(
                      title: 'Complete Order Confirmation',
                      yes: () {
                        order.orderStatus = StringConstant.orderCompleted;
                        updateOrderStatus(order);
                      });
                },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  decoration: BoxDecoration(
                      color: MyColor.black1B,
                      borderRadius: BorderRadius.all(Radius.circular(1.w))),
                  child: mediumDynamic('Complete Order',
                      textSize: 16.sp, textColor: MyColor.white),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget rejectOrderView(Order order) {
  return Visibility(
    visible: order.orderStatus == StringConstant.orderRejected,
    child: Row(
      children: [
        SizedBox(width: 2.w),
        mediumDynamic('Reason for reject : ',
            textSize: 15.sp, textColor: MyColor.black1B),
        Flexible(child: regularDynamic(order.reason ?? '', textSize: 14.sp))
      ],
    ),
  );
}

Widget cancelOrderView(Order order) {
  return Visibility(
    visible: order.orderStatus == StringConstant.orderCancelled,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          padding: EdgeInsets.symmetric(vertical: 1.w, horizontal: 5.w),
          child: mediumDynamic('CANCELLED',
              textSize: 15.sp, textColor: MyColor.grey46),
        ),
      ],
    ),
  );
}

orderProductRow(Order order) {
  return Visibility(
    visible: [
      StringConstant.orderAwaitingConfirmation,
      StringConstant.orderInProgress,
      StringConstant.orderOutForDelivery,
    ].contains(order.orderStatus),
    child: Container(
      height: 12.w,
      padding: EdgeInsets.all(1.w),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        shrinkWrap: true,
        itemCount: order.products?.length ?? 0,
        itemBuilder: (context, index) => Container(
          padding: const EdgeInsets.all(2),
          margin: EdgeInsets.symmetric(horizontal: 1.w),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(1.h),
              border: Border.all(color: MyColor.greyF0)),
          child: loadNetworkImage(
              height: 12.w,
              width: 12.w,
              url: order.products?[index].image ?? '',
              boxFit: BoxFit.scaleDown),
        ),
      ),
    ),
  );
}

Widget downloadReceiptButton(Order order) {
  return InkWell(
    onTap: () {
      alertBoxConfirmation(
          title: 'Download Receipt',
          yes: () {
            Downloader.instance.downloadReceipt(order.id ?? '');
          });
    },
    child: Container(
      decoration: BoxDecoration(
          color: MyColor.greyF0, borderRadius: BorderRadius.circular(1.h)),
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      padding: EdgeInsets.all(1.w),
      child: Row(
        children: [
          regularDynamic('Receipt',
              textSize: 15.sp, textColor: MyColor.black1B),
          Icon(
            Icons.download,
            size: 5.w,
            color: MyColor.black1B,
          ),
        ],
      ),
    ),
  );
}

Widget openMap(Order order) {
  Vendor? vendor = CacheManager().readVendor();
  return InkWell(
    onTap: () {
      _openGoogleMaps(LatLng(vendor?.location?.latitude ?? 0.0, vendor?.location?.longitude ?? 0.0),
          LatLng(order.latitude ?? 0.0, order.longitude ?? 0.0));
    },
    child: Container(
      decoration: BoxDecoration(
          color: MyColor.greyF0, borderRadius: BorderRadius.circular(1.h)),
      margin: EdgeInsets.symmetric(horizontal: 1.w),
      padding: EdgeInsets.all(1.w),
      child: Row(
        children: [
          regularDynamic('Map', textSize: 15.sp, textColor: MyColor.black1B),
          Icon(
            Icons.location_on,
            size: 5.w,
            color: MyColor.red,
          ),
        ],
      ),
    ),
  );
}

Future<void> _openGoogleMaps(LatLng start, LatLng end) async {
  final googleMapsUrl =
      'https://www.google.com/maps/dir/?api=1&origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&travelmode=two-wheeler';

  if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
    await launchUrl(Uri.parse(googleMapsUrl),
        mode: LaunchMode.externalApplication);
  } else {
    throw 'Could not open Google Maps.';
  }
}
