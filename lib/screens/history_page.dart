import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/transaction_model.dart';
import 'add_transaction_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<TransactionModel> _items = [];
  String _filter = 'All';
  String _search = '';
  DateTimeRange? _range;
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
        _items = rows.map(TransactionModel.fromMap).toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<TransactionModel> get _filtered => _items.where((t) {
    final typeMatches = _filter == 'All' || (_filter == 'Income' ? t.type == 'income' : t.type == 'expense');
    final query = _search.toLowerCase();
    final searchMatches = t.title.toLowerCase().contains(query) || t.category.toLowerCase().contains(query) || (t.note ?? '').toLowerCase().contains(query);
    final dateMatches = _range == null || (!t.date.isBefore(DateTime(_range!.start.year, _range!.start.month, _range!.start.day)) && !t.date.isAfter(DateTime(_range!.end.year, _range!.end.month, _range!.end.day, 23, 59, 59)));
    return typeMatches && searchMatches && dateMatches;
  }).toList();

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: _range ?? DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
    );
    if (selected != null) setState(() => _range = selected);
  }

  Future<void> _edit(TransactionModel item) async {
    final saved = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => AddTransactionPage(transaction: item)));
    if (saved == true) _load();
  }

  Future<void> _delete(TransactionModel item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: Text('Delete "${item.title}" from your history?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true && item.id != null) {
      await DatabaseHelper.instance.deleteTransaction(item.id!);
      _load();
    }
  }

  void _details(TransactionModel item) {
    final income = item.type == 'income';
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('${income ? '+' : '-'}${_money(item.amount)}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: income ? Colors.green : Colors.redAccent)),
          const Divider(height: 26),
          _DetailRow(label: 'Type', value: income ? 'Income' : 'Expense'),
          _DetailRow(label: 'Category', value: item.category),
          _DetailRow(label: 'Date', value: DateFormat('dd MMMM yyyy', 'id_ID').format(item.date)),
          _DetailRow(label: 'Note', value: item.note?.isNotEmpty == true ? item.note! : '-'),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () { Navigator.pop(context); _edit(item); }, icon: const Icon(Icons.edit_outlined), label: const Text('Edit'))),
            const SizedBox(width: 10),
            Expanded(child: FilledButton.tonalIcon(onPressed: () { Navigator.pop(context); _delete(item); }, icon: const Icon(Icons.delete_outline), label: const Text('Delete'))),
          ]),
        ]),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filtered;
    return Scaffold(
      appBar: AppBar(
        title: const Text('History', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: _pickRange, tooltip: 'Filter by date', icon: const Icon(Icons.calendar_month_outlined)),
          if (_range != null) IconButton(onPressed: () => setState(() => _range = null), tooltip: 'Clear date filter', icon: const Icon(Icons.filter_alt_off)),
          IconButton(onPressed: _load, tooltip: 'Refresh', icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search transactions...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            onChanged: (value) => setState(() => _search = value),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'All', label: Text('All')),
              ButtonSegment(value: 'Income', label: Text('Income')),
              ButtonSegment(value: 'Expense', label: Text('Expense')),
            ],
            selected: {_filter},
            onSelectionChanged: (value) => setState(() => _filter = value.first),
          ),
        ),
        if (_range != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Align(alignment: Alignment.centerLeft, child: Text(
              '${DateFormat('dd MMM yyyy').format(_range!.start)} – ${DateFormat('dd MMM yyyy').format(_range!.end)}',
              style: Theme.of(context).textTheme.bodySmall,
            )),
          ),
        const SizedBox(height: 8),
        Expanded(
          child: _loading
            ? const Center(child: CircularProgressIndicator())
            : visible.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.receipt_long_outlined, size: 48, color: Theme.of(context).hintColor),
                  const SizedBox(height: 10),
                  const Text('No transactions found'),
                  const SizedBox(height: 4),
                  const Text('Try changing your search or filters.'),
                ]))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                    itemCount: visible.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 2),
                    itemBuilder: (context, index) {
                      final item = visible[index];
                      final income = item.type == 'income';
                      return Card(child: ListTile(
                        onTap: () => _details(item),
                        leading: CircleAvatar(
                          backgroundColor: (income ? Colors.green : Colors.redAccent).withValues(alpha: 0.12),
                          child: Icon(income ? Icons.south_west : Icons.north_east, color: income ? Colors.green : Colors.redAccent),
                        ),
                        title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('${item.category} • ${DateFormat('dd MMM yyyy', 'id_ID').format(item.date)}'),
                        trailing: Text('${income ? '+' : '-'}${_money(item.amount)}', style: TextStyle(fontWeight: FontWeight.bold, color: income ? Colors.green : Colors.redAccent)),
                      ));
                    },
                  ),
                ),
        ),
      ]),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      SizedBox(width: 76, child: Text(label, style: TextStyle(color: Theme.of(context).hintColor))),
      Expanded(child: Text(value)),
    ]),
  );
}
