import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherSnapshot {
  final String city;
  final double tempC;
  final double feelsLikeC;
  final int humidity;
  final double windKmh;
  final int weatherCode;
  final List<double> hourlyTemps;
  final List<String> hourlyLabels;

  const WeatherSnapshot({
    required this.city,
    required this.tempC,
    required this.feelsLikeC,
    required this.humidity,
    required this.windKmh,
    required this.weatherCode,
    required this.hourlyTemps,
    required this.hourlyLabels,
  });

  String get conditionText {
    if (weatherCode == 0) return 'Trời quang đãng';
    if (weatherCode <= 3) return 'Có mây nhẹ';
    if (weatherCode <= 48) return 'Có sương mù';
    if (weatherCode <= 67) return 'Có mưa rào';
    if (weatherCode <= 82) return 'Mưa vừa đến lớn';
    return 'Có dông';
  }

  String get emoji {
    if (weatherCode == 0) return '☀️';
    if (weatherCode <= 3) return '⛅';
    if (weatherCode <= 48) return '🌫️';
    if (weatherCode <= 67) return '🌧️';
    if (weatherCode <= 82) return '🌦️';
    return '⛈️';
  }
}

class WeatherCity {
  final String name;
  final double lat;
  final double lon;
  const WeatherCity(this.name, this.lat, this.lon);
}

class WeatherService {
  static const cities = [
    WeatherCity('TP. Hồ Chí Minh', 10.8231, 106.6297),
    WeatherCity('Hà Nội', 21.0285, 105.8542),
    WeatherCity('Đà Nẵng', 16.0544, 108.2022),
    WeatherCity('Đà Lạt', 11.9404, 108.4583),
    WeatherCity('Cần Thơ', 10.0452, 105.7469),
  ];

  static Future<WeatherSnapshot> fetch(WeatherCity city) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${city.lat}&longitude=${city.lon}'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m'
      '&hourly=temperature_2m&forecast_days=1&timezone=Asia%2FHo_Chi_Minh',
    );
    final resp = await http.get(uri).timeout(const Duration(seconds: 10));
    if (resp.statusCode != 200) {
      throw Exception('Weather HTTP ${resp.statusCode}');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final cur = data['current'] as Map<String, dynamic>;
    final hourly = data['hourly'] as Map<String, dynamic>?;
    final rawTimes = (hourly?['time'] as List?) ?? [];
    final rawTemps = (hourly?['temperature_2m'] as List?) ?? [];

    final nowHour = DateTime.now().hour;
    final labels = <String>[];
    final temps = <double>[];
    for (int i = nowHour; i < rawTemps.length && labels.length < 8; i++) {
      final tStr = rawTimes[i].toString();
      labels.add(tStr.length >= 16 ? tStr.substring(11, 16) : '$i:00');
      temps.add((rawTemps[i] as num).toDouble());
    }

    return WeatherSnapshot(
      city: city.name,
      tempC: (cur['temperature_2m'] as num).toDouble(),
      feelsLikeC: (cur['apparent_temperature'] as num).toDouble(),
      humidity: (cur['relative_humidity_2m'] as num).round(),
      windKmh: (cur['wind_speed_10m'] as num).toDouble(),
      weatherCode: (cur['weather_code'] as num).round(),
      hourlyTemps: temps,
      hourlyLabels: labels,
    );
  }
}
