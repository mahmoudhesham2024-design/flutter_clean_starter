import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/raw_weather_model.dart';

/// Remote data source for fetching current Cairo weather from Open-Meteo.
abstract class WeatherRemoteDataSource {
  Future<RawWeatherModel> getCairoRawWeather();
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  const WeatherRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  static const String _endpoint = 'https://api.open-meteo.com/v1/forecast';

  static const Map<String, dynamic> _cairoQueryParams = {
    'latitude': 30.0444,
    'longitude': 31.2357,
    'current': 'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
    'timezone': 'Africa/Cairo',
  };

  final DioClient _dioClient;

  @override
  Future<RawWeatherModel> getCairoRawWeather() async {
    final response = await _dioClient.get<dynamic>(
      _endpoint,
      queryParameters: _cairoQueryParams,
    );
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw ServerException(
        message: 'استجابة غير متوقعة من خدمة الطقس.',
        statusCode: response.statusCode,
      );
    }
    return RawWeatherModel.fromJson(data);
  }
}
