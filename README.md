# Calory

AI-powered diet tracker built with Flutter. Describe what you ate in plain English and get instant nutritional analysis — calories, protein, carbs, fat, fiber, and sugar — powered by any OpenAI-compatible LLM.

## Features

- **Natural language food logging** — Type what you ate (e.g. "2 scrambled eggs with toast and butter, a cup of coffee") and the AI estimates nutritional content
- **Daily totals** — Aggregated view of calories and macros for the current day
- **History browser** — Scroll through past days with per-day calorie summaries and full breakdowns
- **Nutrient progress bars** — Visual bars for protein, carbs, fat, fiber, and sugar
- **Expandable food cards** — Tap any entry to see full details, AI note, and delete option
- **Configurable API** — Works with OpenAI or any compatible endpoint (base URL, API key, model)
- **Local-first storage** — All data stays on-device via SharedPreferences
- **Dark theme UI** — Minimal dark interface with accent highlights

## Architecture

```
lib/
├── main.dart                  # App entry, theme, providers setup
├── models/
│   └── food_entry.dart        # FoodEntry model, NutrientTotals, serialization
├── providers/
│   ├── diet_provider.dart     # Diet state: entries, analysis, deletion
│   └── settings_provider.dart # API settings state
├── screens/
│   ├── home_screen.dart       # Main screen: today view, history view, input
│   └── settings_screen.dart   # API configuration screen
├── services/
│   ├── api_service.dart       # LLM API integration for food analysis
│   └── storage_service.dart   # SharedPreferences persistence
└── widgets/
    ├── food_card.dart         # Expandable food entry card
    ├── nutrient_bar.dart      # Animated nutrient progress bar
    └── toast_overlay.dart     # Toast notification overlay
```

## Getting Started

### Prerequisites

- Flutter SDK >= 3.9.2
- An OpenAI-compatible API key

### Installation

```bash
git clone <repo-url>
cd calory
flutter pub get
flutter run
```

### Configuration

1. Open the app and tap the **settings** icon (top-right)
2. Enter your API **Base URL** (default: `https://api.openai.com/v1`)
3. Enter your **API Key**
4. Choose a **Model** (default: `gpt-4o-mini`)
5. Tap **Save Settings**

Your API key is stored locally on your device only.

## Dependencies

| Package | Purpose |
|---|---|
| `provider` | State management |
| `shared_preferences` | Local data persistence |
| `http` | API requests |
| `google_fonts` | Typography (DM Sans, Syne, DM Mono) |
| `intl` | Date formatting |
