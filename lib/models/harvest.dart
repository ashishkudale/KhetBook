enum YieldUnit { quintal, kg, tonne, bags, crateBox }

extension YieldUnitExt on YieldUnit {
  String get displayName {
    switch (this) {
      case YieldUnit.quintal:
        return 'Quintal';
      case YieldUnit.kg:
        return 'Kg';
      case YieldUnit.tonne:
        return 'Tonne';
      case YieldUnit.bags:
        return 'Bags';
      case YieldUnit.crateBox:
        return 'Crate/Box';
    }
  }

  double get toKgFactor {
    switch (this) {
      case YieldUnit.quintal:
        return 100.0;
      case YieldUnit.kg:
        return 1.0;
      case YieldUnit.tonne:
        return 1000.0;
      case YieldUnit.bags:
        return 50.0;
      case YieldUnit.crateBox:
        return 25.0;
    }
  }
}

class Harvest {
  final String id;
  final String cropId;
  final double qty;
  final YieldUnit unit;
  final DateTime date;
  final String qualityGrade;

  const Harvest({
    required this.id,
    required this.cropId,
    required this.qty,
    required this.unit,
    required this.date,
    required this.qualityGrade,
  });

  double get qtyInKg => qty * unit.toKgFactor;

  Map<String, dynamic> toMap() => {
        'id': id,
        'cropId': cropId,
        'qty': qty,
        'unit': unit.name,
        'date': date.toIso8601String(),
        'qualityGrade': qualityGrade,
      };

  factory Harvest.fromMap(Map map) => Harvest(
        id: map['id'] as String,
        cropId: map['cropId'] as String,
        qty: (map['qty'] as num).toDouble(),
        unit: YieldUnit.values.firstWhere((u) => u.name == map['unit']),
        date: DateTime.parse(map['date'] as String),
        qualityGrade: map['qualityGrade'] as String,
      );
}

class Sale {
  final String id;
  final String cropId;
  final double qty;
  final YieldUnit unit;
  final double pricePerUnit;
  final DateTime date;
  final String? buyerName;
  final double? msp;

  const Sale({
    required this.id,
    required this.cropId,
    required this.qty,
    required this.unit,
    required this.pricePerUnit,
    required this.date,
    this.buyerName,
    this.msp,
  });

  double get totalRevenue => qty * pricePerUnit;
  double get qtyInKg => qty * unit.toKgFactor;

  Map<String, dynamic> toMap() => {
        'id': id,
        'cropId': cropId,
        'qty': qty,
        'unit': unit.name,
        'pricePerUnit': pricePerUnit,
        'date': date.toIso8601String(),
        'buyerName': buyerName,
        'msp': msp,
      };

  factory Sale.fromMap(Map map) => Sale(
        id: map['id'] as String,
        cropId: map['cropId'] as String,
        qty: (map['qty'] as num).toDouble(),
        unit: YieldUnit.values.firstWhere((u) => u.name == map['unit']),
        pricePerUnit: (map['pricePerUnit'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        buyerName: map['buyerName'] as String?,
        msp: map['msp'] != null ? (map['msp'] as num).toDouble() : null,
      );
}
