import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/gold_price.dart';
import '../repositories/dashboard_repository.dart';

/// Computes Egypt gold prices (24k and 21k in EGP per gram) from the live XAU
/// USD spot price and USD -> EGP exchange rate.
class GetGoldPriceUseCase implements UseCase<GoldPrice, NoParams> {
  const GetGoldPriceUseCase(this._repository);

  static const double gramsPerTroyOunce = 31.1035;

  final DashboardRepository _repository;

  @override
  Future<Either<Failure, GoldPrice>> call(NoParams params) async {
    final spotResult = await _repository.getGoldSpotQuote();
    return spotResult.fold(
      (failure) async => Left<Failure, GoldPrice>(failure),
      (spot) async {
        final rateResult = await _repository.getExchangeRate();
        return rateResult.fold(Left<Failure, GoldPrice>.new, (rate) {
          final egpPerGram24k =
              (spot.priceUsdPerOunce / gramsPerTroyOunce) * rate.usdToEgp;
          final egpPerGram21k = egpPerGram24k * 21 / 24;

          return Right<Failure, GoldPrice>(
            GoldPrice(
              priceUsdPerOunce: spot.priceUsdPerOunce,
              egpPerGram24k: egpPerGram24k,
              egpPerGram21k: egpPerGram21k,
              updatedAt: spot.updatedAt,
            ),
          );
        });
      },
    );
  }
}
