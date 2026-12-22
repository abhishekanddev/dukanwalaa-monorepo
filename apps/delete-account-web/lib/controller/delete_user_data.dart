import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/provider/firestore_db.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:get/get.dart';

class DeleteUserDataController extends GetxController {
  RxBool isAccountDeleted = false.obs;
  late final Customer customer;

  @override
  void onInit() {
    super.onInit();
    var argument = Get.arguments;
    if(argument==null){
      Get.back();
    }else {
      customer = argument?['customer'] ?? Customer();
      isAccountDeleted.value = argument?['isAccountDeleted'] ?? false;
    }
  }

  deleteAccountRequest() async {
    FireStoreDB fireStoreDB = FireStoreDB();
    bool res = await fireStoreDB.deleteAccountRequest(customer);
    if (res) {
      isAccountDeleted.value = true;
    } else {
      showSnackBar(Strings().somethingWentWrongPlTryAgain);
    }
  }
}
