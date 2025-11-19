import 'package:flutter/foundation.dart';
import '../models/crypto_model.dart';
import '../repositories/crypto_repository.dart';

enum ViewState { initial, loading, success, error, loadingMore }

class CryptoViewModel extends ChangeNotifier {
  final CryptoRepository cryptoRepository;
  CryptoViewModel({required this.cryptoRepository});

  static const int perPage = 50;

  ViewState _state = ViewState.initial;
  List<CryptoModel> _cryptoList = [];
  String _errorMessage = '';
  String _selectedCurrency = 'usd';

  // in-memory cache per currency
  final Map<String, List<CryptoModel>> _cache = {};

  // pagination
  int _page = 1;
  bool _isFetching = false;
  bool _hasMore = true;

  // getters
  ViewState get state => _state;
  List<CryptoModel> get cryptoList => _cryptoList;
  String get errorMessage => _errorMessage;
  String get selectedCurrency => _selectedCurrency;
  bool get isFetchingMore => _isFetching && _state == ViewState.loadingMore;
  bool get hasMore => _hasMore;

  final List<Map<String, String>> currencies = [
    {'code': 'usd', 'symbol': '\$', 'name': 'USD'},
    {'code': 'inr', 'symbol': '₹', 'name': 'INR'},
  ];

  String getCurrencySymbol() {
    try {
      return currencies.firstWhere(
        (c) => c['code'] == _selectedCurrency,
        orElse: () => {'symbol': '\$'},
      )['symbol']!;
    } catch (_) {
      return '\$';
    }
  }

  Future<void> fetchCryptoData({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _cache.containsKey(_selectedCurrency) &&
        _cache[_selectedCurrency]!.isNotEmpty) {
      _cryptoList = _cache[_selectedCurrency]!;
      _state = ViewState.success;
      _hasMore = _cryptoList.length % perPage == 0;
      notifyListeners();
      return;
    }

    // reset pagination for fresh load
    _page = 1;
    _hasMore = true;
    await _fetchPage(replace: true);
  }

  Future<void> fetchNextPage() async {
    if (_isFetching || !_hasMore) return;
    _page += 1;
    await _fetchPage(replace: false);
  }

  Future<void> _fetchPage({required bool replace}) async {
    _isFetching = true;
    _state = replace ? ViewState.loading : ViewState.loadingMore;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await cryptoRepository.getCryptoList(
        currency: _selectedCurrency,
        page: _page,
        perPage: perPage,
      );

      _hasMore = result.length >= perPage;

      if (replace) {
        _cryptoList = result;
        _cache[_selectedCurrency] = List.from(result);
      } else {
        _cryptoList = List.from(_cryptoList)..addAll(result);
        _cache[_selectedCurrency] = List.from(_cache[_selectedCurrency] ?? [])
          ..addAll(result);
      }

      _state = ViewState.success;
    } catch (e) {
      _state = ViewState.error;
      _errorMessage = e is Exception ? e.toString() : 'An error occurred';
      if (!replace && _page > 1) _page -= 1;
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  void changeCurrency(String currency) {
    if (_selectedCurrency == currency) return;
    _selectedCurrency = currency;
    fetchCryptoData();
  }

  Future<void> refresh() async {
    _cache.remove(_selectedCurrency);
    await fetchCryptoData(forceRefresh: true);
  }
}
