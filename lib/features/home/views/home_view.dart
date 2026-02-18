import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../widgets/error_view.dart';
import '../../../widgets/forecast_card.dart';
import '../../../widgets/quote_card.dart';
import '../../../widgets/search_bar_widget.dart';
import '../../../widgets/weather_info_chip.dart';
import '../controllers/home_controller.dart';
import '../controllers/theme_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCtrl = Get.find<ThemeController>();

    return Obx(() {
      final isDark = themeCtrl.isDarkMode;
      SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        ),
      );

      return Scaffold(
        body: Stack(
          children: [
            _buildBackground(isDark),
            SafeArea(child: _buildContent(context, isDark, themeCtrl)),
          ],
        ),
      );
    });
  }

  Widget _buildBackground(bool isDark) {
    final weatherCode = controller.weather.value?.weatherCode ?? 0;
    final gradients = AppConstants.getWeatherGradient(weatherCode, isDark);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradients.map((hex) => AppUtils.hexToColor(hex)).toList(),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    bool isDark,
    ThemeController themeCtrl,
  ) {
    return Column(
      children: [
        _buildAppBar(isDark, themeCtrl),
        Expanded(
          child: Obx(() {
            switch (controller.state.value) {
              case HomeState.loading:
                return const LoadingView();
              case HomeState.error:
                return ErrorView(
                  message: controller.errorMessage.value,
                  onRetry: controller.fetchCurrentLocationWeather,
                );
              case HomeState.success:
                return _buildWeatherContent(context, isDark);
              default:
                return const SizedBox();
            }
          }),
        ),
      ],
    );
  }

  Widget _buildAppBar(bool isDark, ThemeController themeCtrl) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: SearchBarWidget(
              onSearch: controller.searchCity,
              onLocationTap: controller.fetchCurrentLocationWeather,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),

          GestureDetector(
            onTap: controller.fetchCurrentLocationWeather,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.my_location_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),

          GestureDetector(
            onTap: themeCtrl.toggleTheme,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherContent(BuildContext context, bool isDark) {
    final w = controller.weather.value!;

    return RefreshIndicator(
      onRefresh: controller.refresh,
      color: Colors.white,
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightPrimary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.md),

            _buildMainWeatherCard(w, isDark),
            const SizedBox(height: AppSpacing.lg),

            _buildInfoChips(w, isDark),
            const SizedBox(height: AppSpacing.lg),

            _buildForecastSection(w, isDark),
            const SizedBox(height: AppSpacing.lg),

            _buildQuoteSection(isDark),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _buildMainWeatherCard(weather, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_on_rounded,
              color: Colors.white70,
              size: 18,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                controller.weather.value!.cityName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          AppUtils.getCurrentDate(),
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
        ),
        const SizedBox(height: AppSpacing.lg),

        Text(
          AppConstants.getWeatherIcon(controller.weather.value!.weatherCode),
          style: const TextStyle(fontSize: 90),
        ),
        const SizedBox(height: AppSpacing.md),

        Text(
          AppUtils.formatTemp(controller.weather.value!.temperature),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 80,
            fontWeight: FontWeight.w200,
            height: 1,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs + 2,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: Text(
            AppConstants.getWeatherDescription(
              controller.weather.value!.weatherCode,
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChips(weather, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: WeatherInfoChip(
            icon: Icons.water_drop_outlined,
            label: 'Humidity',
            value: '${controller.weather.value!.humidity.round()}%',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: WeatherInfoChip(
            icon: Icons.air_rounded,
            label: 'Wind',
            value: '${controller.weather.value!.windSpeed.round()} km/h',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: WeatherInfoChip(
            icon: Icons.thermostat_outlined,
            label: 'Feels Like',
            value: AppUtils.formatTemp(controller.weather.value!.feelsLike),
          ),
        ),
      ],
    );
  }

  Widget _buildForecastSection(weather, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: AppSpacing.md),
          child: Text(
            '5-Day Forecast',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(
          height: 160,
          child: ListView.builder(
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemCount: controller.weather.value!.forecast.length,
            itemBuilder: (context, index) {
              return ForecastCard(
                day: controller.weather.value!.forecast[index],
                isFirst: index == 0,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuoteSection(bool isDark) {
    return Obx(() {
      if (controller.quote.value == null) {
        return const SizedBox.shrink();
      }
      return QuoteCard(quote: controller.quote.value!);
    });
  }
}
