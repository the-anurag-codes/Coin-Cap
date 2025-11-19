import 'dart:convert';
import 'package:coin_cap/core/constants/app_constants.dart';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class CoinGeckoApiService implements ApiService {
  @override
  Future<List<Map<String, dynamic>>> fetchCryptoData({
    required String currency,
    required int page,
    required int perPage,
  }) async {
    try {
      final uri = Uri.parse(
        '${AppConstants.baseUrl}/coins/markets?vs_currency=$currency&order=market_cap_desc&per_page=$perPage&page=$page',
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw ApiException('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
}
