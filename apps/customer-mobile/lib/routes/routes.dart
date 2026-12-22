import 'package:dukannwalaa/bindings/account.dart';
import 'package:dukannwalaa/bindings/cart.dart';
import 'package:dukannwalaa/bindings/category.dart';
import 'package:dukannwalaa/bindings/dashboard.dart';
import 'package:dukannwalaa/bindings/delete_user_data.dart';
import 'package:dukannwalaa/bindings/edit_account.dart';
import 'package:dukannwalaa/bindings/login.dart';
import 'package:dukannwalaa/bindings/order.dart';
import 'package:dukannwalaa/bindings/order_detail.dart';
import 'package:dukannwalaa/bindings/otp.dart';
import 'package:dukannwalaa/bindings/place_picker.dart';
import 'package:dukannwalaa/bindings/product.dart';
import 'package:dukannwalaa/bindings/search_product.dart';
import 'package:dukannwalaa/bindings/select_vendor.dart';
import 'package:dukannwalaa/bindings/splash.dart';
import 'package:dukannwalaa/ui/account.dart';
import 'package:dukannwalaa/ui/cart.dart';
import 'package:dukannwalaa/ui/category.dart';
import 'package:dukannwalaa/ui/contact_us.dart';
import 'package:dukannwalaa/ui/dashboard.dart';
import 'package:dukannwalaa/ui/delete_user_data.dart';
import 'package:dukannwalaa/ui/edit_account.dart';
import 'package:dukannwalaa/ui/login.dart';
import 'package:dukannwalaa/ui/login_mobile_input_dialog.dart';
import 'package:dukannwalaa/ui/maintenance.dart';
import 'package:dukannwalaa/ui/no_internet.dart';
import 'package:dukannwalaa/ui/order.dart';
import 'package:dukannwalaa/ui/order_detail.dart';
import 'package:dukannwalaa/ui/order_success.dart';
import 'package:dukannwalaa/ui/otp.dart';
import 'package:dukannwalaa/ui/place_picker.dart';
import 'package:dukannwalaa/ui/search_product.dart';
import 'package:dukannwalaa/ui/select_address.dart';
import 'package:dukannwalaa/ui/splash.dart';
import 'package:get/get.dart';

import '../ui/product.dart';

class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const otp = '/otp';
  static const dashboard = '/dashboard';
  static const account = '/account';
  static const editAccount = '/editAccount';
  static const product = '/product';
  static const cart = '/cart';
  static const searchProduct = '/searchProduct';
  static const orderSuccess = '/orderSuccess';
  static const order = '/order';
  static const orderDetail = '/orderDetail';
  static const selectAddress = '/selectAddress';
  static const deleteUserData = '/deleteUserData';
  static const locationPermissionDialog = '/locationPermissionDialog';
  static const category = '/category';
  static const maintenance = '/maintenance';
  static const noInternet = '/noInternet';
  static const contactUs = '/contactUs';
  static const placePicker = '/placePicker';
  static const loginMobileInputForGoogle = '/loginMobileInputForGoogle';

  static final appPages = [
    GetPage(
      name: splash,
      page: () => Splash(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: login,
      page: () => const Login(),
      binding: LoginBinding(),
    ),
    GetPage(
        name: otp,
        page: () => Otp(),
        binding: OtpBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: dashboard,
        page: () => const Dashboard(),
        binding: DashboardBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: account,
        page: () => const Account(),
        binding: AccountBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: editAccount,
        page: () => const EditAccount(),
        binding: EditAccountBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: product,
        page: () => const Product(),
        binding: ProductBinding(),
        transition: Transition.fadeIn),
    GetPage(
        name: cart,
        page: () => const Cart(),
        binding: CartBinding(),
        transition: Transition.downToUp),
    GetPage(
        name: searchProduct,
        page: () => const SearchProduct(),
        binding: SearchProductBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: orderSuccess,
        page: () => const OrderSuccess(),
        transition: Transition.rightToLeft),
    GetPage(
        name: order,
        page: () => const Order(),
        binding: OrderBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: orderDetail,
        page: () => const OrderDetail(),
        binding: OrderDetailBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: deleteUserData,
        page: () => const DeleteUserData(),
        binding: DeleteUserDataBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: category,
        page: () => const CategoryScreen(),
        binding: CategoryBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: maintenance,
        page: () => const MaintenanceScreen(),
        transition: Transition.rightToLeft),
    GetPage(
        name: noInternet,
        page: () => const NoInternetScreen(),
        transition: Transition.rightToLeft),
    GetPage(
        name: selectAddress,
        page: () => const SelectAddress(),
        binding: SelectVendorBinding(),
        transition: Transition.cupertinoDialog),
    GetPage(
        name: contactUs,
        page: () => const ContactUsPage(),
        transition: Transition.rightToLeft),
    GetPage(
        name: placePicker,
        page: () => const PlacePickerView(),
        binding: PlacePickerBinding(),
        transition: Transition.rightToLeft),

    GetPage(
        name: loginMobileInputForGoogle,
        page: () => LoginMobileInputScreen(),
        binding: LoginBinding(),
        transition: Transition.rightToLeft),
  ];
}
