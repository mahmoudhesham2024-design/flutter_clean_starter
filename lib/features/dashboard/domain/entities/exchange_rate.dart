import 'package:equatable/equatable.dart';

/// USD to EGP foreign exchange rate entity.
class ExchangeRate extends Equatable {
  const ExchangeRate({
    required this.usdToEgp,
    required this.lastUpdatedUtc,
  });

  final double usdToEgp;
  final String lastUpdatedUtc;

  bool get isEmpty => usdToEgp <= 0;

  @override
  List<Object?> get props => [usdToEgp, lastUpdatedUtc];
}
