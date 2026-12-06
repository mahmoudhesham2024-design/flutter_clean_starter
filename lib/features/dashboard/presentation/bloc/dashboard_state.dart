import 'package:equatable/equatable.dart';

import '../../domain/entities/exchange_rate.dart';
import '../../domain/entities/gold_price.dart';
import '../../domain/entities/weather_info.dart';

/// Lifecycle status for an individual dashboard card.
enum CardLoadStatus { initial, loading, loaded, empty, error }

/// Immutable sub-state representing one independent dashboard card.
class CardLoadState<T> extends Equatable {
  const CardLoadState({
    this.status = CardLoadStatus.initial,
    this.data,
    this.errorMessage,
  });

  const CardLoadState.initial() : this(status: CardLoadStatus.initial);

  const CardLoadState.loading() : this(status: CardLoadStatus.loading);

  const CardLoadState.loaded(T data)
    : this(status: CardLoadStatus.loaded, data: data);

  const CardLoadState.empty() : this(status: CardLoadStatus.empty);

  const CardLoadState.error(String message)
    : this(status: CardLoadStatus.error, errorMessage: message);

  final CardLoadStatus status;
  final T? data;
  final String? errorMessage;

  bool get isLoading =>
      status == CardLoadStatus.initial || status == CardLoadStatus.loading;

  @override
  List<Object?> get props => [status, data, errorMessage];
}

/// Root immutable state for [DashboardBloc] holding three independent card
/// sub-states so each card can load, fail, or retry without blocking siblings.
class DashboardState extends Equatable {
  const DashboardState({
    this.gold = const CardLoadState.initial(),
    this.exchangeRate = const CardLoadState.initial(),
    this.weather = const CardLoadState.initial(),
  });

  final CardLoadState<GoldPrice> gold;
  final CardLoadState<ExchangeRate> exchangeRate;
  final CardLoadState<WeatherInfo> weather;

  bool get isAnyLoading =>
      gold.status == CardLoadStatus.loading ||
      exchangeRate.status == CardLoadStatus.loading ||
      weather.status == CardLoadStatus.loading;

  DashboardState copyWith({
    CardLoadState<GoldPrice>? gold,
    CardLoadState<ExchangeRate>? exchangeRate,
    CardLoadState<WeatherInfo>? weather,
  }) {
    return DashboardState(
      gold: gold ?? this.gold,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      weather: weather ?? this.weather,
    );
  }

  @override
  List<Object?> get props => [gold, exchangeRate, weather];
}
