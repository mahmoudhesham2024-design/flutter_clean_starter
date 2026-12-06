import 'package:dartz/dartz.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/entities/exchange_rate.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/entities/gold_spot_quote.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/entities/raw_weather.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/entities/weather_info.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/usecases/get_cairo_weather_usecase.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/usecases/get_exchange_rate_usecase.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/usecases/get_gold_price_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockDashboardRepository mockRepository;

  setUp(() {
    mockRepository = MockDashboardRepository();
  });

  group('GetGoldPriceUseCase', () {
    test('derives 24k and 21k EGP per gram accurately', () async {
      when(() => mockRepository.getGoldSpotQuote()).thenAnswer(
        (_) async => const Right(
          GoldSpotQuote(
            priceUsdPerOunce: 3110.35,
            currency: 'USD',
            updatedAt: '2026-12-06T15:44:18Z',
          ),
        ),
      );
      when(() => mockRepository.getExchangeRate()).thenAnswer(
        (_) async => const Right(
          ExchangeRate(usdToEgp: 50.0, lastUpdatedUtc: '2026-12-06'),
        ),
      );

      final useCase = GetGoldPriceUseCase(mockRepository);
      final result = await useCase(const NoParams());

      expect(result.isRight(), isTrue);
      result.fold((_) => fail('Expected Right'), (gold) {
        expect(gold.egpPerGram24k, closeTo(5000.0, 0.0001));
        expect(gold.egpPerGram21k, closeTo(4375.0, 0.0001));
      });
    });

    test('returns Failure when spot quote fails', () async {
      when(() => mockRepository.getGoldSpotQuote()).thenAnswer(
        (_) async => const Left(NetworkFailure('Offline')),
      );

      final useCase = GetGoldPriceUseCase(mockRepository);
      final result = await useCase(const NoParams());

      expect(result, const Left(NetworkFailure('Offline')));
    });
  });

  group('GetExchangeRateUseCase', () {
    test('returns ExchangeRate from repository', () async {
      const rate = ExchangeRate(
        usdToEgp: 53.9218,
        lastUpdatedUtc: '2026-12-06',
      );
      when(
        () => mockRepository.getExchangeRate(),
      ).thenAnswer((_) async => const Right(rate));

      final useCase = GetExchangeRateUseCase(mockRepository);
      final result = await useCase(const NoParams());

      expect(result, const Right(rate));
    });
  });

  group('GetCairoWeatherUseCase', () {
    test('maps WMO code 2 to Arabic label and partlyCloudy type', () async {
      when(() => mockRepository.getCairoRawWeather()).thenAnswer(
        (_) async => const Right(
          RawWeather(
            temperatureC: 16.9,
            humidityPercent: 56,
            weatherCode: 2,
            windSpeedKmh: 8.4,
            time: '2026-12-06T17:30',
          ),
        ),
      );

      final useCase = GetCairoWeatherUseCase(mockRepository);
      final result = await useCase(const NoParams());

      expect(result.isRight(), isTrue);
      result.fold((_) => fail('Expected Right'), (weather) {
        expect(weather.conditionLabelAr, 'غائم جزئياً');
        expect(weather.conditionType, WeatherConditionType.partlyCloudy);
      });
    });
  });
}
