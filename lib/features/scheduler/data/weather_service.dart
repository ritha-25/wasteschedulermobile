import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models/weather_model.dart';

class WeatherService {
  static const _cacheKey = 'cached_weather';
  static const _cacheTimeKey = 'cached_weather_time';

  Future<WeatherData> fetchKigaliWeather() async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=-1.9441&longitude=30.0619'
      '&current=temperature_2m,weather_code'
      '&timezone=Africa%2FKigali',
    );

    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Weather server returned ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final weather = WeatherData.fromJson(data['current'] as Map<String, dynamic>);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode({'temperature_2m': weather.temperature, 'weather_code': weather.code}));
    await prefs.setInt(_cacheTimeKey, DateTime.now().millisecondsSinceEpoch);

    return weather;
  }

  Future<WeatherData?> loadCached() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null) return null;
    return WeatherData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
