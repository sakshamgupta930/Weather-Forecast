class AppConstants {
  static const String openMeteoBaseUrl = 'https://api.open-meteo.com/v1';
  static const String geocodingApiUrl =
      'https://geocoding-api.open-meteo.com/v1';
  static const String quotableApiUrl = 'https://api.quotable.io/random';
  static const String zenQuotesApiUrl = 'https://zenquotes.io/api/today';

  static const String themeKey = 'isDarkMode';
  static const String lastCityKey = 'lastCity';
  static const String lastLatKey = 'lastLat';
  static const String lastLonKey = 'lastLon';

  static const int connectTimeout = 10000;
  static const int receiveTimeout = 10000;

  static const Map<int, String> weatherDescriptions = {
    0: 'Clear Sky',
    1: 'Mainly Clear',
    2: 'Partly Cloudy',
    3: 'Overcast',
    45: 'Foggy',
    48: 'Icy Fog',
    51: 'Light Drizzle',
    53: 'Moderate Drizzle',
    55: 'Dense Drizzle',
    61: 'Slight Rain',
    63: 'Moderate Rain',
    65: 'Heavy Rain',
    71: 'Slight Snow',
    73: 'Moderate Snow',
    75: 'Heavy Snow',
    77: 'Snow Grains',
    80: 'Slight Showers',
    81: 'Moderate Showers',
    82: 'Violent Showers',
    85: 'Snow Showers',
    86: 'Heavy Snow Showers',
    95: 'Thunderstorm',
    96: 'Thunderstorm w/ Hail',
    99: 'Thunderstorm w/ Heavy Hail',
  };

  static const Map<int, String> weatherIcons = {
    0: '☀️',
    1: '🌤️',
    2: '⛅',
    3: '☁️',
    45: '🌫️',
    48: '🌫️',
    51: '🌦️',
    53: '🌦️',
    55: '🌧️',
    61: '🌧️',
    63: '🌧️',
    65: '🌧️',
    71: '🌨️',
    73: '🌨️',
    75: '❄️',
    77: '🌨️',
    80: '🌦️',
    81: '🌦️',
    82: '⛈️',
    85: '🌨️',
    86: '🌨️',
    95: '⛈️',
    96: '⛈️',
    99: '⛈️',
  };

  static String getWeatherDescription(int code) {
    return weatherDescriptions[code] ?? 'Unknown';
  }

  static String getWeatherIcon(int code) {
    return weatherIcons[code] ?? '🌡️';
  }

  static List<String> getWeatherGradient(int code, bool isDark) {
    if (isDark) {
      if (code == 0 || code == 1) return ['#0F0C29', '#302B63'];
      if (code == 2 || code == 3) return ['#1c1c2e', '#2d2d44'];
      if (code == 45 || code == 48) return ['#2c3e50', '#3d4f61'];
      if (code >= 51 && code <= 67) return ['#0f2027', '#203a43'];
      if (code >= 71 && code <= 77) return ['#1a1a2e', '#2c3e50'];
      if (code >= 80 && code <= 82) return ['#0f2027', '#203a43'];
      if (code >= 85 && code <= 86) return ['#1a1a2e', '#2c3e50'];
      if (code >= 95) return ['#1a1a2e', '#16213e'];
      return ['#0F0C29', '#302B63'];
    } else {
      if (code == 0 || code == 1) return ['#56CCF2', '#2F80ED'];
      if (code == 2 || code == 3) return ['#8e9eab', '#6b7a8d'];
      if (code == 45 || code == 48) return ['#b8c6db', '#8fa3b1'];
      if (code >= 51 && code <= 67) return ['#4b6cb7', '#182848'];
      if (code >= 71 && code <= 77) return ['#a8c0cc', '#c8d6df'];
      if (code >= 80 && code <= 82) return ['#5C6BC0', '#3949AB'];
      if (code >= 85 && code <= 86) return ['#b8c6db', '#8fa3b1'];
      if (code >= 95) return ['#37474F', '#263238'];
      return ['#56CCF2', '#2F80ED'];
    }
  }
}
