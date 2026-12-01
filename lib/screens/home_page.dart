import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/transaction_model.dart';
import 'add_transaction_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<TransactionModel> _transactions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _money(double value) => NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rows = await DatabaseHelper.instance.getTransactions();
      if (!mounted) return;
      setState(() {
        _transactions = rows.map(TransactionModel.fromMap).toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _add() async {
    final saved = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const AddTransactionPage()));
    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final income = _transactions.where((t) => t.type == 'income').fold<double>(0, (s, t) => s + t.amount);
    final expense = _transactions.where((t) => t.type == 'expense').fold<double>(0, (s, t) => s + t.amount);
    final balance = income - expense;
    final recent = _transactions.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Expense Tracker', style: TextStyle(fontWeight: FontWeight.bold)),
          Text('Manage your money wisely', style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal)),
        ]),
        actions: [IconButton(onPressed: _load, tooltip: 'Refresh', icon: const Icon(Icons.refresh))],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Add transaction'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF16845B), Color(0xFF35A879)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Total balance', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Text(_money(balance), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 22),
                    Row(children: [
                      Expanded(child: _BalanceItem(label: 'Income', amount: _money(income), icon: Icons.south_west)),
                      Expanded(child: _BalanceItem(label: 'Expense', amount: _money(expense), icon: Icons.north_east)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 24),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Recent transactions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  TextButton(onPressed: () => Navigator.of(context).maybePop(), child: const Text('')),
                ]),
                if (recent.isEmpty)
                  Card(child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(children: [
                      Icon(Icons.receipt_long_outlined, size: 42, color: Theme.of(context).hintColor),
                      const SizedBox(height: 10),
                      const Text('No transactions yet'),
                      const SizedBox(height: 4),
                      const Text('Tap Add transaction to record your first activity.', textAlign: TextAlign.center),
                    ]),
                  ))
                else
                  Card(child: Column(children: [
                    for (var i = 0; i < recent.length; i++) ...[
                      _TransactionTile(transaction: recent[i], money: _money),
                      if (i != recent.length - 1) const Divider(height: 1, indent: 72),
                    ],
                  ])),
              ],
            ),
      ),
    );
  }
}

class _BalanceItem extends StatelessWidget {
  const _BalanceItem({required this.label, required this.amount, required this.icon});
  final String label, amount;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, color: Colors.white, size: 18),
    const SizedBox(width: 8),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      const SizedBox(height: 3),
      Text(amount, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
    ])),
  ]);
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction, required this.money});
  final TransactionModel transaction;
  final String Function(double) money;
  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: (isIncome ? Colors.green : Colors.redAccent).withValues(alpha: 0.12),
        child: Icon(isIncome ? Icons.south_west : Icons.north_east, color: isIncome ? Colors.green : Colors.redAccent),
      ),
      title: Text(transaction.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${transaction.category} • ${DateFormat('dd MMM yyyy', 'id_ID').format(transaction.date)}'),
      trailing: Text('${isIncome ? '+' : '-'}${money(transaction.amount)}', style: TextStyle(fontWeight: FontWeight.bold, color: isIncome ? Colors.green : Colors.redAccent)),
    );
  }
}
