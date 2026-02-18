# 🌤️ Weather Forecast App

A production-ready Flutter weather application that delivers live weather data, a 5-day forecast, and a daily motivational quote — all wrapped in a stunning, animated UI with full light/dark theme support.

---

## 📸 Screenshots

| Light Mode | Dark Mode |
|------------|------------|
| <img src="https://github.com/user-attachments/assets/389c9160-cf05-4b87-9a48-106dd941c0b0" width="250"/> | <img src="https://github.com/user-attachments/assets/f2c3834e-bfe0-419e-9ecf-b919494b9199" width="250"/> |


---

## 🏗️ Architecture

The project follows a **Feature-First Clean Architecture** pattern:

```
lib/
├── core/
│   ├── constants/      # App-wide constants, weather codes, gradients
│   ├── theme/          # AppTheme, AppColors, light & dark ThemeData
│   └── utils/          # Date formatting, color helpers, spacing
├── data/
│   ├── models/         # WeatherModel, ForecastDay, QuoteModel
│   └── services/       # WeatherProvider (Dio-based API layer)
├── features/
│   ├── home/
│   │   ├── bindings/   # GetX dependency injection
│   │   ├── controllers/ # HomeController (state), ThemeController
│   │   └── views/      # HomeView (main UI)
│   └── splash/
│       └── views/      # Animated splash screen
├── routes/             # AppRoutes & AppPages (GetX routing)
├── widgets/            # Reusable widgets (ForecastCard, QuoteCard, etc.)
└── main.dart
```

---

## 🧠 State Management

**GetX** is used throughout the application for:

- **Reactive state** — `Rx<T>` observables and `Obx()` widgets for zero-boilerplate UI updates
- **Dependency injection** — `Get.put()` / `Get.lazyPut()` via `Bindings`
- **Navigation** — Named routes with `GetMaterialApp` and `GetPage`
- **Theme management** — `Get.changeThemeMode()` with persistence

The `HomeController` manages a clean `HomeState` enum (`initial`, `loading`, `success`, `error`) to drive the UI.

---

## 🌐 APIs Integrated

| API | Purpose | Auth |
|---|---|---|
| [Open-Meteo](https://open-meteo.com/) | Current weather + 5-day forecast | ❌ No key needed |
| [Open-Meteo Geocoding](https://open-meteo.com/en/docs/geocoding-api) | City name → lat/lon | ❌ No key needed |
| [Quotable API](https://api.quotable.io/random) | Thought of the Day (primary) | ❌ No key needed |
| [ZenQuotes API](https://zenquotes.io/api/today) | Thought of the Day (fallback) | ❌ No key needed |

> **Note:** The app uses a fallback chain for quotes: Quotable → ZenQuotes → hardcoded fallback. This ensures the quote section always shows content even when both APIs are unavailable.

---

## ✨ Features

### Home Screen
- 📍 Auto-detects current location on first launch
- 🌡️ Current temperature, feels-like, humidity, wind speed
- 🌈 Dynamic animated background gradient that changes based on weather condition
- 🕐 Live date display

### 5-Day Forecast
- Horizontal scrollable forecast cards
- Shows day name, weather icon, max/min temperature
- Precipitation probability indicator

### Thought of the Day
- Styled quote card with author attribution
- Dual-API fallback for reliability

### Search
- Search any city worldwide
- Graceful handling of invalid city names
- Loading states during search

### Theme
- 🌙 Light / Dark mode toggle
- Persisted across app restarts via `SharedPreferences`
- Dynamic status bar icon color based on theme

### Error Handling
- No internet connection detection (`connectivity_plus`)
- API timeout handling (10s connect + receive timeout)
- Invalid city search error
- Pull-to-refresh on weather content
- Retry button on error screen

---

## 📦 Key Dependencies

| Package | Version | Purpose |
|---|---|---|
| `get` | ^4.7.3 | State management, routing, DI |
| `dio` | ^5.9.1 | HTTP client with timeout support |
| `geolocator` | ^14.0.2 | GPS location access |
| `geocoding` | ^4.0.0 | Reverse geocoding |
| `shared_preferences` | ^2.5.4 | Theme persistence |
| `connectivity_plus` | ^7.0.0 | Network status detection |
| `intl` | ^0.20.2 | Date/time formatting |
| `flutter_animate` | ^4.5.2 | Micro-animations |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `>=3.9.0`
- Android Studio / Xcode (for device/emulator)

### Run the App

```bash
# Clone the repository
git clone <your-repo-url>
cd weather

# Install dependencies
flutter pub get

# Run on a connected device or emulator
flutter run

# Build release APK
flutter build apk --release
```

### Permissions Required
- **Location** — to auto-detect your city on first launch
- **Internet** — to fetch weather and quote data

---

## ⚠️ Known Limitations

1. **Reverse geocoding on GPS location** — When using the device's GPS, the city name defaults to "My Location" instead of the actual city name. This is because the reverse geocoding step is not yet implemented for coordinate-to-city-name lookup. The weather data itself is accurate.

2. **Quote API rate limits** — The free tiers of Quotable and ZenQuotes have rate limits. If both fail, a hardcoded fallback quote is shown.

3. **No offline caching** — Weather data is not cached locally. The last searched city's coordinates are saved, but the weather data itself requires an active internet connection.

4. **Hourly forecast not shown** — Only the 5-day daily forecast is displayed. Hourly breakdown is available from the Open-Meteo API but not implemented in this version.

