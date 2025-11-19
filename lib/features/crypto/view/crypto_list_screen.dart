import 'package:coin_cap/features/crypto/view/widgets/crypto_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/viewmodels/crypto_viewmodel.dart';

class CryptoListScreen extends StatefulWidget {
  const CryptoListScreen({super.key});

  @override
  State<CryptoListScreen> createState() => _CryptoListScreenState();
}

class _CryptoListScreenState extends State<CryptoListScreen> {
  final ScrollController _scrollController = ScrollController();
  static const int _nextPageThreshold = 200; // px from bottom

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<CryptoViewModel>();
      vm.fetchCryptoData();
      _scrollController.addListener(() {
        if (!_scrollController.hasClients) return;
        final max = _scrollController.position.maxScrollExtent;
        final pos = _scrollController.position.pixels;
        if (max - pos <= _nextPageThreshold &&
            vm.hasMore &&
            !vm.isFetchingMore) {
          vm.fetchNextPage();
        }
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crypto Tracker'),
        surfaceTintColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Consumer<CryptoViewModel>(
              builder: (context, vm, _) {
                return DropdownButton<String>(
                  value: vm.selectedCurrency,
                  icon: const Icon(Icons.currency_exchange),
                  underline: const SizedBox(),
                  items: vm.currencies.map((c) {
                    return DropdownMenuItem(
                      value: c['code'],
                      child: Text(c['name']!),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) vm.changeCurrency(v);
                  },
                );
              },
            ),
          ),
        ],
      ),
      body: Consumer<CryptoViewModel>(
        builder: (context, vm, _) {
          if (vm.state == ViewState.loading && vm.cryptoList.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (vm.state == ViewState.error && vm.cryptoList.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(vm.errorMessage),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: vm.fetchCryptoData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: vm.refresh,
            child: ListView.builder(
              controller: _scrollController,
              itemCount: vm.cryptoList.length + (vm.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < vm.cryptoList.length) {
                  final crypto = vm.cryptoList[index];
                  return CryptoListTile(
                    crypto: crypto,
                    currencySymbol: vm.getCurrencySymbol(),
                  );
                }

                // footer loader
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
