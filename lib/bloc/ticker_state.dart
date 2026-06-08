import 'package:equatable/equatable.dart';
import '../models/asset.dart';

/// Base state class for the Ticker BLoC.
abstract class TickerState extends Equatable {
  const TickerState();

  @override
  List<Object?> get props => [];
}

/// Initial state, when BLoC is created but stream hasn't started yet.
class TickerInitial extends TickerState {
  const TickerInitial();
}

/// Loading state, indicating assets list is being loaded initially.
class TickerLoading extends TickerState {
  const TickerLoading();
}

/// Success state containing the active live assets data and controller states.
class TickerSuccess extends TickerState {
  final List<Asset> assets;
  final String? selectedAssetId;
  final bool isPaused;
  final Duration interval;

  const TickerSuccess({
    required this.assets,
    this.selectedAssetId,
    this.isPaused = false,
    this.interval = const Duration(seconds: 1),
  });

  /// Convenience getter to fetch the currently selected Asset instance.
  Asset? get selectedAsset {
    if (selectedAssetId == null) return null;
    for (final asset in assets) {
      if (asset.id == selectedAssetId) return asset;
    }
    return null;
  }

  /// Create a clone of the success state with custom modifications.
  TickerSuccess copyWith({
    List<Asset>? assets,
    String? selectedAssetId,
    bool? isPaused,
    Duration? interval,
  }) {
    return TickerSuccess(
      assets: assets ?? this.assets,
      selectedAssetId: selectedAssetId ?? this.selectedAssetId,
      isPaused: isPaused ?? this.isPaused,
      interval: interval ?? this.interval,
    );
  }

  @override
  List<Object?> get props => [assets, selectedAssetId, isPaused, interval];
}

/// Failure state when an error occurs in the repository or stream.
class TickerFailure extends TickerState {
  final String errorMessage;

  const TickerFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
