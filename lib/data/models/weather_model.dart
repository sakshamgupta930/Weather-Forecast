

class WeatherModel {
  final double temperature;
  final double feelsLike;
  final double humidity;
  final double windSpeed;
  final double windDirection;
  final int weatherCode;
  final String cityName;
  final double latitude;
  final double longitude;
  final List<ForecastDay> forecast;

  WeatherModel({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.weatherCode,
    required this.cityName,
    required this.latitude,
    required this.longitude,
    required this.forecast,
  });

  factory WeatherModel.fromOpenMeteo({
    required Map<String, dynamic> json,
    required String cityName,
    required double latitude,
    required double longitude,
  }) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    final List<ForecastDay> forecastList = [];
    final times = daily['time'] as List;
    final maxTemps = daily['temperature_2m_max'] as List;
    final minTemps = daily['temperature_2m_min'] as List;
    final codes = daily['weathercode'] as List;
    final precipProbs = daily['precipitation_probability_max'] as List?;

    for (int i = 0; i < times.length && i < 5; i++) {
      forecastList.add(ForecastDay(
        date: times[i].toString(),
        maxTemp: (maxTemps[i] as num).toDouble(),
        minTemp: (minTemps[i] as num).toDouble(),
        weatherCode: (codes[i] as num).toInt(),
        precipitationProbability: precipProbs != null && precipProbs[i] != null
            ? (precipProbs[i] as num).toDouble()
            : 0.0,
      ));
    }

    return WeatherModel(
      temperature: (current['temperature_2m'] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      windDirection: (current['wind_direction_10m'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      cityName: cityName,
      latitude: latitude,
      longitude: longitude,
      forecast: forecastList,
    );
  }
}

class ForecastDay {
  final String date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;
  final double precipitationProbability;

  ForecastDay({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
    required this.precipitationProbability,
  });
}
