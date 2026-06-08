import 'dart:async';
import 'dart:math';
import '../models/asset.dart';

/// Repository that simulates a real-time data stream of assets (Crypto and Stocks).
/// In a production app, this would connect to a WebSocket, gRPC stream, or polling API.
class TickerRepository {
  final Random _random = Random();

  // Initial set of simulated assets
  final List<Asset> _initialAssets = [
    const Asset(id: '1', name: 'Bitcoin', symbol: 'BTC', currentPrice: 68500.0, priceHistory: [68500.0]),
    const Asset(id: '2', name: 'Ethereum', symbol: 'ETH', currentPrice: 3450.0, priceHistory: [3450.0]),
    const Asset(id: '3', name: 'Solana', symbol: 'SOL', currentPrice: 145.0, priceHistory: [145.0]),
    const Asset(id: '4', name: 'Apple Inc.', symbol: 'AAPL', currentPrice: 175.0, priceHistory: [175.0]),
    const Asset(id: '5', name: 'Nvidia Corp.', symbol: 'NVDA', currentPrice: 850.0, priceHistory: [850.0]),
    const Asset(id: '6', name: 'Tesla Inc.', symbol: 'TSLA', currentPrice: 170.0, priceHistory: [170.0]),
  ];

  /// Generates a continuous stream of updated assets.
  /// Each event emits the full list of assets, with their current prices randomly fluctuated.
  Stream<List<Asset>> getTickerStream(Duration interval) async* {
    // Initialize standard assets with their starting price
    List<Asset> activeAssets = _initialAssets.map((asset) {
      // Generate some initial history so the chart isn't just a single point
      List<double> history = [asset.currentPrice];
      double runningPrice = asset.currentPrice;
      for (int j = 0; j < 15; j++) {
        final changePercent = (_random.nextDouble() * 2.0) - 1.0; // -1% to +1%
        runningPrice = runningPrice * (1 + (changePercent / 100));
        history.add(runningPrice);
      }
      return asset.copyWith(
        currentPrice: runningPrice,
        priceHistory: history,
      );
    }).toList();

    // Yield the initial population
    yield List.from(activeAssets);

    // Keep updating prices in a loop at the specified interval
    while (true) {
      await Future.delayed(interval);
      
      for (int i = 0; i < activeAssets.length; i++) {
        final asset = activeAssets[i];
        
        // Fluctuated change: -1.2% to +1.2%
        final changePercent = (_random.nextDouble() * 2.4) - 1.2;
        final newPrice = asset.currentPrice * (1 + (changePercent / 100));
        
        final history = List<double>.from(asset.priceHistory);
        history.add(newPrice);
        
        // Keep the history size bounded (e.g., last 20 elements) for the UI chart
        if (history.length > 20) {
          history.removeAt(0);
        }

        activeAssets[i] = asset.copyWith(
          currentPrice: newPrice,
          priceHistory: history,
        );
      }
      
      yield List.from(activeAssets);
    }
  }
}
