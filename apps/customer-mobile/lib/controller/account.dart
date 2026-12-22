import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:get/get.dart';

class AccountController extends GetxController {
  RxBool isLoading = false.obs;
  Customer user = UserConstant.customer;

  @override
  void onInit() async {
    super.onInit();
    if (user.id == null) {
      showSnackBar(
          'Something went wrong with this account please contact to customer support');
      logout();
    }
  }
}
