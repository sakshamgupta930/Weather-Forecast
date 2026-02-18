

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppUtils {
  static String formatDate(String dateStr, {String format = 'EEE, MMM d'}) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat(format).format(date);
    } catch (_) {
      return dateStr;
    }
  }

  static String formatDay(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      if (date.day == now.day) return 'Today';
      if (date.day == now.add(const Duration(days: 1)).day) return 'Tomorrow';
      return DateFormat('EEE').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  static String formatTemp(double temp) => '${temp.round()}°';

  static Color hexToColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  static String getWindDirection(double degrees) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = ((degrees + 22.5) / 45).floor() % 8;
    return directions[index];
  }

  static String getCurrentTime() {
    return DateFormat('hh:mm a').format(DateTime.now());
  }

  static String getCurrentDate() {
    return DateFormat('EEEE, MMMM d').format(DateTime.now());
  }
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}
