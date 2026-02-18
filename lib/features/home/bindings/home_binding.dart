

import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../controllers/theme_controller.dart';
import '../../../data/services/weather_services.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WeatherProvider>(() => WeatherProvider(), fenix: true);
    Get.lazyPut<ThemeController>(() => ThemeController(), fenix: true);
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
  }
}
