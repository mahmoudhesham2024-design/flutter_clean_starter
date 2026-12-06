import 'package:equatable/equatable.dart';

/// Pure-Dart semantic weather condition mapped from WMO weather codes.
enum WeatherConditionType {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  snow,
  thunderstorm,
  unknown,
}

/// Domain entity representing Cairo's current weather with derived Arabic label
/// and semantic condition type.
class WeatherInfo extends Equatable {
  const WeatherInfo({
    required this.temperatureC,
    required this.humidityPercent,
    required this.weatherCode,
    required this.windSpeedKmh,
    required this.time,
    required this.conditionLabelAr,
    required this.conditionType,
  });

  final double temperatureC;
  final int humidityPercent;
  final int weatherCode;
  final double windSpeedKmh;
  final String time;
  final String conditionLabelAr;
  final WeatherConditionType conditionType;

  bool get isEmpty => time.isEmpty || temperatureC.isNaN;

  @override
  List<Object?> get props => [
    temperatureC,
    humidityPercent,
    weatherCode,
    windSpeedKmh,
    time,
    conditionLabelAr,
    conditionType,
  ];
}
