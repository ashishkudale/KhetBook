import 'package:flutter/material.dart';

enum ExpenseCategory {
  landPreparation,
  ploughing,
  seeds,
  urea,
  dap,
  pesticide,
  labor,
  irrigation,
  machinery,
  transport,
}

extension ExpenseCategoryExt on ExpenseCategory {
  String get displayName {
    switch (this) {
      case ExpenseCategory.landPreparation:
        return 'Land Prep';
      case ExpenseCategory.ploughing:
        return 'Ploughing';
      case ExpenseCategory.seeds:
        return 'Seeds';
      case ExpenseCategory.urea:
        return 'Urea';
      case ExpenseCategory.dap:
        return 'DAP';
      case ExpenseCategory.pesticide:
        return 'Pesticide';
      case ExpenseCategory.labor:
        return 'Labor';
      case ExpenseCategory.irrigation:
        return 'Irrigation';
      case ExpenseCategory.machinery:
        return 'Machinery';
      case ExpenseCategory.transport:
        return 'Transport';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.landPreparation:
        return Icons.landscape;
      case ExpenseCategory.ploughing:
        return Icons.agriculture;
      case ExpenseCategory.seeds:
        return Icons.grass;
      case ExpenseCategory.urea:
        return Icons.science;
      case ExpenseCategory.dap:
        return Icons.biotech;
      case ExpenseCategory.pesticide:
        return Icons.bug_report;
      case ExpenseCategory.labor:
        return Icons.people;
      case ExpenseCategory.irrigation:
        return Icons.water_drop;
      case ExpenseCategory.machinery:
        return Icons.precision_manufacturing;
      case ExpenseCategory.transport:
        return Icons.local_shipping;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.landPreparation:
        return const Color(0xFF795548);
      case ExpenseCategory.ploughing:
        return const Color(0xFF8D6E63);
      case ExpenseCategory.seeds:
        return const Color(0xFF558B2F);
      case ExpenseCategory.urea:
        return const Color(0xFF1565C0);
      case ExpenseCategory.dap:
        return const Color(0xFF0288D1);
      case ExpenseCategory.pesticide:
        return const Color(0xFFC62828);
      case ExpenseCategory.labor:
        return const Color(0xFF6A1B9A);
      case ExpenseCategory.irrigation:
        return const Color(0xFF00838F);
      case ExpenseCategory.machinery:
        return const Color(0xFF37474F);
      case ExpenseCategory.transport:
        return const Color(0xFFE65100);
    }
  }
}

class Expense {
  final String id;
  final String cropId;
  final ExpenseCategory category;
  final double amount;
  final String? description;
  final DateTime date;

  const Expense({
    required this.id,
    required this.cropId,
    required this.category,
    required this.amount,
    this.description,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'cropId': cropId,
        'category': category.name,
        'amount': amount,
        'description': description,
        'date': date.toIso8601String(),
      };

  factory Expense.fromMap(Map map) => Expense(
        id: map['id'] as String,
        cropId: map['cropId'] as String,
        category: ExpenseCategory.values
            .firstWhere((e) => e.name == map['category']),
        amount: (map['amount'] as num).toDouble(),
        description: map['description'] as String?,
        date: DateTime.parse(map['date'] as String),
      );
}
