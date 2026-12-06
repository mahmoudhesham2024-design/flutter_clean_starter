import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/weather_info.dart';
import '../repositories/dashboard_repository.dart';

/// Fetches Cairo's current weather and maps the WMO weather code to an Arabic
/// label and semantic condition type.
class GetCairoWeatherUseCase implements UseCase<WeatherInfo, NoParams> {
  const GetCairoWeatherUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Either<Failure, WeatherInfo>> call(NoParams params) async {
    final result = await _repository.getCairoRawWeather();
    return result.map((raw) {
      final mapped = mapWmoWeatherCode(raw.weatherCode);
      return WeatherInfo(
        temperatureC: raw.temperatureC,
        humidityPercent: raw.humidityPercent,
        weatherCode: raw.weatherCode,
        windSpeedKmh: raw.windSpeedKmh,
        time: raw.time,
        conditionLabelAr: mapped.labelAr,
        conditionType: mapped.conditionType,
      );
    });
  }

  /// Maps a WMO weather interpretation code to its Arabic label and semantic
  /// condition type.
  static ({String labelAr, WeatherConditionType conditionType})
  mapWmoWeatherCode(int code) {
    return switch (code) {
      0 => (labelAr: 'سماء صافية', conditionType: WeatherConditionType.clear),
      1 => (
        labelAr: 'صافٍ غالباً',
        conditionType: WeatherConditionType.partlyCloudy,
      ),
      2 => (
        labelAr: 'غائم جزئياً',
        conditionType: WeatherConditionType.partlyCloudy,
      ),
      3 => (labelAr: 'غائم كلياً', conditionType: WeatherConditionType.cloudy),
      45 || 48 => (labelAr: 'ضباب', conditionType: WeatherConditionType.fog),
      51 ||
      53 ||
      55 ||
      56 ||
      57 => (labelAr: 'رذاذ خفيف', conditionType: WeatherConditionType.drizzle),
      61 ||
      63 ||
      65 ||
      66 ||
      67 ||
      80 ||
      81 ||
      82 => (labelAr: 'أمطار', conditionType: WeatherConditionType.rain),
      71 ||
      73 ||
      75 ||
      77 ||
      85 ||
      86 => (labelAr: 'ثلوج', conditionType: WeatherConditionType.snow),
      95 || 96 || 99 => (
        labelAr: 'عاصفة رعدية',
        conditionType: WeatherConditionType.thunderstorm,
      ),
      _ => (labelAr: 'طقس متقلب', conditionType: WeatherConditionType.unknown),
    };
  }
}
