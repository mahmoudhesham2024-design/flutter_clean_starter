import 'package:equatable/equatable.dart';

/// Derived gold prices in Egypt (24k and 21k in EGP per gram).
class GoldPrice extends Equatable {
  const GoldPrice({
    required this.priceUsdPerOunce,
    required this.egpPerGram24k,
    required this.egpPerGram21k,
    required this.updatedAt,
  });

  final double priceUsdPerOunce;
  final double egpPerGram24k;
  final double egpPerGram21k;
  final String updatedAt;

  bool get isEmpty => priceUsdPerOunce <= 0 || egpPerGram24k <= 0;

  @override
  List<Object?> get props => [
    priceUsdPerOunce,
    egpPerGram24k,
    egpPerGram21k,
    updatedAt,
  ];
}
