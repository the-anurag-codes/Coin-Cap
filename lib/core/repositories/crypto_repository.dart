import '../models/crypto_model.dart';

abstract class CryptoRepository {
  Future<List<CryptoModel>> getCryptoList({
    required String currency,
    required int page,
    required int perPage,
  });
}
