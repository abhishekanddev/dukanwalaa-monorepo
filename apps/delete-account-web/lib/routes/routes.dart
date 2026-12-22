import 'package:dukannwalaa/binding/delete_user_data.dart';
import 'package:dukannwalaa/binding/login.dart';
import 'package:dukannwalaa/binding/splash.dart';
import 'package:dukannwalaa/ui/delete_user_data.dart';
import 'package:dukannwalaa/ui/login.dart';
import 'package:dukannwalaa/ui/splash.dart';
import 'package:get/get.dart';

class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const deleteUserData = '/deleteUserData';

  static final appPages = [
    GetPage(
      name: splash,
      page: () => const Splash(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: login,
      page: () => const Login(),
      binding: LoginBinding(),
    ),
    GetPage(
        name: deleteUserData,
        page: () => const DeleteUserData(),
        binding: DeleteUserDataBinding(),
        transition: Transition.rightToLeft),
  ];
}
