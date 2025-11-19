import 'package:coin_cap/core/viewmodels/crypto_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/repositories/crypto_repository_impl.dart';
import 'core/services/crypto_api_service.dart';
import 'features/crypto/view/crypto_list_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CryptoViewModel(
        cryptoRepository: CryptoRepositoryImpl(
          apiService: CoinGeckoApiService(),
        ),
      ),
      child: MaterialApp(
        title: 'Crypto Tracker',
        theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
        home: const CryptoListScreen(),
      ),
    );
  }
}
