

import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/app_utils.dart';
import '../data/models/weather_model.dart';

class ForecastCard extends StatelessWidget {
  final ForecastDay day;
  final bool isFirst;

  const ForecastCard({super.key, required this.day, this.isFirst = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isFirst
        ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
        : (isDark
              ? AppColors.darkCard.withOpacity(0.8)
              : AppColors.white.withOpacity(0.8));
    final textColor = isFirst
        ? Colors.white
        : (isDark ? AppColors.darkText : AppColors.lightText);
    final subtextColor = isFirst
        ? Colors.white70
        : (isDark ? AppColors.darkSubtext : AppColors.lightSubtext);

    return Container(
      width: 90,
      margin: const EdgeInsets.only(right: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isFirst ? AppColors.lightPrimary : Colors.black)
                .withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(isFirst ? 0.3 : 0.1),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            AppUtils.formatDay(day.date),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: subtextColor,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppConstants.getWeatherIcon(day.weatherCode),
            style: const TextStyle(fontSize: 28),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppUtils.formatTemp(day.maxTemp),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            AppUtils.formatTemp(day.minTemp),
            style: TextStyle(fontSize: 13, color: subtextColor),
          ),
          if (day.precipitationProbability > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.water_drop_outlined,
                  size: 10,
                  color: isFirst ? Colors.white70 : Colors.blue.shade300,
                ),
                const SizedBox(width: 2),
                Text(
                  '${day.precipitationProbability.round()}%',
                  style: TextStyle(
                    fontSize: 10,
                    color: isFirst ? Colors.white70 : Colors.blue.shade300,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
