class WeatherData {
  final double temperature;
  final int code;

  const WeatherData({required this.temperature, required this.code});

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      temperature: (json['temperature_2m'] as num).toDouble(),
      code: (json['weather_code'] as num).toInt(),
    );
  }

  String get description {
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 67) return 'Rainy';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain showers';
    return 'Thunderstorm';
  }

  String get icon {
    if (code == 0) return '☀️';
    if (code <= 3) return '⛅';
    if (code <= 48) return '🌫️';
    if (code <= 67) return '🌧️';
    if (code <= 82) return '🌦️';
    return '⛈️';
  }
}
