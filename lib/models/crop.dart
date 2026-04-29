class Crop {
  final String id;
  final String name;
  final String? marathiName;
  final String season;
  final double landArea;
  final DateTime sowingDate;
  final DateTime createdAt;

  const Crop({
    required this.id,
    required this.name,
    this.marathiName,
    required this.season,
    required this.landArea,
    required this.sowingDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'marathiName': marathiName,
        'season': season,
        'landArea': landArea,
        'sowingDate': sowingDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Crop.fromMap(Map map) => Crop(
        id: map['id'] as String,
        name: map['name'] as String,
        marathiName: map['marathiName'] as String?,
        season: map['season'] as String,
        landArea: (map['landArea'] as num).toDouble(),
        sowingDate: DateTime.parse(map['sowingDate'] as String),
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}
