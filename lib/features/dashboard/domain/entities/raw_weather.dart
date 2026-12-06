import 'package:equatable/equatable.dart';

/// Raw weather measurements returned by the Open-Meteo API for Cairo.
class RawWeather extends Equatable {
  const RawWeather({
    required this.temperatureC,
    required this.humidityPercent,
    required this.weatherCode,
    required this.windSpeedKmh,
    required this.time,
  });

  final double temperatureC;
  final int humidityPercent;
  final int weatherCode;
  final double windSpeedKmh;
  final String time;

  @override
  List<Object?> get props => [
    temperatureC,
    humidityPercent,
    weatherCode,
    windSpeedKmh,
    time,
  ];
}
