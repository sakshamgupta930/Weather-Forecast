

import 'package:get/get.dart';
import '../features/home/views/home_view.dart';
import '../features/home/bindings/home_binding.dart';
import '../features/splash/views/splash_view.dart';

abstract class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/home';
}

class AppPages {
  static final List<GetPage> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
  ];
}
