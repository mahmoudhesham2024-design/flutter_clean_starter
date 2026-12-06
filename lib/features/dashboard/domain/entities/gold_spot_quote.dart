import 'package:equatable/equatable.dart';

/// Raw gold spot quote returned by the gold market endpoint in USD per troy
/// ounce.
class GoldSpotQuote extends Equatable {
  const GoldSpotQuote({
    required this.priceUsdPerOunce,
    required this.currency,
    required this.updatedAt,
  });

  final double priceUsdPerOunce;
  final String currency;
  final String updatedAt;

  @override
  List<Object?> get props => [priceUsdPerOunce, currency, updatedAt];
}
