import 'package:equatable/equatable.dart';

/// Represents a financial asset (Stock or Cryptocurrency) in our application.
/// Inherits from [Equatable] to facilitate clean state comparison in BLoC.
class Asset extends Equatable {
  final String id;
  final String name;
  final String symbol;
  final double currentPrice;
  final List<double> priceHistory;
  final bool isFavorite;

  const Asset({
    required this.id,
    required this.name,
    required this.symbol,
    required this.currentPrice,
    required this.priceHistory,
    this.isFavorite = false,
  });

  /// Calculates the percentage change from the first recorded price in the history.
  double get changePercentage {
    if (priceHistory.isEmpty || priceHistory.first == 0) return 0.0;
    return ((currentPrice - priceHistory.first) / priceHistory.first) * 100;
  }

  /// Helper to create a copy of the [Asset] with updated fields.
  Asset copyWith({
    String? id,
    String? name,
    String? symbol,
    double? currentPrice,
    List<double>? priceHistory,
    bool? isFavorite,
  }) {
    return Asset(
      id: id ?? this.id,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      currentPrice: currentPrice ?? this.currentPrice,
      priceHistory: priceHistory ?? List.from(this.priceHistory),
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object?> get props => [id, name, symbol, currentPrice, priceHistory, isFavorite];
}
