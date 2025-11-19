import '../models/crypto_model.dart';
import '../services/api_service.dart';
import 'crypto_repository.dart';

class CryptoRepositoryImpl implements CryptoRepository {
  final ApiService apiService;

  CryptoRepositoryImpl({required this.apiService});

  @override
  Future<List<CryptoModel>> getCryptoList({
    required String currency,
    required int page,
    required int perPage,
  }) async {
    final data = await apiService.fetchCryptoData(
      currency: currency,
      page: page,
      perPage: perPage,
    );
    return data.map((json) => CryptoModel.fromJson(json)).toList();
  }
}
