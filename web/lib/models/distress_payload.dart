/// Distress payload model for web
class DistressPayload {
  final String id;
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String deviceId;
  final VitalSigns vitals;
  final List<SupplyNeed> neededSupplies;
  final int hopCount;
  final double severityIndex;
  final int priorityLevel;

  DistressPayload({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.deviceId,
    required this.vitals,
    required this.neededSupplies,
    this.hopCount = 0,
    this.severityIndex = 0.0,
    this.priorityLevel = 4,
  });

  factory DistressPayload.fromJson(Map<String, dynamic> json) => DistressPayload(
        id: json['id'] as String? ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now(),
        deviceId: json['deviceId'] as String? ?? '',
        vitals: VitalSigns.fromJson(json['vitals'] as Map<String, dynamic>? ?? {}),
        neededSupplies: (json['neededSupplies'] as List?)
                ?.map((s) => SupplyNeed.fromJson(s as Map<String, dynamic>))
                .toList() ??
            [],
        hopCount: json['hopCount'] as int? ?? 0,
        severityIndex: (json['severityIndex'] as num?)?.toDouble() ?? 0.0,
        priorityLevel: json['priorityLevel'] as int? ?? 4,
      );
}

class VitalSigns {
  final bool isBleeding;
  final bool hasDifficultyBreathing;
  final bool isUnconscious;
  final bool hasBurns;
  final bool hasBrokenBones;

  VitalSigns({
    this.isBleeding = false,
    this.hasDifficultyBreathing = false,
    this.isUnconscious = false,
    this.hasBurns = false,
    this.hasBrokenBones = false,
  });

  factory VitalSigns.fromJson(Map<String, dynamic> json) => VitalSigns(
        isBleeding: json['isBleeding'] as bool? ?? false,
        hasDifficultyBreathing: json['hasDifficultyBreathing'] as bool? ?? false,
        isUnconscious: json['isUnconscious'] as bool? ?? false,
        hasBurns: json['hasBurns'] as bool? ?? false,
        hasBrokenBones: json['hasBrokenBones'] as bool? ?? false,
      );

  int get criticalityScore {
    int score = 0;
    if (isUnconscious) score += 4;
    if (hasDifficultyBreathing) score += 3;
    if (isBleeding) score += 2;
    if (hasBurns) score += 1;
    if (hasBrokenBones) score += 1;
    return score.clamp(0, 10);
  }
}

class SupplyNeed {
  final String type;
  final int quantityNeeded;
  final double hoursUntilDepletion;

  SupplyNeed({
    required this.type,
    this.quantityNeeded = 1,
    required this.hoursUntilDepletion,
  });

  factory SupplyNeed.fromJson(Map<String, dynamic> json) => SupplyNeed(
        type: json['type'] as String? ?? 'other',
        quantityNeeded: json['quantityNeeded'] as int? ?? 1,
        hoursUntilDepletion: (json['hoursUntilDepletion'] as num?)?.toDouble() ?? 24.0,
      );
}
