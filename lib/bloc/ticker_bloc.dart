import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/asset.dart';
import '../repositories/ticker_repository.dart';
import 'ticker_event.dart';
import 'ticker_state.dart';

/// The core Business Logic Component coordinating data flow between the repository and UI.
class TickerBloc extends Bloc<TickerEvent, TickerState> {
  final TickerRepository _tickerRepository;
  
  // Keep a reference to the active stream subscription
  StreamSubscription<List<Asset>>? _tickerSubscription;
  
  // Track user favorites locally in BLoC state to merge with incoming repository ticks
  final Set<String> _favorites = {};
  
  // Track the current update interval
  Duration _currentInterval = const Duration(seconds: 1);

  TickerBloc({required TickerRepository tickerRepository})
      : _tickerRepository = tickerRepository,
        super(const TickerInitial()) {
    
    // Register event handlers
    on<StartTicker>(_onStartTicker);
    on<TickerUpdated>(_onTickerUpdated);
    on<PauseTicker>(_onPauseTicker);
    on<ResumeTicker>(_onResumeTicker);
    on<SelectAsset>(_onSelectAsset);
    on<ToggleFavorite>(_onToggleFavorite);
    on<UpdateInterval>(_onUpdateInterval);
  }

  /// Initiates the subscription to the real-time repository stream.
  Future<void> _onStartTicker(StartTicker event, Emitter<TickerState> emit) async {
    emit(const TickerLoading());
    
    // Cancel any pre-existing subscription to avoid leak or duplicate streams
    await _tickerSubscription?.cancel();
    
    // Subscribe to the repository stream at the active interval
    _tickerSubscription = _tickerRepository
        .getTickerStream(_currentInterval)
        .listen(
          (assets) => add(TickerUpdated(assets)),
          onError: (error) {
            // In case of error, yield TickerFailure state
            // ignore: invalid_use_of_visible_for_testing_member
            emit(TickerFailure('Failed to receive ticker updates: $error'));
          },
        );
  }

  /// Responds to incoming updates from the asset stream, merging favorites metadata.
  void _onTickerUpdated(TickerUpdated event, Emitter<TickerState> emit) {
    // Merge favorites status into raw asset data
    final mergedAssets = event.assets.map((asset) {
      return asset.copyWith(isFavorite: _favorites.contains(asset.id));
    }).toList();

    String? selectedId;
    bool isPaused = false;
    Duration interval = _currentInterval;

    if (state is TickerSuccess) {
      final currentState = state as TickerSuccess;
      selectedId = currentState.selectedAssetId;
      isPaused = currentState.isPaused;
      interval = currentState.interval;
    }

    // Default selection to the first asset if none is selected
    if (selectedId == null && mergedAssets.isNotEmpty) {
      selectedId = mergedAssets.first.id;
    }

    emit(TickerSuccess(
      assets: mergedAssets,
      selectedAssetId: selectedId,
      isPaused: isPaused,
      interval: interval,
    ));
  }

  /// Pauses the stream subscription and updates UI state.
  void _onPauseTicker(PauseTicker event, Emitter<TickerState> emit) {
    if (state is TickerSuccess) {
      final currentState = state as TickerSuccess;
      if (!currentState.isPaused) {
        _tickerSubscription?.pause();
        emit(currentState.copyWith(isPaused: true));
      }
    }
  }

  /// Resumes the stream subscription and updates UI state.
  void _onResumeTicker(ResumeTicker event, Emitter<TickerState> emit) {
    if (state is TickerSuccess) {
      final currentState = state as TickerSuccess;
      if (currentState.isPaused) {
        _tickerSubscription?.resume();
        emit(currentState.copyWith(isPaused: false));
      }
    }
  }

  /// Updates the currently selected asset details focus.
  void _onSelectAsset(SelectAsset event, Emitter<TickerState> emit) {
    if (state is TickerSuccess) {
      final currentState = state as TickerSuccess;
      emit(currentState.copyWith(selectedAssetId: event.assetId));
    }
  }

  /// Toggles favorite status in BLoC memory and rebuilds the active asset list.
  void _onToggleFavorite(ToggleFavorite event, Emitter<TickerState> emit) {
    if (state is TickerSuccess) {
      final currentState = state as TickerSuccess;
      
      // Update our local favorites Set
      if (_favorites.contains(event.assetId)) {
        _favorites.remove(event.assetId);
      } else {
        _favorites.add(event.assetId);
      }

      // Re-map the current assets with updated favorite statuses
      final updatedAssets = currentState.assets.map((asset) {
        return asset.copyWith(isFavorite: _favorites.contains(asset.id));
      }).toList();

      emit(currentState.copyWith(assets: updatedAssets));
    }
  }

  /// Restarts the stream with a new update frequency.
  Future<void> _onUpdateInterval(UpdateInterval event, Emitter<TickerState> emit) async {
    if (state is TickerSuccess) {
      final currentState = state as TickerSuccess;
      if (currentState.interval != event.interval) {
        _currentInterval = event.interval;
        
        // Re-trigger StartTicker to cancel old subscription and create a new one with updated interval
        add(const StartTicker());
        
        // Temporarily emit new interval status (stream starting)
        emit(currentState.copyWith(
          interval: event.interval,
          isPaused: false,
        ));
      }
    }
  }

  /// IMPORTANT: Override close to clean up stream subscriptions when the BLoC is disposed.
  /// Failing to do this causes major memory leaks.
  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    return super.close();
  }
}
