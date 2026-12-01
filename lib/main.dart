import 'package:flutter/material.dart';
import 'screens/account_page.dart';
import 'screens/statistics_page.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: AppTheme.mode,
    builder: (context, mode, _) => MaterialApp(
      title: 'Expense Tracker', debugShowCheckedModeBanner: false,
      theme: AppTheme.light, darkTheme: AppTheme.dark, themeMode: mode,
      home: const MainNavigation(),
    ),
  );
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selected = 0;
  late final pages = <Widget>[
    const _PlaceholderPage(title: 'Home', icon: Icons.home_outlined),
    const _PlaceholderPage(title: 'History', icon: Icons.history),
    const StatisticsPage(),
    const AccountPage(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: selected, children: pages),
    bottomNavigationBar: NavigationBar(
      selectedIndex: selected,
      onDestinationSelected: (i) => setState(() => selected = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.history), label: 'History'),
        NavigationDestination(icon: Icon(Icons.pie_chart_outline), label: 'Statistics'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'Account'),
      ],
    ),
  );
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title, required this.icon});
  final String title;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 54, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 12),
      Text(title + ' page will be implemented by the other team member.'),
    ])),
  );
}
