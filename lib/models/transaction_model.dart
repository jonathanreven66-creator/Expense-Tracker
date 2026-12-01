class TransactionModel {
  const TransactionModel({
    this.id, required this.title, required this.amount, required this.type,
    required this.category, required this.date, this.note,
  });

  final int? id;
  final String title;
  final double amount;
  final String type; // income or expense
  final String category;
  final DateTime date;
  final String? note;

  Map<String, Object?> toMap() => {
    'id': id, 'title': title, 'amount': amount, 'type': type,
    'category': category, 'date': date.toIso8601String(), 'note': note,
  };

  factory TransactionModel.fromMap(Map<String, Object?> map) => TransactionModel(
    id: map['id'] as int?,
    title: map['title'] as String,
    amount: (map['amount'] as num).toDouble(),
    type: map['type'] as String,
    category: map['category'] as String,
    date: DateTime.parse(map['date'] as String),
    note: map['note'] as String?,
  );
}
