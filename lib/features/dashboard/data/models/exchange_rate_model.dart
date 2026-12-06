import '../../../../core/error/exceptions.dart';
import '../../domain/entities/exchange_rate.dart';

/// Data model for parsing the USD -> EGP exchange rate JSON payload.
class ExchangeRateModel extends ExchangeRate {
  const ExchangeRateModel({
    required super.usdToEgp,
    required super.lastUpdatedUtc,
  });

  factory ExchangeRateModel.fromJson(Map<String, dynamic> json) {
    final result = json['result'];
    if (result != 'success') {
      throw const ServerException(
        message: 'فشل الخادم في إرجاع سعر الصرف بنجاح.',
      );
    }

    final rates = json['rates'];
    if (rates is! Map<String, dynamic>) {
      throw const ServerException(
        message: 'بيانات أسعار الصرف غير متوفرة في الاستجابة.',
      );
    }

    final rawEgp = rates['EGP'];
    if (rawEgp is! num) {
      throw const ServerException(
        message: 'سعر الجنيه المصري (EGP) غير موجود في الاستجابة.',
      );
    }

    return ExchangeRateModel(
      usdToEgp: rawEgp.toDouble(),
      lastUpdatedUtc: json['time_last_update_utc'] as String? ?? '',
    );
  }
}
