import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../features/dashboard/data/datasources/exchange_rate_remote_datasource.dart';
import '../../features/dashboard/data/datasources/gold_remote_datasource.dart';
import '../../features/dashboard/data/datasources/weather_remote_datasource.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/domain/usecases/get_cairo_weather_usecase.dart';
import '../../features/dashboard/domain/usecases/get_exchange_rate_usecase.dart';
import '../../features/dashboard/domain/usecases/get_gold_price_usecase.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../network/dio_client.dart';

/// Global Service Locator instance shared across the application.
final GetIt sl = GetIt.instance;

/// Initializes all core services and feature dependency graphs.
///
/// Must be awaited in `main()` before `runApp(...)`.
Future<void> init({String baseUrl = ''}) async {
  // ===========================================================================
  // Features
  // ===========================================================================
  // Feature: Dashboard
  if (!sl.isRegistered<DashboardBloc>()) {
    sl.registerFactory<DashboardBloc>(
      () => DashboardBloc(
        getGoldPriceUseCase: sl(),
        getExchangeRateUseCase: sl(),
        getCairoWeatherUseCase: sl(),
      ),
    );
  }

  if (!sl.isRegistered<GetGoldPriceUseCase>()) {
    sl.registerLazySingleton<GetGoldPriceUseCase>(
      () => GetGoldPriceUseCase(sl()),
    );
  }
  if (!sl.isRegistered<GetExchangeRateUseCase>()) {
    sl.registerLazySingleton<GetExchangeRateUseCase>(
      () => GetExchangeRateUseCase(sl()),
    );
  }
  if (!sl.isRegistered<GetCairoWeatherUseCase>()) {
    sl.registerLazySingleton<GetCairoWeatherUseCase>(
      () => GetCairoWeatherUseCase(sl()),
    );
  }

  if (!sl.isRegistered<DashboardRepository>()) {
    sl.registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(
        goldRemoteDataSource: sl(),
        exchangeRateRemoteDataSource: sl(),
        weatherRemoteDataSource: sl(),
      ),
    );
  }

  if (!sl.isRegistered<GoldRemoteDataSource>()) {
    sl.registerLazySingleton<GoldRemoteDataSource>(
      () => GoldRemoteDataSourceImpl(dioClient: sl()),
    );
  }
  if (!sl.isRegistered<ExchangeRateRemoteDataSource>()) {
    sl.registerLazySingleton<ExchangeRateRemoteDataSource>(
      () => ExchangeRateRemoteDataSourceImpl(dioClient: sl()),
    );
  }
  if (!sl.isRegistered<WeatherRemoteDataSource>()) {
    sl.registerLazySingleton<WeatherRemoteDataSource>(
      () => WeatherRemoteDataSourceImpl(dioClient: sl()),
    );
  }

  // ===========================================================================
  // Core
  // ===========================================================================
  if (!sl.isRegistered<DioClient>()) {
    sl.registerLazySingleton<DioClient>(() {
      final client = DioClient(baseUrl: baseUrl);
      // Remove Content-Type and Accept on GET requests so Flutter Web avoids
      // unnecessary CORS preflight checks on public JSON endpoints.
      client.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.method.toUpperCase() == 'GET') {
              options.headers.remove(Headers.contentTypeHeader);
              options.headers.remove(Headers.acceptHeader);
              options.contentType = null;
            }
            handler.next(options);
          },
        ),
      );
      return client;
    });
  }

  // ===========================================================================
  // External
  // ===========================================================================
  // Register external SDKs or storage engines here (e.g., SharedPreferences,
  // Hive boxes, Firebase instances).
}
