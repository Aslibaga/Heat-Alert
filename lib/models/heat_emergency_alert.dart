import '../services/heat_index_service.dart';

class HeatEmergencyAlert {
  const HeatEmergencyAlert({
    required this.id,
    required this.eventId,
    required this.category,
    required this.heatIndexC,
    required this.createdAt,
    required this.acknowledged,
    this.isTest = false,
  });

  final String id;
  final String eventId;
  final HeatIndexCategory category;
  final double heatIndexC;
  final DateTime createdAt;
  final bool acknowledged;
  final bool isTest;

  HeatEmergencyAlert copyWith({bool? acknowledged}) {
    return HeatEmergencyAlert(
      id: id,
      eventId: eventId,
      category: category,
      heatIndexC: heatIndexC,
      createdAt: createdAt,
      acknowledged: acknowledged ?? this.acknowledged,
      isTest: isTest,
    );
  }

  Map<String, Object> toJson() => {
    'id': id,
    'eventId': eventId,
    'category': category.name,
    'heatIndexC': heatIndexC,
    'createdAt': createdAt.toIso8601String(),
    'acknowledged': acknowledged,
  };

  factory HeatEmergencyAlert.fromJson(Map<String, dynamic> json) {
    return HeatEmergencyAlert(
      id: json['id'] as String,
      eventId: json['eventId'] as String,
      category: HeatIndexCategory.values.byName(json['category'] as String),
      heatIndexC: (json['heatIndexC'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      acknowledged: json['acknowledged'] as bool,
    );
  }
}
