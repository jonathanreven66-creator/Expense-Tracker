# Expense Tracker - Flutter

A personal finance tracking mobile app built with Flutter and Dart.

## Stack
- Flutter / Dart
- SQLite using sqflite
- fl_chart for statistics charts
- shared_preferences for local profile preferences
- intl for Indonesian Rupiah formatting

## Run the project
1. Install Flutter SDK and Android Studio.
2. Clone this repository.
3. Run `flutter create .` in the project root to generate the Android platform folder.
4. Run `flutter pub get`.
5. Run `flutter run`.

## Current files
- Statistics page (member working on page 3): income/expense summaries, category pie chart, period selector, top category, and comparison chart.
- Account page (member working on page 4): editable local name/email, currency preference, dark mode.
- Four-tab bottom navigation is set up.
- Home and History are placeholders for the teammate implementing pages 1 and 2.

## Shared transaction database contract
The Statistics page reads the SQLite table named `transactions`:
- `id`: INTEGER primary key
- `title`: TEXT
- `amount`: REAL (positive number)
- `type`: TEXT, exactly `income` or `expense`
- `category`: TEXT
- `date`: TEXT in ISO-8601 format
- `note`: optional TEXT

When adding transactions in Home/History, use `DatabaseHelper.instance.insertTransaction({...})` with those exact field names and values. Statistics reloads data on pull-to-refresh or using its refresh icon.

## Team split
- Member 1: Statistics (page 3) and Account (page 4).
- Member 2: Home (page 1) and History (page 2).
- Both: integration and testing.

## Notes
Change-password and logout are placeholders until authentication is implemented. This starter intentionally does not save plain-text passwords. The app's data is stored locally on the device.
