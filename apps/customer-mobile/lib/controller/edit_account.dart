import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/controller/dashboard.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/services/auth_service.dart';
import 'package:dukannwalaa/utility/cache_manager.dart';
import 'package:dukannwalaa/utility/controller.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class EditAccountController extends GetxController {
  RxBool isLoading = false.obs;
  Customer user = UserConstant.customer;
  var firstNameTextController = TextEditingController();
  var lastNameTextController = TextEditingController();
  var mobileTextController = TextEditingController();
  var emailTextController = TextEditingController();
  var addressLine1TextController = TextEditingController();
  var addressLine2TextController = TextEditingController();
  var cityTextController = TextEditingController();
  var pinCodeTextController = TextEditingController();
  var stateTextController = TextEditingController(text: 'Uttar Pradesh');
  var countryTextController = TextEditingController(text: 'India');

  RxString line1Error = ''.obs;
  RxString line2Error = ''.obs;
  RxString firstNameError = ''.obs;
  RxString lastNameError = ''.obs;
  RxString emailError = ''.obs;

  double lat = 0.0;
  double long = 0.0;

  bool isMapEditable = true;

  @override
  void onInit() async {
    super.onInit();
    if (user.id == null) {
      showSnackBar(
          'Something went wrong with this account please contact to customer support');
      logout();
    }
    var argument = Get.arguments;
    if (argument != null && argument is Address) {
      user.addressList = [argument];
      isMapEditable = false;
    }
    initialiseTextController(user.addressList?.firstOrNull);

    update();
  }

  initialiseTextController(Address? address) {
    firstNameTextController.text = user.firstName ?? '';
    lastNameTextController.text = user.lastName ?? '';
    mobileTextController.text = user.mobile ?? '';
    emailTextController.text = user.email ?? '';
    addressLine1TextController.text = address?.line1 ?? '';
    addressLine2TextController.text = address?.line2 ?? '';
    cityTextController.text = address?.city ?? '';
    pinCodeTextController.text = address?.postalCode ?? '';
    lat = address?.latitude ?? 0.0;
    long = address?.longitude ?? 0.0;

    stateTextController.text = address?.state ?? 'Uttar Pradesh';
    countryTextController.text = address?.country ?? 'India';
    update();
  }

  updateUser() async {
    if (_validateUserUpdate()) {
      isLoading.value = true;

      user.firstName = firstNameTextController.text;
      user.lastName = lastNameTextController.text;
      user.displayName =
          '${firstNameTextController.text} ${lastNameTextController.text}';
      user.email = emailTextController.text;
      Address address = Address(
          postalCode: pinCodeTextController.text,
          city: cityTextController.text,
          line1: addressLine1TextController.text,
          line2: addressLine2TextController.text,
          state: stateTextController.text,
          latitude: lat,
          longitude: long,
          country: countryTextController.text);

      user.addressList = [];
      user.addressList?.add(address);
      var res = await AuthService.updateAccount(user);
      if (res) {
        CacheManager().writeUser(user);
        isLoading.value = false;
        if (isMapEditable) {
          UserConstant.currentVendor = Vendor();
          DashboardController dashboardController = getDashboardController();
          dashboardController.loadCustomerData();
        }
        Get.back(result: address);
      }
    }
    update();
  }

  bool _validateUserUpdate() {
    hideKeyboard();
    if (firstNameTextController.text.isEmpty) {
      firstNameError.value = 'Enter First Name';
      return false;
    } else if (lastNameTextController.text.isEmpty) {
      lastNameError.value = 'Enter Last Name';
      return false;
    } else if (emailTextController.text.isNotEmpty &&
        emailTextController.text.isEmail == false) {
      emailError.value = 'Please enter valid Email';
      return false;
    } else if (addressLine1TextController.text.isEmpty) {
      line1Error.value = 'Please enter address line1';
      return false;
    } else if (addressLine2TextController.text.isEmpty) {
      line2Error.value = 'Please enter address line2';
      return false;
    } else {
      return true;
    }
  }

  fetchAddressByLatLng() async {
    if (user.addressList?.firstOrNull?.line2 == null) {
      Vendor? vendor = CacheManager().readVendor();
      if (vendor?.latLng != null) {
        try {
          var address = await getAddressModelFromLatLng(vendor!.latLng!);
          Address address1 = Address.fromGoogleJson(address);
          addressLine2TextController.text = address1.line2 ?? '';
          cityTextController.text = address1.city ?? '';
          pinCodeTextController.text = address1.postalCode ?? '';
          stateTextController.text = address1.state ?? '';
        } catch (e) {
          showSnackBar(e.toString());
        }
      }
    }
    update();
  }
}
