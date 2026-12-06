import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/exchange_rate_model.dart';

/// Remote data source for fetching the live USD -> EGP exchange rate.
abstract class ExchangeRateRemoteDataSource {
  Future<ExchangeRateModel> getExchangeRate();
}

class ExchangeRateRemoteDataSourceImpl implements ExchangeRateRemoteDataSource {
  const ExchangeRateRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  static const String _endpoint = 'https://open.er-api.com/v6/latest/USD';

  final DioClient _dioClient;

  @override
  Future<ExchangeRateModel> getExchangeRate() async {
    final response = await _dioClient.get<dynamic>(_endpoint);
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw ServerException(
        message: 'استجابة غير متوقعة من خدمة أسعار الصرف.',
        statusCode: response.statusCode,
      );
    }
    return ExchangeRateModel.fromJson(data);
  }
}
