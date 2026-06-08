import 'package:flutter_test/flutter_test.dart';
import 'package:real_time_bloc_demo/bloc/ticker_bloc.dart';
import 'package:real_time_bloc_demo/bloc/ticker_event.dart';
import 'package:real_time_bloc_demo/bloc/ticker_state.dart';
import 'package:real_time_bloc_demo/repositories/ticker_repository.dart';

void main() {
  group('TickerBloc Unit Tests', () {
    late TickerRepository tickerRepository;
    late TickerBloc tickerBloc;

    setUp(() {
      tickerRepository = TickerRepository();
      tickerBloc = TickerBloc(tickerRepository: tickerRepository);
    });

    tearDown(() {
      tickerBloc.close();
    });

    test('initial state is TickerInitial', () {
      expect(tickerBloc.state, const TickerInitial());
    });

    test('emits TickerLoading and then TickerSuccess upon StartTicker event', () async {
      // Set up expectation for state changes
      final expected = [
        const TickerLoading(),
        isA<TickerSuccess>(),
      ];

      // Add the start event
      tickerBloc.add(const StartTicker());

      // Assert that BLoC emits the expected states in order
      await expectLater(
        tickerBloc.stream,
        emitsInOrder(expected),
      );
    });
  });
}
