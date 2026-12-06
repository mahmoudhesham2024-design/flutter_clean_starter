import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/exchange_rate.dart';
import '../entities/gold_spot_quote.dart';
import '../entities/raw_weather.dart';

/// Abstract domain repository contract for fetching live dashboard market and
/// weather data.
abstract class DashboardRepository {
  /// Fetches the live XAU gold spot price in USD per troy ounce.
  Future<Either<Failure, GoldSpotQuote>> getGoldSpotQuote();

  /// Fetches the live USD to EGP exchange rate.
  Future<Either<Failure, ExchangeRate>> getExchangeRate();

  /// Fetches raw current weather metrics for Cairo.
  Future<Either<Failure, RawWeather>> getCairoRawWeather();
}
