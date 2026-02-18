import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/quote_model.dart';
import '../../../data/models/weather_model.dart';
import '../../../data/services/weather_services.dart';

enum HomeState { initial, loading, success, error }

class HomeController extends GetxController {
  final WeatherProvider _weatherProvider = Get.find<WeatherProvider>();

  final Rx<HomeState> state = HomeState.initial.obs;
  final Rx<WeatherModel?> weather = Rx<WeatherModel?>(null);
  final Rx<QuoteModel?> quote = Rx<QuoteModel?>(null);
  final RxString errorMessage = ''.obs;
  final RxString cityName = ''.obs;
  final RxBool isRefreshing = false.obs;

  @override
  void onInit() {
    super.onInit();
    initWeather();
  }

  Future<void> initWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCity = prefs.getString(AppConstants.lastCityKey);
    final lastLat = prefs.getDouble(AppConstants.lastLatKey);
    final lastLon = prefs.getDouble(AppConstants.lastLonKey);

    if (lastCity != null && lastLat != null && lastLon != null) {
      await _loadWeather(lastLat, lastLon, lastCity);
    } else {
      await fetchCurrentLocationWeather();
    }

    _fetchQuote();
  }

  Future<void> fetchCurrentLocationWeather() async {
    state.value = HomeState.loading;
    errorMessage.value = '';

    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity == ConnectivityResult.none) {
        throw Exception('No internet connection. Please check your network.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception(
            'Location permission denied. Please search for a city manually.',
          );
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Location permission permanently denied. Please search for a city.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );

      final city = await _getCityFromCoords(
        position.latitude,
        position.longitude,
      );

      await _loadWeather(position.latitude, position.longitude, city);
    } catch (e) {
      state.value = HomeState.error;
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String> _getCityFromCoords(double lat, double lon) async {
    try {
      final city = await _weatherProvider.reverseGeocode(lat, lon);
      return city ?? 'My Location';
    } catch (_) {
      return 'My Location';
    }
  }

  Future<void> searchCity(String cityName) async {
    if (cityName.trim().isEmpty) return;
    state.value = HomeState.loading;
    errorMessage.value = '';

    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity == ConnectivityResult.none) {
        throw Exception('No internet connection. Please check your network.');
      }

      final geoResult = await _weatherProvider.geocodeCity(cityName.trim());

      if (geoResult == null) {
        throw Exception(
          'City "$cityName" not found. Please check the spelling and try again.',
        );
      }

      final name = geoResult['name'] as String;
      final country = geoResult['country'] as String;
      final displayName = country.isNotEmpty ? '$name, $country' : name;

      await _loadWeather(
        (geoResult['latitude'] as num).toDouble(),
        (geoResult['longitude'] as num).toDouble(),
        displayName,
      );
    } catch (e) {
      state.value = HomeState.error;
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<void> _loadWeather(double lat, double lon, String city) async {
    try {
      final result = await _weatherProvider.fetchWeather(
        latitude: lat,
        longitude: lon,
        cityName: city,
      );

      if (result == null) throw Exception('Failed to fetch weather data.');

      weather.value = result;
      cityName.value = city;
      state.value = HomeState.success;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.lastCityKey, city);
      await prefs.setDouble(AppConstants.lastLatKey, lat);
      await prefs.setDouble(AppConstants.lastLonKey, lon);
    } catch (e) {
      state.value = HomeState.error;
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<void> _fetchQuote() async {
    try {
      final result = await _weatherProvider.fetchQuote();
      quote.value = result;
    } catch (_) {
      quote.value = QuoteModel.fallback();
    }
  }

  @override
  Future<void> refresh() async {
    isRefreshing.value = true;
    if (weather.value != null) {
      await _loadWeather(
        weather.value!.latitude,
        weather.value!.longitude,
        weather.value!.cityName,
      );
    } else {
      await fetchCurrentLocationWeather();
    }
    await _fetchQuote();
    isRefreshing.value = false;
  }
}
