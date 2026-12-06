import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/exchange_rate.dart';
import '../repositories/dashboard_repository.dart';

/// Fetches the current USD -> EGP exchange rate.
class GetExchangeRateUseCase implements UseCase<ExchangeRate, NoParams> {
  const GetExchangeRateUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Either<Failure, ExchangeRate>> call(NoParams params) {
    return _repository.getExchangeRate();
  }
}
