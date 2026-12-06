import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/entities/exchange_rate.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/entities/gold_price.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/entities/weather_info.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/usecases/get_cairo_weather_usecase.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/usecases/get_exchange_rate_usecase.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/usecases/get_gold_price_usecase.dart';
import 'package:flutter_clean_starter/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:flutter_clean_starter/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:flutter_clean_starter/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetGoldPriceUseCase extends Mock implements GetGoldPriceUseCase {}

class MockGetExchangeRateUseCase extends Mock
    implements GetExchangeRateUseCase {}

class MockGetCairoWeatherUseCase extends Mock
    implements GetCairoWeatherUseCase {}

void main() {
  late MockGetGoldPriceUseCase mockGetGoldPriceUseCase;
  late MockGetExchangeRateUseCase mockGetExchangeRateUseCase;
  late MockGetCairoWeatherUseCase mockGetCairoWeatherUseCase;

  const sampleGold = GoldPrice(
    priceUsdPerOunce: 3795.15,
    egpPerGram24k: 6579.23,
    egpPerGram21k: 5756.83,
    updatedAt: '2026-12-06T15:44:18Z',
  );

  const emptyGold = GoldPrice(
    priceUsdPerOunce: 0,
    egpPerGram24k: 0,
    egpPerGram21k: 0,
    updatedAt: '',
  );

  const sampleRate = ExchangeRate(
    usdToEgp: 53.9218,
    lastUpdatedUtc: 'Sun, 06 Dec 2026 00:02:31 +0000',
  );

  const emptyRate = ExchangeRate(usdToEgp: 0, lastUpdatedUtc: '');

  const sampleWeather = WeatherInfo(
    temperatureC: 16.9,
    humidityPercent: 56,
    weatherCode: 2,
    windSpeedKmh: 8.4,
    time: '2026-12-06T17:30',
    conditionLabelAr: 'غائم جزئياً',
    conditionType: WeatherConditionType.partlyCloudy,
  );

  const emptyWeather = WeatherInfo(
    temperatureC: 0,
    humidityPercent: 0,
    weatherCode: 0,
    windSpeedKmh: 0,
    time: '',
    conditionLabelAr: 'سماء صافية',
    conditionType: WeatherConditionType.clear,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    mockGetGoldPriceUseCase = MockGetGoldPriceUseCase();
    mockGetExchangeRateUseCase = MockGetExchangeRateUseCase();
    mockGetCairoWeatherUseCase = MockGetCairoWeatherUseCase();
  });

  DashboardBloc buildBloc() {
    return DashboardBloc(
      getGoldPriceUseCase: mockGetGoldPriceUseCase,
      getExchangeRateUseCase: mockGetExchangeRateUseCase,
      getCairoWeatherUseCase: mockGetCairoWeatherUseCase,
    );
  }

  group('DashboardBloc', () {
    test('starts with initial state for all three cards', () {
      final bloc = buildBloc();
      expect(bloc.state, const DashboardState());
      bloc.close();
    });

    group('Gold price usecase', () {
      blocTest<DashboardBloc, DashboardState>(
        'emits [loading, loaded] when GetGoldPriceUseCase succeeds',
        build: () {
          when(
            () => mockGetGoldPriceUseCase(const NoParams()),
          ).thenAnswer((_) async => const Right(sampleGold));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DashboardGoldRequested()),
        expect: () => [
          const DashboardState(gold: CardLoadState.loading()),
          const DashboardState(gold: CardLoadState.loaded(sampleGold)),
        ],
        verify: (_) {
          verify(() => mockGetGoldPriceUseCase(const NoParams())).called(1);
        },
      );

      blocTest<DashboardBloc, DashboardState>(
        'emits [loading, empty] when GetGoldPriceUseCase returns empty gold',
        build: () {
          when(
            () => mockGetGoldPriceUseCase(const NoParams()),
          ).thenAnswer((_) async => const Right(emptyGold));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DashboardGoldRequested()),
        expect: () => [
          const DashboardState(gold: CardLoadState.loading()),
          const DashboardState(gold: CardLoadState.empty()),
        ],
      );

      blocTest<DashboardBloc, DashboardState>(
        'emits [loading, error] when GetGoldPriceUseCase fails',
        build: () {
          when(() => mockGetGoldPriceUseCase(const NoParams())).thenAnswer(
            (_) async => const Left(NetworkFailure('No internet connection')),
          );
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DashboardGoldRequested()),
        expect: () => [
          const DashboardState(gold: CardLoadState.loading()),
          const DashboardState(
            gold: CardLoadState.error('No internet connection'),
          ),
        ],
      );
    });

    group('Exchange rate usecase', () {
      blocTest<DashboardBloc, DashboardState>(
        'emits [loading, loaded] when GetExchangeRateUseCase succeeds',
        build: () {
          when(
            () => mockGetExchangeRateUseCase(const NoParams()),
          ).thenAnswer((_) async => const Right(sampleRate));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DashboardExchangeRateRequested()),
        expect: () => [
          const DashboardState(exchangeRate: CardLoadState.loading()),
          const DashboardState(exchangeRate: CardLoadState.loaded(sampleRate)),
        ],
        verify: (_) {
          verify(() => mockGetExchangeRateUseCase(const NoParams())).called(1);
        },
      );

      blocTest<DashboardBloc, DashboardState>(
        'emits [loading, empty] when GetExchangeRateUseCase returns zero rate',
        build: () {
          when(
            () => mockGetExchangeRateUseCase(const NoParams()),
          ).thenAnswer((_) async => const Right(emptyRate));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DashboardExchangeRateRequested()),
        expect: () => [
          const DashboardState(exchangeRate: CardLoadState.loading()),
          const DashboardState(exchangeRate: CardLoadState.empty()),
        ],
      );

      blocTest<DashboardBloc, DashboardState>(
        'emits [loading, error] when GetExchangeRateUseCase fails',
        build: () {
          when(() => mockGetExchangeRateUseCase(const NoParams())).thenAnswer(
            (_) async => const Left(ServerFailure('FX service unavailable')),
          );
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DashboardExchangeRateRequested()),
        expect: () => [
          const DashboardState(exchangeRate: CardLoadState.loading()),
          const DashboardState(
            exchangeRate: CardLoadState.error('FX service unavailable'),
          ),
        ],
      );
    });

    group('Cairo weather usecase', () {
      blocTest<DashboardBloc, DashboardState>(
        'emits [loading, loaded] when GetCairoWeatherUseCase succeeds',
        build: () {
          when(
            () => mockGetCairoWeatherUseCase(const NoParams()),
          ).thenAnswer((_) async => const Right(sampleWeather));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DashboardWeatherRequested()),
        expect: () => [
          const DashboardState(weather: CardLoadState.loading()),
          const DashboardState(weather: CardLoadState.loaded(sampleWeather)),
        ],
        verify: (_) {
          verify(() => mockGetCairoWeatherUseCase(const NoParams())).called(1);
        },
      );

      blocTest<DashboardBloc, DashboardState>(
        'emits [loading, empty] when GetCairoWeatherUseCase returns empty data',
        build: () {
          when(
            () => mockGetCairoWeatherUseCase(const NoParams()),
          ).thenAnswer((_) async => const Right(emptyWeather));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DashboardWeatherRequested()),
        expect: () => [
          const DashboardState(weather: CardLoadState.loading()),
          const DashboardState(weather: CardLoadState.empty()),
        ],
      );

      blocTest<DashboardBloc, DashboardState>(
        'emits [loading, error] when GetCairoWeatherUseCase fails',
        build: () {
          when(() => mockGetCairoWeatherUseCase(const NoParams())).thenAnswer(
            (_) async => const Left(ServerFailure('Weather API error')),
          );
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DashboardWeatherRequested()),
        expect: () => [
          const DashboardState(weather: CardLoadState.loading()),
          const DashboardState(
            weather: CardLoadState.error('Weather API error'),
          ),
        ],
      );
    });

    group('DashboardLoadAllRequested', () {
      blocTest<DashboardBloc, DashboardState>(
        'loads all three cards and isolates partial failures',
        build: () {
          when(
            () => mockGetGoldPriceUseCase(const NoParams()),
          ).thenAnswer((_) async => const Right(sampleGold));
          when(
            () => mockGetExchangeRateUseCase(const NoParams()),
          ).thenAnswer((_) async => const Right(sampleRate));
          when(() => mockGetCairoWeatherUseCase(const NoParams())).thenAnswer(
            (_) async => const Left(NetworkFailure('Offline')),
          );
          return buildBloc();
        },
        act: (bloc) => bloc.add(const DashboardLoadAllRequested()),
        expect: () => [
          const DashboardState(
            gold: CardLoadState.loading(),
            exchangeRate: CardLoadState.loading(),
            weather: CardLoadState.loading(),
          ),
          const DashboardState(
            gold: CardLoadState.loaded(sampleGold),
            exchangeRate: CardLoadState.loaded(sampleRate),
            weather: CardLoadState.error('Offline'),
          ),
        ],
      );
    });
  });
}
