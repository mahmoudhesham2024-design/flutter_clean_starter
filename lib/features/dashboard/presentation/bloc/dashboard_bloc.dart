import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/exchange_rate.dart';
import '../../domain/entities/gold_price.dart';
import '../../domain/entities/weather_info.dart';
import '../../domain/usecases/get_cairo_weather_usecase.dart';
import '../../domain/usecases/get_exchange_rate_usecase.dart';
import '../../domain/usecases/get_gold_price_usecase.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

/// Manages the three independent dashboard card sub-states (Gold, USD -> EGP,
/// and Cairo Weather) via domain use cases.
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({
    required GetGoldPriceUseCase getGoldPriceUseCase,
    required GetExchangeRateUseCase getExchangeRateUseCase,
    required GetCairoWeatherUseCase getCairoWeatherUseCase,
  }) : _getGoldPriceUseCase = getGoldPriceUseCase,
       _getExchangeRateUseCase = getExchangeRateUseCase,
       _getCairoWeatherUseCase = getCairoWeatherUseCase,
       super(const DashboardState()) {
    on<DashboardLoadAllRequested>(_onLoadAllRequested);
    on<DashboardGoldRequested>(_onGoldRequested);
    on<DashboardExchangeRateRequested>(_onExchangeRateRequested);
    on<DashboardWeatherRequested>(_onWeatherRequested);
  }

  final GetGoldPriceUseCase _getGoldPriceUseCase;
  final GetExchangeRateUseCase _getExchangeRateUseCase;
  final GetCairoWeatherUseCase _getCairoWeatherUseCase;

  Future<void> _onLoadAllRequested(
    DashboardLoadAllRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(
      state.copyWith(
        gold: const CardLoadState.loading(),
        exchangeRate: const CardLoadState.loading(),
        weather: const CardLoadState.loading(),
      ),
    );

    final goldFuture = _getGoldPriceUseCase(const NoParams());
    final rateFuture = _getExchangeRateUseCase(const NoParams());
    final weatherFuture = _getCairoWeatherUseCase(const NoParams());

    final goldResult = await goldFuture;
    final rateResult = await rateFuture;
    final weatherResult = await weatherFuture;

    emit(
      state.copyWith(
        gold: _mapGoldResult(goldResult),
        exchangeRate: _mapExchangeRateResult(rateResult),
        weather: _mapWeatherResult(weatherResult),
      ),
    );
  }

  Future<void> _onGoldRequested(
    DashboardGoldRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(gold: const CardLoadState.loading()));
    final result = await _getGoldPriceUseCase(const NoParams());
    emit(state.copyWith(gold: _mapGoldResult(result)));
  }

  Future<void> _onExchangeRateRequested(
    DashboardExchangeRateRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(exchangeRate: const CardLoadState.loading()));
    final result = await _getExchangeRateUseCase(const NoParams());
    emit(state.copyWith(exchangeRate: _mapExchangeRateResult(result)));
  }

  Future<void> _onWeatherRequested(
    DashboardWeatherRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(weather: const CardLoadState.loading()));
    final result = await _getCairoWeatherUseCase(const NoParams());
    emit(state.copyWith(weather: _mapWeatherResult(result)));
  }

  CardLoadState<GoldPrice> _mapGoldResult(Either<Failure, GoldPrice> result) {
    return result.fold(
      (failure) => CardLoadState.error(failure.message),
      (gold) => gold.isEmpty
          ? const CardLoadState.empty()
          : CardLoadState.loaded(gold),
    );
  }

  CardLoadState<ExchangeRate> _mapExchangeRateResult(
    Either<Failure, ExchangeRate> result,
  ) {
    return result.fold(
      (failure) => CardLoadState.error(failure.message),
      (rate) => rate.isEmpty
          ? const CardLoadState.empty()
          : CardLoadState.loaded(rate),
    );
  }

  CardLoadState<WeatherInfo> _mapWeatherResult(
    Either<Failure, WeatherInfo> result,
  ) {
    return result.fold(
      (failure) => CardLoadState.error(failure.message),
      (weather) => weather.isEmpty
          ? const CardLoadState.empty()
          : CardLoadState.loaded(weather),
    );
  }
}
