import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/transaction_model.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});
  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  String period = 'This month';
  bool loading = true;
  List<TransactionModel> transactions = [];
  final periods = const ['This week', 'This month', 'This year', 'All time'];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => loading = true);
    try {
      final rows = await DatabaseHelper.instance.getTransactions();
      if (!mounted) return;
      setState(() {
        transactions = rows.map(TransactionModel.fromMap).toList();
        loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  bool inPeriod(DateTime date) {
    final now = DateTime.now();
    if (period == 'This week') {
      final start = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
      return !date.isBefore(start) && date.isBefore(now.add(const Duration(days: 1)));
    }
    if (period == 'This month') return date.year == now.year && date.month == now.month;
    if (period == 'This year') return date.year == now.year;
    return true;
  }

  String money(double value) => NumberFormat.currency(
    locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0,
  ).format(value);

  @override
  Widget build(BuildContext context) {
    final data = transactions.where((t) => inPeriod(t.date)).toList();
    final income = data.where((t) => t.type == 'income').fold<double>(0, (s, t) => s + t.amount);
    final expense = data.where((t) => t.type == 'expense').fold<double>(0, (s, t) => s + t.amount);
    final groups = <String, double>{};
    for (final t in data.where((t) => t.type == 'expense')) {
      groups[t.category] = (groups[t.category] ?? 0) + t.amount;
    }
    final categories = groups.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = categories.fold<double>(0, (s, e) => s + e.value);
    const colors = [Color(0xFF16845B), Color(0xFF55B98A), Color(0xFFFFB74D), Color(0xFF5C8DCC), Color(0xFFB58AD9), Color(0xFFE47777)];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [IconButton(onPressed: loadData, icon: const Icon(Icons.refresh))],
      ),
      body: RefreshIndicator(
        onRefresh: loadData,
        child: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                DropdownButtonFormField<String>(
                  value: period,
                  decoration: const InputDecoration(labelText: 'Period', border: OutlineInputBorder()),
                  items: periods.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  onChanged: (v) { if (v != null) setState(() => period = v); },
                ),
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(child: _Summary(title: 'Income', value: money(income), icon: Icons.trending_up, color: Colors.green)),
                  const SizedBox(width: 12),
                  Expanded(child: _Summary(title: 'Expense', value: money(expense), icon: Icons.trending_down, color: Colors.redAccent)),
                ]),
                const SizedBox(height: 24),
                Text('Expense by category', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: categories.isEmpty
                    ? const SizedBox(height: 180, child: Center(child: Text('No expense data for this period yet.')))
                    : Column(children: [
                        SizedBox(height: 210, child: PieChart(PieChartData(
                          sectionsSpace: 3, centerSpaceRadius: 38,
                          sections: List.generate(categories.length, (i) {
                            final e = categories[i];
                            final percent = total == 0 ? 0 : e.value / total * 100;
                            return PieChartSectionData(
                              value: e.value, color: colors[i % colors.length], radius: 55,
                              title: percent.toStringAsFixed(0) + '%',
                              titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                            );
                          }),
                        ))),
                        const SizedBox(height: 12),
                        ...List.generate(categories.length, (i) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(children: [
                            Container(width: 10, height: 10, decoration: BoxDecoration(color: colors[i % colors.length], shape: BoxShape.circle)),
                            const SizedBox(width: 8),
                            Expanded(child: Text(categories[i].key)),
                            Text(money(categories[i].value), style: const TextStyle(fontWeight: FontWeight.w600)),
                          ]),
                        )),
                      ]),
                )),
                const SizedBox(height: 24),
                Text('Income vs expense', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(height: 190, child: BarChart(BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    gridData: const FlGridData(show: true, drawVerticalLine: false),
                    borderData: FlBorderData(show: false),
                    titlesData: const FlTitlesData(
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    barGroups: [
                      BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: income, color: Colors.green, width: 26)]),
                      BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: expense, color: Colors.redAccent, width: 26)]),
                    ],
                  ))),
                )),
                const SizedBox(height: 10),
                const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _Legend(color: Colors.green, label: 'Income'),
                  SizedBox(width: 22),
                  _Legend(color: Colors.redAccent, label: 'Expense'),
                ]),
                const SizedBox(height: 22),
                Text('Top expense category', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: categories.isEmpty
                    ? const Text('No category data yet.')
                    : Row(children: [
                        const Icon(Icons.emoji_events_outlined, color: Colors.orange),
                        const SizedBox(width: 10),
                        Expanded(child: Text(categories.first.key, style: const TextStyle(fontWeight: FontWeight.bold))),
                        Text(money(categories.first.value), style: const TextStyle(fontWeight: FontWeight.bold)),
                      ]),
                )),
              ],
            ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.title, required this.value, required this.icon, required this.color});
  final String title, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color),
      const SizedBox(height: 8),
      Text(title),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
    ]),
  ));
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 6), Text(label),
  ]);
}
