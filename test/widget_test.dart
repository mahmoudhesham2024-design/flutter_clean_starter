import 'package:dartz/dartz.dart';
import 'package:flutter_clean_starter/core/di/injection_container.dart' as di;
import 'package:flutter_clean_starter/features/dashboard/domain/entities/exchange_rate.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/entities/gold_spot_quote.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/entities/raw_weather.dart';
import 'package:flutter_clean_starter/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:flutter_clean_starter/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late _MockDashboardRepository mockRepository;

  setUp(() async {
    await di.sl.reset();
    mockRepository = _MockDashboardRepository();

    when(() => mockRepository.getGoldSpotQuote()).thenAnswer(
      (_) async => const Right(
        GoldSpotQuote(
          priceUsdPerOunce: 3795.15,
          currency: 'USD',
          updatedAt: '2026-12-06T15:44:18Z',
        ),
      ),
    );
    when(() => mockRepository.getExchangeRate()).thenAnswer(
      (_) async => const Right(
        ExchangeRate(
          usdToEgp: 53.9218,
          lastUpdatedUtc: 'Sun, 06 Dec 2026 00:02:31 +0000',
        ),
      ),
    );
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

    di.sl.registerLazySingleton<DashboardRepository>(() => mockRepository);
    await di.init();
  });

  tearDown(() async {
    await di.sl.reset();
  });

  testWidgets('StarterApp renders DashboardPage with all three live cards', (
    tester,
  ) async {
    await tester.pumpWidget(const StarterApp());
    await tester.pumpAndSettle();

    expect(find.text('لوحة المتابعة اليومية'), findsOneWidget);
    expect(find.text('أسعار الذهب في مصر'), findsOneWidget);
    expect(find.text('سعر صرف الدولار'), findsOneWidget);
    expect(find.text('الطقس في القاهرة'), findsOneWidget);
  });
}
