import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  String currency = 'IDR (Rupiah)';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    name.text = prefs.getString('profile_name') ?? 'User';
    email.text = prefs.getString('profile_email') ?? 'user@email.com';
    currency = prefs.getString('currency') ?? 'IDR (Rupiah)';
    AppTheme.mode.value = (prefs.getBool('dark_mode') ?? false) ? ThemeMode.dark : ThemeMode.light;
    if (mounted) setState(() => loading = false);
  }

  Future<void> saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', name.text.trim());
    await prefs.setString('profile_email', email.text.trim());
    if (!mounted) return;
    Navigator.pop(context);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved.')));
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    AppTheme.mode.value = value ? ThemeMode.dark : ThemeMode.light;
    setState(() {});
  }

  void editProfile() {
    showDialog(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Edit profile'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
        const SizedBox(height: 10),
        TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(onPressed: saveProfile, child: const Text('Save')),
      ],
    ));
  }

  Future<void> chooseCurrency() async {
    const options = ['IDR (Rupiah)', 'USD (US Dollar)', 'SGD (Singapore Dollar)'];
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: options.map((item) => ListTile(
          title: Text(item),
          trailing: item == currency ? const Icon(Icons.check, color: AppTheme.green) : null,
          onTap: () => Navigator.pop(context, item),
        )).toList(),
      )),
    );
    if (selected == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currency', selected);
    setState(() => currency = selected);
  }

  void passwordInfo() {
    showDialog(context: context, builder: (context) => AlertDialog(
      title: const Text('Change password'),
      content: const Text('This feature will be connected when the team adds an authentication system. This app does not store plain-text passwords.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final dark = AppTheme.mode.value == ThemeMode.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Account', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Card(child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            CircleAvatar(radius: 38, child: const Icon(Icons.person, size: 42)),
            const SizedBox(height: 12),
            Text(name.text, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(email.text, style: TextStyle(color: Theme.of(context).hintColor)),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: editProfile, icon: const Icon(Icons.edit_outlined), label: const Text('Edit profile')),
          ]),
        )),
        const SizedBox(height: 22),
        Text('Preferences', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(child: Column(children: [
          ListTile(
            leading: const Icon(Icons.currency_exchange), title: const Text('Currency'),
            subtitle: Text(currency), trailing: const Icon(Icons.chevron_right), onTap: chooseCurrency,
          ),
          const Divider(height: 1, indent: 56),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined), title: const Text('Dark mode'),
            value: dark, onChanged: setDarkMode,
          ),
        ])),
        const SizedBox(height: 22),
        Text('Security', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(child: ListTile(
          leading: const Icon(Icons.lock_outline), title: const Text('Change password'),
          trailing: const Icon(Icons.chevron_right), onTap: passwordInfo,
        )),
        const SizedBox(height: 22),
        Card(child: ListTile(
          leading: const Icon(Icons.logout, color: Colors.redAccent),
          title: const Text('Log out', style: TextStyle(color: Colors.redAccent)),
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Connect logout after authentication is implemented.')),
          ),
        )),
      ]),
    );
  }
}
