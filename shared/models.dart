/// Shared models for Aegis-Grid platform
/// These models are used across mobile, web, and backend services

/// Distress payload sent through mesh network
/// IMPORTANT: Contains NO demographic data to ensure unbiased triage
class DistressPayload {
  final String id;
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String deviceId;
  final VitalSigns vitals;
  final List<SupplyNeed> neededSupplies;
  final int hopCount;

  DistressPayload({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.deviceId,
    required this.vitals,
    required this.neededSupplies,
    this.hopCount = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': timestamp.toIso8601String(),
        'deviceId': deviceId,
        'vitals': vitals.toJson(),
        'neededSupplies': neededSupplies.map((s) => s.toJson()).toList(),
        'hopCount': hopCount,
      };

  factory DistressPayload.fromJson(Map<String, dynamic> json) => DistressPayload(
        id: json['id'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        timestamp: DateTime.parse(json['timestamp'] as String),
        deviceId: json['deviceId'] as String,
        vitals: VitalSigns.fromJson(json['vitals'] as Map<String, dynamic>),
        neededSupplies: (json['neededSupplies'] as List)
            .map((s) => SupplyNeed.fromJson(s as Map<String, dynamic>))
            .toList(),
        hopCount: json['hopCount'] as int? ?? 0,
      );

  DistressPayload copyWith({int? hopCount}) => DistressPayload(
        id: id,
        latitude: latitude,
        longitude: longitude,
        timestamp: timestamp,
        deviceId: deviceId,
        vitals: vitals,
        neededSupplies: neededSupplies,
        hopCount: hopCount ?? this.hopCount,
      );
}

/// Vital signs assessment - used for Severity Index calculation
class VitalSigns {
  final bool isBleeding;
  final bool hasDifficultyBreathing;
  final bool isUnconscious;
  final bool hasBurns;
  final bool hasBrokenBones;
  final String? additionalSymptoms;

  VitalSigns({
    this.isBleeding = false,
    this.hasDifficultyBreathing = false,
    this.isUnconscious = false,
    this.hasBurns = false,
    this.hasBrokenBones = false,
    this.additionalSymptoms,
  });

  /// Calculate criticality score (0-10)
  int get criticalityScore {
    int score = 0;
    if (isUnconscious) score += 4;
    if (hasDifficultyBreathing) score += 3;
    if (isBleeding) score += 2;
    if (hasBurns) score += 1;
    if (hasBrokenBones) score += 1;
    return score.clamp(0, 10);
  }

  Map<String, dynamic> toJson() => {
        'isBleeding': isBleeding,
        'hasDifficultyBreathing': hasDifficultyBreathing,
        'isUnconscious': isUnconscious,
        'hasBurns': hasBurns,
        'hasBrokenBones': hasBrokenBones,
        'additionalSymptoms': additionalSymptoms,
      };

  factory VitalSigns.fromJson(Map<String, dynamic> json) => VitalSigns(
        isBleeding: json['isBleeding'] as bool? ?? false,
        hasDifficultyBreathing: json['hasDifficultyBreathing'] as bool? ?? false,
        isUnconscious: json['isUnconscious'] as bool? ?? false,
        hasBurns: json['hasBurns'] as bool? ?? false,
        hasBrokenBones: json['hasBrokenBones'] as bool? ?? false,
        additionalSymptoms: json['additionalSymptoms'] as String?,
      );
}

/// Supply need with urgency based on resource depletion time
class SupplyNeed {
  final SupplyType type;
  final int quantityNeeded;
  final double hoursUntilDepletion;

  SupplyNeed({
    required this.type,
    this.quantityNeeded = 1,
    required this.hoursUntilDepletion,
  });

  /// Resource scarcity penalty (higher = more urgent)
  double get scarcityPenalty {
    if (hoursUntilDepletion <= 0) return 10.0;
    return 10.0 / hoursUntilDepletion;
  }

  Map<String, dynamic> toJson() => {
        'type': type.toString().split('.').last,
        'quantityNeeded': quantityNeeded,
        'hoursUntilDepletion': hoursUntilDepletion,
      };

  factory SupplyNeed.fromJson(Map<String, dynamic> json) => SupplyNeed(
        type: SupplyType.values.firstWhere(
          (e) => e.toString().split('.').last == json['type'],
          orElse: () => SupplyType.water,
        ),
        quantityNeeded: json['quantityNeeded'] as int? ?? 1,
        hoursUntilDepletion: (json['hoursUntilDepletion'] as num?)?.toDouble() ?? 24.0,
      );
}

enum SupplyType {
  water,
  food,
  insulin,
  blood,
  antibiotics,
  bandages,
  shelter,
  other,
}

/// Triage result from Vertex AI
class TriageResult {
  final String payloadId;
  final double severityIndex;
  final int priorityLevel;
  final List<String> recommendedActions;
  final DateTime calculatedAt;

  TriageResult({
    required this.payloadId,
    required this.severityIndex,
    required this.priorityLevel,
    required this.recommendedActions,
    required this.calculatedAt,
  });

  Map<String, dynamic> toJson() => {
        'payloadId': payloadId,
        'severityIndex': severityIndex,
        'priorityLevel': priorityLevel,
        'recommendedActions': recommendedActions,
        'calculatedAt': calculatedAt.toIso8601String(),
      };

  factory TriageResult.fromJson(Map<String, dynamic> json) => TriageResult(
        payloadId: json['payloadId'] as String,
        severityIndex: (json['severityIndex'] as num).toDouble(),
        priorityLevel: json['priorityLevel'] as int,
        recommendedActions: List<String>.from(json['recommendedActions'] ?? []),
        calculatedAt: DateTime.parse(json['calculatedAt'] as String),
      );
}

/// Optimized route for supply delivery
class SupplyRoute {
  final String routeId;
  final List<LatLng> waypoints;
  final double estimatedDurationMinutes;
  final double distanceKm;
  final List<String> deliveryPayloadIds;

  SupplyRoute({
    required this.routeId,
    required this.waypoints,
    required this.estimatedDurationMinutes,
    required this.distanceKm,
    required this.deliveryPayloadIds,
  });

  Map<String, dynamic> toJson() => {
        'routeId': routeId,
        'waypoints': waypoints.map((p) => p.toJson()).toList(),
        'estimatedDurationMinutes': estimatedDurationMinutes,
        'distanceKm': distanceKm,
        'deliveryPayloadIds': deliveryPayloadIds,
      };

  factory SupplyRoute.fromJson(Map<String, dynamic> json) => SupplyRoute(
        routeId: json['routeId'] as String,
        waypoints: (json['waypoints'] as List)
            .map((p) => LatLng.fromJson(p as Map<String, dynamic>))
            .toList(),
        estimatedDurationMinutes: (json['estimatedDurationMinutes'] as num).toDouble(),
        distanceKm: (json['distanceKm'] as num).toDouble(),
        deliveryPayloadIds: List<String>.from(json['deliveryPayloadIds'] ?? []),
      );
}

class LatLng {
  final double latitude;
  final double longitude;

  LatLng({required this.latitude, required this.longitude});

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
      };

  factory LatLng.fromJson(Map<String, dynamic> json) => LatLng(
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
      );
}
