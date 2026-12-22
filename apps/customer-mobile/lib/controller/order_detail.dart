import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/order.dart';
import 'package:dukannwalaa/model/order.dart';
import 'package:dukannwalaa/services/order.dart';
import 'package:dukannwalaa/utility/controller.dart';
import 'package:dukannwalaa/utility/downloader.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class OrderDetailController extends GetxController {
  late Order order;
  var updateLoader = false;

  RxBool isCancelVisible = false.obs;
  TextEditingController cancelReasonTextController = TextEditingController();

  @override
  Future<void> onInit() async {
    super.onInit();

    var argument = Get.arguments;
    if (argument != null && argument['order'] != null) {
      order = argument['order'];
    } else if (argument != null && argument['id'] != null) {
      try {
        updateLoader = true;
        order = await OrderService.getOrderById(argument['id']);
        update();
      } catch (e) {
        showSnackBar(Strings.somethingWentWrongPlTryAgain);
        Get.back();
      }
      {
        updateLoader = false;
      }
    } else {
      showSnackBar(Strings.somethingWentWrongPlTryAgain);
      Get.back();
    }
  }

  cancelOrder() async {
    if (cancelReasonTextController.text.isEmpty) {
      showSnackBar('Please enter reason of cancellation order');
      return;
    }
    updateLoader = true;
    update();
    order.reason = cancelReasonTextController.text;
    bool res = await OrderService.updateOrder(order);
    if (res) {
      OrderController controller = getOrderController();
      await controller.fetchOrder(1);
      showSnackBar('Order Cancelled Successfully');
      Get.back();
    } else {
      showSnackBar('Order could not cancelled, Please try again');
      Get.back();
    }
  }

  Future<void> downloadInvoice(String orderId) async {
    try {
      final result = await Downloader.instance.downloadInvoice(orderId);
      if (result['success']) {
        kPrint('Invoice downloaded successfully to: ${result["filePath"]}');
      } else {
        kPrint('Failed to download invoice: ${result["error"]}');
      }
    } catch (e) {
      kPrint('Error downloading invoice: $e');
    }
  }
}
