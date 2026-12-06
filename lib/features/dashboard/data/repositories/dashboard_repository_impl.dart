import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/exchange_rate.dart';
import '../../domain/entities/gold_spot_quote.dart';
import '../../domain/entities/raw_weather.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/exchange_rate_remote_datasource.dart';
import '../datasources/gold_remote_datasource.dart';
import '../datasources/weather_remote_datasource.dart';

/// Concrete implementation of [DashboardRepository] that coordinates the three
/// remote data sources and translates low-level exceptions into domain
/// [Failure] objects.
class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl({
    required GoldRemoteDataSource goldRemoteDataSource,
    required ExchangeRateRemoteDataSource exchangeRateRemoteDataSource,
    required WeatherRemoteDataSource weatherRemoteDataSource,
  }) : _goldRemoteDataSource = goldRemoteDataSource,
       _exchangeRateRemoteDataSource = exchangeRateRemoteDataSource,
       _weatherRemoteDataSource = weatherRemoteDataSource;

  final GoldRemoteDataSource _goldRemoteDataSource;
  final ExchangeRateRemoteDataSource _exchangeRateRemoteDataSource;
  final WeatherRemoteDataSource _weatherRemoteDataSource;

  @override
  Future<Either<Failure, GoldSpotQuote>> getGoldSpotQuote() {
    return _guard(_goldRemoteDataSource.getGoldSpotQuote);
  }

  @override
  Future<Either<Failure, ExchangeRate>> getExchangeRate() {
    return _guard(_exchangeRateRemoteDataSource.getExchangeRate);
  }

  @override
  Future<Either<Failure, RawWeather>> getCairoRawWeather() {
    return _guard(_weatherRemoteDataSource.getCairoRawWeather);
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      final result = await action();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on DioException catch (e) {
      if (_isNetworkError(e.type)) {
        return const Left(
          NetworkFailure('تعذر الاتصال بالإنترنت. تحقق من الشبكة وحاول مجدداً.'),
        );
      }
      return Left(
        ServerFailure(
          e.message ?? 'حدث خطأ أثناء الاتصال بالخادم.',
          statusCode: e.response?.statusCode,
        ),
      );
    } on FormatException {
      return const Left(ServerFailure('تعذر قراءة بيانات الاستجابة من الخادم.'));
    } catch (_) {
      return const Left(
        ServerFailure('حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.'),
      );
    }
  }

  bool _isNetworkError(DioExceptionType type) {
    return type == DioExceptionType.connectionError ||
        type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout;
  }
}
