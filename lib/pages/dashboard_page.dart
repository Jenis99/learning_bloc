import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/ticker_bloc.dart';
import '../bloc/ticker_event.dart';
import '../bloc/ticker_state.dart';
import '../widgets/asset_card.dart';
import '../widgets/control_panel.dart';
import '../widgets/detail_panel.dart';

/// The main dashboard page displaying real-time stream data.
/// Uses [BlocListener] to show user alerts and [BlocBuilder] to construct dynamic responsive UI.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    // Dispatch StartTicker event immediately on page load
    context.read<TickerBloc>().add(const StartTicker());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617), // slate-950 background
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A), // slate-900
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.bolt,
                color: Color(0xFF818CF8),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Real-Time Ticker',
                  style: TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Flutter BLoC Basics Learning Demo',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Clear visual branding
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF334155)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.school, size: 14, color: Color(0xFF94A3B8)),
                    SizedBox(width: 6),
                    Text(
                      'BLoC Demo',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
      // BlocListener handles side effects like displaying SnackBars on status changes
      body: BlocListener<TickerBloc, TickerState>(
        listenWhen: (previous, current) {
          // Trigger updates only when success configurations (paused status, interval) change
          if (previous is TickerSuccess && current is TickerSuccess) {
            final prev = previous;
            final curr = current;
            return prev.isPaused != curr.isPaused || prev.interval != curr.interval;
          }
          return false;
        },
        listener: (context, state) {
          if (state is TickerSuccess) {
            final message = state.isPaused
                ? 'Ticker updates paused.'
                : 'Ticker updates resumed. Update frequency: ${state.interval.inMilliseconds}ms';

            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: const Color(0xFF1E293B),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: BlocBuilder<TickerBloc, TickerState>(
            builder: (context, state) {
              if (state is TickerInitial || state is TickerLoading) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Color(0xFF6366F1)),
                      SizedBox(height: 16),
                      Text(
                        'Initializing real-time connection...',
                        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                      ),
                    ],
                  ),
                );
              }

              if (state is TickerFailure) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Color(0xFFEF4444)),
                      const SizedBox(height: 16),
                      Text(
                        state.errorMessage,
                        style: const TextStyle(color: Color(0xFFEF4444), fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context.read<TickerBloc>().add(const StartTicker()),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
                        child: const Text('Retry Connection'),
                      )
                    ],
                  ),
                );
              }

              if (state is TickerSuccess) {
                final successState = state;
                
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final isWideScreen = constraints.maxWidth > 850;
                    
                    final assetListWidget = ListView.builder(
                      itemCount: successState.assets.length,
                      padding: const EdgeInsets.only(top: 8),
                      itemBuilder: (context, index) {
                        final asset = successState.assets[index];
                        return AssetCard(
                          asset: asset,
                          isSelected: asset.id == successState.selectedAssetId,
                          onTap: () {
                            context.read<TickerBloc>().add(SelectAsset(asset.id));
                          },
                          onFavoriteTap: () {
                            context.read<TickerBloc>().add(ToggleFavorite(asset.id));
                          },
                        );
                      },
                    );

                    final detailPanelWidget = DetailPanel(
                      asset: successState.selectedAsset,
                      onFavoriteToggle: () {
                        if (successState.selectedAssetId != null) {
                          context.read<TickerBloc>().add(ToggleFavorite(successState.selectedAssetId!));
                        }
                      },
                    );

                    final controlPanelWidget = ControlPanel(
                      isPaused: successState.isPaused,
                      interval: successState.interval,
                      onPlayPauseToggle: () {
                        if (successState.isPaused) {
                          context.read<TickerBloc>().add(const ResumeTicker());
                        } else {
                          context.read<TickerBloc>().add(const PauseTicker());
                        }
                      },
                      onIntervalChanged: (newInterval) {
                        context.read<TickerBloc>().add(UpdateInterval(newInterval));
                      },
                    );

                    // Multi-layout responsiveness
                    if (isWideScreen) {
                      return Column(
                        children: [
                          controlPanelWidget,
                          const SizedBox(height: 16),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Left sidebar lists assets
                                Expanded(
                                  flex: 5,
                                  child: assetListWidget,
                                ),
                                const SizedBox(width: 16),
                                // Right detail graph panel
                                Expanded(
                                  flex: 7,
                                  child: detailPanelWidget,
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    } else {
                      // On mobile layouts we render a vertical scrollable design
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            controlPanelWidget,
                            const SizedBox(height: 16),
                            // Limit height of horizontal or vertical lists to fit layout
                            SizedBox(
                              height: 380,
                              child: assetListWidget,
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 400,
                              child: detailPanelWidget,
                            ),
                          ],
                        ),
                      );
                    }
                  },
                );
              }

              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }
}
