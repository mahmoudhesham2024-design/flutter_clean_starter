import '../../../../core/error/exceptions.dart';
import '../../domain/entities/raw_weather.dart';

/// Data model for parsing the Open-Meteo current weather JSON payload.
class RawWeatherModel extends RawWeather {
  const RawWeatherModel({
    required super.temperatureC,
    required super.humidityPercent,
    required super.weatherCode,
    required super.windSpeedKmh,
    required super.time,
  });

  factory RawWeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) {
      throw const ServerException(
        message: 'بيانات الطقس الحالية غير موجودة في الاستجابة.',
      );
    }

    final temp = current['temperature_2m'];
    final humidity = current['relative_humidity_2m'];
    final code = current['weather_code'];
    final wind = current['wind_speed_10m'];

    if (temp is! num || humidity is! num || code is! num || wind is! num) {
      throw const ServerException(
        message: 'قيم قياسات الطقس غير مكتملة أو غير صالحة.',
      );
    }

    return RawWeatherModel(
      temperatureC: temp.toDouble(),
      humidityPercent: humidity.toInt(),
      weatherCode: code.toInt(),
      windSpeedKmh: wind.toDouble(),
      time: current['time'] as String? ?? '',
    );
  }
}
