# Expense Tracker - Flutter

A personal finance tracking mobile application built with Flutter and Dart.

## Tech stack
- Flutter / Dart
- SQLite via sqflite
- fl_chart for Statistics charts
- shared_preferences for local profile preferences
- intl for Indonesian Rupiah formatting

## Run locally
1. Install Flutter SDK and Android Studio.
2. Clone this repository.
3. Run `flutter create .` in the repository root to generate the Android platform folder.
4. Run `flutter pub get`.
5. Run `flutter run`.

## Pages implemented
1. **Home**: balance summary, income and expense totals, recent transactions, add transaction.
2. **History**: all/income/expense filters, search, date-range filter, transaction details, edit and delete.
3. **Statistics**: period filter, income/expense totals, expense category pie chart, income-vs-expense chart, top expense category.
4. **Account**: editable local profile name/email, currency preference, dark mode. Password and logout await authentication integration.

## Shared transaction database contract
The app uses the SQLite table `transactions`:
- `id`: INTEGER primary key
- `title`: TEXT
- `amount`: REAL (positive number)
- `type`: TEXT, exactly `income` or `expense`
- `category`: TEXT
- `date`: TEXT in ISO-8601 format
- `note`: optional TEXT

Use `DatabaseHelper.instance.insertTransaction({...})` with these exact field names and values when adding transactions. Home, History, and Statistics share this database.

## Team split
- Member 1: Statistics (page 3) and Account (page 4).
- Member 2: Home (page 1) and History (page 2).
- Both: integration, testing, and final polish.

## Notes
The app stores transaction data locally on the device. Change-password and logout are placeholders until a real authentication flow is implemented. The starter does not store plain-text passwords.
