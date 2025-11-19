abstract class ApiService {
  Future<List<Map<String, dynamic>>> fetchCryptoData({
    required String currency,
    required int page,
    required int perPage,
  });
}
