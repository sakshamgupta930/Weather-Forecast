import 'package:dio/dio.dart';

import '../../core/constants/app_constants.dart';
import '../models/quote_model.dart';
import '../models/weather_model.dart';

class WeatherProvider {
  late final Dio _dio;

  WeatherProvider() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(
          milliseconds: AppConstants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: AppConstants.receiveTimeout,
        ),
        headers: {'Accept': 'application/json'},
      ),
    );
  }

  Future<Map<String, dynamic>?> geocodeCity(String cityName) async {
    try {
      final response = await _dio.get(
        '${AppConstants.geocodingApiUrl}/search',
        queryParameters: {
          'name': cityName,
          'count': 1,
          'language': 'en',
          'format': 'json',
        },
      );
      final results = response.data['results'] as List?;
      if (results == null || results.isEmpty) return null;
      final result = results[0];
      return {
        'latitude': result['latitude'],
        'longitude': result['longitude'],
        'name': result['name'],
        'country': result['country'] ?? '',
        'admin1': result['admin1'] ?? '',
      };
    } on DioException catch (e) {
      _handleDioError(e);
      return null;
    }
  }

  Future<String?> reverseGeocode(double lat, double lon) async {
    try {
      final response = await _dio.get(
        '${AppConstants.geocodingApiUrl}/search',
        queryParameters: {
          'name': '${lat.toStringAsFixed(2)},${lon.toStringAsFixed(2)}',
          'count': 1,
          'language': 'en',
          'format': 'json',
        },
      );
      final results = response.data['results'] as List?;
      if (results == null || results.isEmpty) return null;
      final result = results[0];
      final name = result['name'] as String? ?? '';
      final country = result['country'] as String? ?? '';
      if (name.isEmpty) return null;
      return country.isNotEmpty ? '$name, $country' : name;
    } catch (_) {
      return null;
    }
  }

  Future<WeatherModel?> fetchWeather({
    required double latitude,
    required double longitude,
    required String cityName,
  }) async {
    try {
      final response = await _dio.get(
        '${AppConstants.openMeteoBaseUrl}/forecast',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'current': [
            'temperature_2m',
            'apparent_temperature',
            'relative_humidity_2m',
            'wind_speed_10m',
            'wind_direction_10m',
            'weather_code',
          ].join(','),
          'daily': [
            'temperature_2m_max',
            'temperature_2m_min',
            'weathercode',
            'precipitation_probability_max',
          ].join(','),
          'forecast_days': 5,
          'wind_speed_unit': 'kmh',
          'timezone': 'auto',
        },
      );

      return WeatherModel.fromOpenMeteo(
        json: response.data,
        cityName: cityName,
        latitude: latitude,
        longitude: longitude,
      );
    } on DioException catch (e) {
      _handleDioError(e);
      return null;
    }
  }

  Future<QuoteModel> fetchQuote() async {
    try {
      final response = await _dio.get(
        AppConstants.quotableApiUrl,
        queryParameters: {'tags': 'motivational|life|wisdom'},
      );
      return QuoteModel.fromQuotable(response.data);
    } catch (_) {
      try {
        final response = await _dio.get(AppConstants.zenQuotesApiUrl);
        final data = response.data as List;
        if (data.isNotEmpty) return QuoteModel.fromZenQuotes(data[0]);
      } catch (_) {}
      return QuoteModel.fallback();
    }
  }

  void _handleDioError(DioException e) {
    String message;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      message = 'Connection timed out. Please check your internet.';
    } else if (e.type == DioExceptionType.connectionError) {
      message = 'No internet connection. Please try again.';
    } else if (e.response?.statusCode == 404) {
      message = 'City not found. Try a different name.';
    } else {
      message = 'Something went wrong. Please try again.';
    }
    throw Exception(message);
  }
}
