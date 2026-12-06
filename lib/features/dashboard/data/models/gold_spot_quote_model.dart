import '../../../../core/error/exceptions.dart';
import '../../domain/entities/gold_spot_quote.dart';

/// Data model for parsing the XAU gold price JSON payload.
class GoldSpotQuoteModel extends GoldSpotQuote {
  const GoldSpotQuoteModel({
    required super.priceUsdPerOunce,
    required super.currency,
    required super.updatedAt,
  });

  factory GoldSpotQuoteModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    if (rawPrice is! num) {
      throw const ServerException(
        message: 'بيانات سعر الذهب غير صالحة أو غير مكتملة.',
      );
    }

    return GoldSpotQuoteModel(
      priceUsdPerOunce: rawPrice.toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      updatedAt: json['updatedAt'] as String? ?? '',
    );
  }
}
