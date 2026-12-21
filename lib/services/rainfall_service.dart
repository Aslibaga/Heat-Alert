import 'dart:convert';

import 'package:http/http.dart' as http;

class DailyRain {
  final DateTime date;
  final double mm;
  final bool isForecast; // today and the days ahead

  const DailyRain(this.date, this.mm, this.isForecast);
}

class DrySpellData {
  final List<DailyRain> days;
  final int dryStreak; // dry days in a row, up to yesterday
  final double past30Mm;
  final double next7Mm; // today + next 6 days
  final DateTime? nextRain;

  const DrySpellData({
    required this.days,
    required this.dryStreak,
    required this.past30Mm,
    required this.next7Mm,
    required this.nextRain,
  });

  // Simple estimate based on dry days in a row (not an official classification)
  String get risk {
    if (dryStreak >= 14) return 'High';
    if (dryStreak >= 7) return 'Moderate';
    return 'Low';
  }
}

class RainfallService {
  static const double dryThresholdMm = 1.0;
  static const int pastDays = 30;

  static Future<DrySpellData> fetch(double lat, double lon) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$lat&longitude=$lon'
      '&daily=precipitation_sum'
      '&past_days=$pastDays&forecast_days=7'
      '&timezone=auto',
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Rainfall request failed (${res.statusCode})');
    }

    final daily = jsonDecode(res.body)['daily'];
    final times = (daily['time'] as List).cast<String>();
    final sums = daily['precipitation_sum'] as List;

    // Index 0..29 = past days, index 30 = today, 31..36 = next days
    final days = <DailyRain>[];
    for (var i = 0; i < times.length; i++) {
      final mm = (sums[i] as num?)?.toDouble() ?? 0.0;
      days.add(DailyRain(DateTime.parse(times[i]), mm, i >= pastDays));
    }

    // Count dry days in a row, going backward from yesterday
    var streak = 0;
    for (var i = pastDays - 1; i >= 0; i--) {
      if (days[i].mm < dryThresholdMm) {
        streak++;
      } else {
        break;
      }
    }

    final past = days.where((d) => !d.isForecast);
    final ahead = days.where((d) => d.isForecast);

    DateTime? nextRain;
    for (final d in ahead) {
      if (d.mm >= dryThresholdMm) {
        nextRain = d.date;
        break;
      }
    }

    return DrySpellData(
      days: days,
      dryStreak: streak,
      past30Mm: past.fold(0.0, (s, d) => s + d.mm),
      next7Mm: ahead.fold(0.0, (s, d) => s + d.mm),
      nextRain: nextRain,
    );
  }
}
