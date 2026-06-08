import 'package:equatable/equatable.dart';
import '../models/asset.dart';

/// Base event class for the Ticker BLoC.
/// Inherits from [Equatable] to allow Bloc to detect state/event modifications.
abstract class TickerEvent extends Equatable {
  const TickerEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered to initialize the ticker stream subscription.
class StartTicker extends TickerEvent {
  const StartTicker();
}

/// Internal event dispatched whenever the repository stream emits a new list of assets.
class TickerUpdated extends TickerEvent {
  final List<Asset> assets;
  const TickerUpdated(this.assets);

  @override
  List<Object?> get props => [assets];
}

/// Triggered to temporarily pause listening to the ticker stream.
class PauseTicker extends TickerEvent {
  const PauseTicker();
}

/// Triggered to resume listening to the ticker stream.
class ResumeTicker extends TickerEvent {
  const ResumeTicker();
}

/// Dispatched when the user selects a specific asset to view its details.
class SelectAsset extends TickerEvent {
  final String assetId;
  const SelectAsset(this.assetId);

  @override
  List<Object?> get props => [assetId];
}

/// Dispatched to toggle favorite status for a specific asset.
class ToggleFavorite extends TickerEvent {
  final String assetId;
  const ToggleFavorite(this.assetId);

  @override
  List<Object?> get props => [assetId];
}

/// Dispatched when the user wants to adjust the live streaming update frequency.
class UpdateInterval extends TickerEvent {
  final Duration interval;
  const UpdateInterval(this.interval);

  @override
  List<Object?> get props => [interval];
}
