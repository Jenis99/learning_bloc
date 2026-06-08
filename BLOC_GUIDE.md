# Flutter BLoC Basics: Educational Guide

Welcome to the **Real-Time Ticker Demo Project**! This project is custom-built to demonstrate the core fundamentals of Flutter's BLoC (Business Logic Component) pattern in a reactive, real-time environment.

This guide explains the fundamental building blocks of BLoC using the code implemented in this project as a reference.

---

## 1. What is BLoC?

**BLoC** stands for **B**usiness **L**ogic **C**omponent. It is a design pattern created by Google to separate the presentation layer (UI) from the business logic (data processing, network calls, state mutations).

```mermaid
graph LR
    UI[UI View] -- Dispatches Event --> Bloc[BLoC Layer]
    Bloc -- Emits State --> UI
    Repo[(Repository / API)] -- Streams Data --> Bloc
```

In BLoC, the UI is completely reactive:
1. The UI **dispatches Events** (e.g., "User clicked favorite button").
2. The BLoC **processes the events**, communicates with repositories, and **emits new States**.
3. The UI **rebuilds** itself based on the emitted state.

---

## 2. Streams: The Engine under the Hood

Dart `Stream`s represent a sequence of asynchronous data. Since BLoC is built entirely on Dart Streams, understanding them is vital:
- A **Stream** is like a pipe. You put data in at one end, and listeners receive it at the other.
- In [ticker_repository.dart](file:///d:/Jenis/real_time_bloc_demo/lib/repositories/ticker_repository.dart), `getTickerStream` is an `async*` function that periodically puts updated lists of assets into a stream using the `yield` keyword.

---

## 3. Core BLoC Widgets

### `BlocProvider`
Used to create and provide a BLoC instance to its children. It handles instantiating and disposing of the BLoC automatically.
*Look at [main.dart](file:///d:/Jenis/real_time_bloc_demo/lib/main.dart):*
```dart
BlocProvider<TickerBloc>(
  create: (context) => TickerBloc(tickerRepository: ...),
  child: const MyApp(),
)
```

### `BlocBuilder`
Rebuilds its widget tree in response to new states. It should be a pure function returning widgets.
*Look at [dashboard_page.dart](file:///d:/Jenis/real_time_bloc_demo/lib/pages/dashboard_page.dart):*
```dart
BlocBuilder<TickerBloc, TickerState>(
  builder: (context, state) {
    if (state is TickerSuccess) {
      return BuildSuccessUI(state);
    }
    // ...
  }
)
```

### `BlocListener`
Invokes a one-time callback when a state changes. Unlike `BlocBuilder`, it does **not** return a widget. It is used for side-effects like navigation, showing dialogs, or triggering SnackBars.
*Look at [dashboard_page.dart](file:///d:/Jenis/real_time_bloc_demo/lib/pages/dashboard_page.dart):*
```dart
BlocListener<TickerBloc, TickerState>(
  listener: (context, state) {
    if (state is TickerSuccess) {
      // Trigger a visual toast/SnackBar
    }
  },
  child: ...
)
```

---

## 4. Key Architectural Patterns in This Demo

### Managing Subscriptions & Memory Leaks
When listening to external streams (like WebSockets or timers) inside a BLoC, you must manage subscriptions carefully:
- In [ticker_bloc.dart](file:///d:/Jenis/real_time_bloc_demo/lib/bloc/ticker_bloc.dart), we store the `StreamSubscription<List<Asset>>? _tickerSubscription`.
- Every time we start a new ticker session or change the speed limit, we call `_tickerSubscription?.cancel()` before creating a new one.
- **Critical Step:** We override the `close()` method of the BLoC to cancel the subscription when the widget tree discards the provider. This prevents severe memory leaks.

```dart
@override
Future<void> close() {
  _tickerSubscription?.cancel();
  return super.close();
}
```

### State Immutability and `Equatable`
We use the `equatable` package in our states ([ticker_state.dart](file:///d:/Jenis/real_time_bloc_demo/lib/bloc/ticker_state.dart)) and models. 
By default, Dart checks equality by reference. If we emit a new state instance, Flutter will rebuild everything even if the contents didn't change. 
By overriding `props`, `Equatable` allows value-based comparison. BLoC uses this to check if a newly emitted state is identical to the current state. If they are equal, it avoids triggering redundant UI repaints.

---

## 5. BLoC vs Cubit: When to use what?

A **Cubit** is a simplified version of a BLoC that exposes direct functions (e.g. `increment()`) instead of receiving events.

| Feature | Cubit | BLoC |
| :--- | :--- | :--- |
| **Complexity** | Simple, less boilerplate | Slightly more complex, structured |
| **Trigger** | Direct function call | Event dispatching (`add(Event)`) |
| **Traceability** | Low (harder to track logs) | High (excellent event logs for debugging) |
| **Transformations**| Difficult | Easy (can debounce, buffer, throttle events) |

**Rule of Thumb:**
- Use **Cubit** for simple local state management (e.g., toggling a checkbox, changing themes, simple forms).
- Use **BLoC** for complex applications, state transitions that depend on external streams, and when you benefit from event history logs or need event transformers (like search auto-complete debouncing).

---

## 6. Self-Guided Exercises

To master BLoC basics, try making these modifications to this codebase:

### Exercise 1: Add a Search Filter
1. Add a `SearchAssets` event in `ticker_event.dart` carrying a `query` string.
2. In `ticker_state.dart`, add a `searchQuery` field to `TickerSuccess` (default to `""`).
3. Handle the event in `ticker_bloc.dart` by emitting the current success state with the updated `searchQuery`.
4. In `dashboard_page.dart`, add a `TextField` search bar above the asset cards. Call `context.read<TickerBloc>().add(SearchAssets(value))` inside `onChanged`.
5. Update `BlocBuilder` to filter the listed assets based on matching symbols or names!

### Exercise 2: Add a custom Reset Button
1. Define a `ResetTicker` event that restores all asset prices back to their starting seed values and clears all favorites.
2. Wire it up in the bloc and place a button in the UI control panel.
