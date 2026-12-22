import 'package:get/get.dart';
import 'package:vendor/bindings/add_category.dart';
import 'package:vendor/bindings/add_dashboard.dart';
import 'package:vendor/bindings/add_product.dart';
import 'package:vendor/bindings/dashboard.dart';
import 'package:vendor/bindings/home.dart';
import 'package:vendor/bindings/login.dart';
import 'package:vendor/bindings/order.dart';
import 'package:vendor/bindings/order_detail.dart';
import 'package:vendor/bindings/otp.dart';
import 'package:vendor/bindings/product.dart';
import 'package:vendor/bindings/search_product.dart';
import 'package:vendor/bindings/setting.dart';
import 'package:vendor/ui/add_category.dart';
import 'package:vendor/ui/add_dashboard_products.dart';
import 'package:vendor/ui/add_product.dart';
import 'package:vendor/ui/dashboard.dart';
import 'package:vendor/ui/login.dart';
import 'package:vendor/ui/order_detail.dart';
import 'package:vendor/ui/otp.dart';
import 'package:vendor/ui/search_product.dart';
import 'package:vendor/ui/splash.dart';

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
  static const selectVendor = '/selectVendor';
  static const deleteUserData = '/deleteUserData';
  static const location = '/location';
  static const locationPermissionDialog = '/locationPermissionDialog';
  static const category = '/category';
  static const maintenance = '/maintenance';
  static const noInternet = '/noInternet';
  static const addProduct = '/addProduct';
  static const addCategory = '/addCategory';
  static const addDashboardProduct = '/addDashboardProduct';

  static final appPages = [
    GetPage(
      name: splash,
      page: () => const Splash(),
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
        bindings: [
          HomeBindings(),
          OrderBindings(),
          ProductBindings(),
          SettingBindings()
        ],
        transition: Transition.rightToLeft),
    GetPage(
        name: searchProduct,
        page: () => const SearchProduct(),
        binding: SearchProductBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: orderDetail,
        page: () => const OrderDetail(),
        binding: OrderDetailBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: addProduct,
        page: () => const AddProduct(),
        binding: AddProductBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: addCategory,
        page: () => const AddCategory(),
        binding: AddCategoryBinding(),
        transition: Transition.rightToLeft),
    GetPage(
        name: addDashboardProduct,
        page: () => const AddDashboardProduct(),
        binding: AddDashboardProductBinding(),
        transition: Transition.rightToLeft),
  ];
}
