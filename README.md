# Real-Time BLoC Demo

A high-fidelity Flutter dashboard project demonstrating the fundamentals of the **BLoC (Business Logic Component)** state management pattern in a real-time streaming context. It serves as an interactive learning playground for Flutter developers.

---

## 🌟 Key Features

- **Real-Time Data Streams**: Connects to a mock stream repository simulating live price fluctuations for cryptocurrencies and stocks.
- **Dynamic Subscription Controls**: Play, pause, or adjust the live data update frequency (0.5s, 1.0s, 2.0s) directly from the UI, showcasing proper stream lifecycle management.
- **Premium Aesthetics**: Built with a modern dark slate UI, featuring:
  - Custom performance-optimized Sparkline Charts drawn using `CustomPainter`.
  - Micro-animations that flash the background (green for price gains, red for losses) on every update.
  - Interactive session statistics (High, Low, and Session Average) calculated on the fly.
- **Responsive Layout**: Adapts gracefully between desktop/web (side-by-side split layout) and mobile screen dimensions.
- **Self-Guided Exercises**: Includes a master learning resource to build custom features on top of the base code.

---

## 📂 Project Structure

```text
lib/
├── main.dart                 # App entry point & dependency configurations
├── models/
│   └── asset.dart            # Equatable data model representing stocks/cryptos
├── repositories/
│   └── ticker_repository.dart# Simulated real-time stream data generator
├── bloc/
│   ├── ticker_bloc.dart      # Business logic coordinator & subscription manager
│   ├── ticker_event.dart     # Action triggers dispatched by the UI
│   └── ticker_state.dart     # Output states consumed by the UI
├── pages/
│   └── dashboard_page.dart   # Main responsive view page with Bloc builders
└── widgets/
    ├── asset_card.dart       # Live-updating card with flash tick indicators
    ├── control_panel.dart    # Live streaming playback and frequency dials
    ├── detail_panel.dart     # Session metrics dashboard and large chart
    └── price_sparkline.dart  # CustomPainter sparkline visualizer
```

---

## ⚙️ Getting Started & Run Steps

Follow these steps to run, analyze, and test the project:

### 1. Prerequisites
Make sure you have [Flutter installed](https://docs.flutter.dev/get-started/install) on your machine. You can verify your setup by running:
```bash
flutter doctor
```

### 2. Fetch Dependencies
Navigate to the project root directory and download all the required packages (`flutter_bloc`, `equatable`, `google_fonts`):
```bash
flutter pub get
```

### 3. Run Static Code Analysis
Verify that the code is free of warnings, formatting errors, or deprecations:
```bash
flutter analyze
```

### 4. Run Unit Tests
Execute the unit test suite which tests the `TickerBloc` event-to-state transitions:
```bash
flutter test
```

### 5. Run the Application
Launch the app on your connected device, emulator, or browser:
```bash
flutter run
```

---

## 📘 Learning Resources

We have written a comprehensive, dedicated learning guide in the project root:
- Check out **[BLOC_GUIDE.md](file:///d:/Jenis/real_time_bloc_demo/BLOC_GUIDE.md)** to learn about:
  - BLoC vs Cubit differences.
  - Core widgets breakdown (`BlocBuilder`, `BlocListener`, `BlocProvider`).
  - Handling StreamSubscriptions safely to prevent memory leaks.
  - Guided step-by-step exercises to add search filters and reset buttons.
