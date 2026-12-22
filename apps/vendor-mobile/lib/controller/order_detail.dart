import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/model/order.dart';
import 'package:vendor/services/order.dart';
import 'package:vendor/utils/downloader.dart';
import 'package:vendor/utils/strings.dart';
import 'package:vendor/utils/utility.dart';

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

  Future<void> downloadReceipt(String orderId) async {
    try {
      final result = await Downloader.instance.downloadReceipt(orderId);
      if (result['success']) {
        kPrint('Receipt downloaded successfully to: ${result["filePath"]}');
      } else {
        kPrint('Failed to download Receipt: ${result["error"]}');
      }
    } catch (e) {
      kPrint('Error downloading Receipt: $e');
    }
  }
}
