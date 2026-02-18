# KALI Mobile App (Flutter)

Based on Stitch Design System "Splash & Welcome".

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.2.0)
- Dart SDK

### Setup

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Generate Localization Files**
   This is critical for i18n (English/French).
   ```bash
   flutter gen-l10n
   ```
   *If you see errors about missing imports, try running this command.*

3. **Run the App**
   ```bash
   flutter run
   ```

## 🏗️ Project Structure

- **`lib/core/theme`**: Contains `KaliTheme` utilizing strict Stitch tokens (Orange #ff4400, Inter font, 12px Radius).
- **`lib/widgets`**: Reusable components (`KaliButton`, `KaliCard`, `KaliBottomNav`).
- **`lib/features`**: Feature-first architecture (`home`, `log`, `coach`, `profile`, `market_lens`, `fridge_scan`).
- **`lib/l10n`**: ARB files for translations.

## 📱 Features Implemented

- **Unified Navigation**: ShellRoute-based bottom nav.
- **Dark Mode**: Defaulted to Stitch Dark aesthetic.
- **Market Lens**: Mocked flow for visual recognition.
- **Fridge Scan**: Mocked flow for inventory.
- **Weekly Banking**: Visual implementation of calorie banking.
- **Localization**: Full EN/FR support switchable in Profile.

## 🎨 Design Tokens

- **Primary**: `#ff4400`
- **Font**: `Inter`
- **Radius**: `12.0` (Stitch `ROUND_TWELVE`)
