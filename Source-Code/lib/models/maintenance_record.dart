class MaintenanceRecord {
  final String id;
  String vehicleId;
  String guideId;
  String title;
  DateTime completedDate;
  String notes;
  double? userCost; // user-entered only
  double? shopQuote; // user-entered only

  MaintenanceRecord({
    required this.id,
    required this.vehicleId,
    required this.guideId,
    required this.title,
    required this.completedDate,
    required this.notes,
    this.userCost,
    this.shopQuote,
  });

  double? get estimatedSavings {
    if (userCost == null || shopQuote == null) return null;
    final diff = shopQuote! - userCost!;
    return diff >= 0 ? diff : 0;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'guideId': guideId,
        'title': title,
        'completedDate': completedDate.toIso8601String(),
        'notes': notes,
        'userCost': userCost,
        'shopQuote': shopQuote,
      };

  factory MaintenanceRecord.fromJson(Map<String, dynamic> json) =>
      MaintenanceRecord(
        id: json['id'] as String,
        vehicleId: json['vehicleId'] as String? ?? '',
        guideId: json['guideId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        completedDate: DateTime.tryParse(json['completedDate'] as String? ?? '') ??
            DateTime.now(),
        notes: json['notes'] as String? ?? '',
        userCost: (json['userCost'] as num?)?.toDouble(),
        shopQuote: (json['shopQuote'] as num?)?.toDouble(),
      );
}
