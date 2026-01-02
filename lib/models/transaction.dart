// ==========================================
// FILE: lib/models/transaction.dart
// ==========================================
class Transaction {
  final int? id;
  final String name;
  final String category;
  final double value;
  final String icon;
  final int color;
  final bool isPositive;
  final DateTime date;

  Transaction({
    this.id,
    required this.name,
    required this.category,
    required this.value,
    required this.icon,
    required this.color,
    this.isPositive = false,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'value': value,
      'icon': icon,
      'color': color,
      'isPositive': isPositive ? 1 : 0,
      'date': date.toIso8601String(),
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      value: map['value'],
      icon: map['icon'],
      color: map['color'],
      isPositive: map['isPositive'] == 1,
      date: DateTime.parse(map['date']),
    );
  }
}