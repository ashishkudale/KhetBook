enum YieldUnit { quintal, kg, tonne, bags }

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
    }
  }
}

class HarvestSale {
  final String id;
  final String cropId;
  final double yieldQty;
  final YieldUnit yieldUnit;
  final DateTime harvestDate;
  final String qualityGrade;
  final double salePrice;
  final String? buyerName;
  final double? msp;

  const HarvestSale({
    required this.id,
    required this.cropId,
    required this.yieldQty,
    required this.yieldUnit,
    required this.harvestDate,
    required this.qualityGrade,
    required this.salePrice,
    this.buyerName,
    this.msp,
  });

  double get totalRevenue => yieldQty * salePrice;

  Map<String, dynamic> toMap() => {
        'id': id,
        'cropId': cropId,
        'yieldQty': yieldQty,
        'yieldUnit': yieldUnit.name,
        'harvestDate': harvestDate.toIso8601String(),
        'qualityGrade': qualityGrade,
        'salePrice': salePrice,
        'buyerName': buyerName,
        'msp': msp,
      };

  factory HarvestSale.fromMap(Map map) => HarvestSale(
        id: map['id'] as String,
        cropId: map['cropId'] as String,
        yieldQty: (map['yieldQty'] as num).toDouble(),
        yieldUnit:
            YieldUnit.values.firstWhere((u) => u.name == map['yieldUnit']),
        harvestDate: DateTime.parse(map['harvestDate'] as String),
        qualityGrade: map['qualityGrade'] as String,
        salePrice: (map['salePrice'] as num).toDouble(),
        buyerName: map['buyerName'] as String?,
        msp: map['msp'] != null ? (map['msp'] as num).toDouble() : null,
      );
}
