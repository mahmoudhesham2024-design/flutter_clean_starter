import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/gold_spot_quote_model.dart';

/// Remote data source for fetching the live XAU gold spot price.
abstract class GoldRemoteDataSource {
  Future<GoldSpotQuoteModel> getGoldSpotQuote();
}

class GoldRemoteDataSourceImpl implements GoldRemoteDataSource {
  const GoldRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  static const String _endpoint = 'https://api.gold-api.com/price/XAU';

  final DioClient _dioClient;

  @override
  Future<GoldSpotQuoteModel> getGoldSpotQuote() async {
    final response = await _dioClient.get<dynamic>(_endpoint);
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw ServerException(
        message: 'استجابة غير متوقعة من خدمة أسعار الذهب.',
        statusCode: response.statusCode,
      );
    }
    return GoldSpotQuoteModel.fromJson(data);
  }
}
