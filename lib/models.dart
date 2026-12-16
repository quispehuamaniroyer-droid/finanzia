class Movement {
  final int? id;
  final String type; // 'ingreso' o 'gasto'
  final double amount;
  final String category;
  final String description;
  final DateTime date;

  Movement({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });

  bool get isExpense => type == 'gasto';

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'type': type,
        'amount': amount,
        'category': category,
        'description': description,
        'date': date.millisecondsSinceEpoch,
      };

  factory Movement.fromMap(Map<String, dynamic> m) => Movement(
        id: m['id'] as int?,
        type: m['type'] as String,
        amount: (m['amount'] as num).toDouble(),
        category: m['category'] as String,
        description: (m['description'] ?? '') as String,
        date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int),
      );
}

class Goal {
  final int? id;
  final String name;
  final double target;
  final double saved;

  Goal({this.id, required this.name, required this.target, this.saved = 0});

  double get progress => target <= 0 ? 0 : (saved / target).clamp(0.0, 1.0);

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'target': target,
        'saved': saved,
      };

  factory Goal.fromMap(Map<String, dynamic> m) => Goal(
        id: m['id'] as int?,
        name: m['name'] as String,
        target: (m['target'] as num).toDouble(),
        saved: (m['saved'] as num).toDouble(),
      );
}
