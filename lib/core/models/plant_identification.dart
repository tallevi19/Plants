import 'dart:convert';

class PlantIdentification {
  final String id;
  final String name;
  final String scientificName;
  final String family;
  final String description;
  final double healthScore;
  final double confidence;
  final String imagePath;
  final DateTime identifiedAt;
  final List<String> careTips;
  final List<String> healthIssues;
  final List<String> recommendations;
  final String wateringFrequency;
  final String sunlight;
  final String humidity;
  final String temperature;
  final String soilType;
  final String origin;
  final String toxicity;
  final String growthRate;
  final String bloomSeason;
  final List<double> healthHistory;

  const PlantIdentification({
    required this.id,
    required this.name,
    required this.scientificName,
    this.family = '',
    required this.description,
    required this.healthScore,
    required this.confidence,
    required this.imagePath,
    required this.identifiedAt,
    this.careTips = const [],
    this.healthIssues = const [],
    this.recommendations = const [],
    this.wateringFrequency = '',
    this.sunlight = '',
    this.humidity = '',
    this.temperature = '',
    this.soilType = '',
    this.origin = '',
    this.toxicity = '',
    this.growthRate = '',
    this.bloomSeason = '',
    this.healthHistory = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'scientificName': scientificName,
        'family': family,
        'description': description,
        'healthScore': healthScore,
        'confidence': confidence,
        'imagePath': imagePath,
        'identifiedAt': identifiedAt.toIso8601String(),
        'careTips': careTips,
        'healthIssues': healthIssues,
        'recommendations': recommendations,
        'wateringFrequency': wateringFrequency,
        'sunlight': sunlight,
        'humidity': humidity,
        'temperature': temperature,
        'soilType': soilType,
        'origin': origin,
        'toxicity': toxicity,
        'growthRate': growthRate,
        'bloomSeason': bloomSeason,
        'healthHistory': healthHistory,
      };

  factory PlantIdentification.fromJson(Map<String, dynamic> json) {
    return PlantIdentification(
      id: json['id'] as String,
      name: json['name'] as String,
      scientificName: json['scientificName'] as String? ?? '',
      family: json['family'] as String? ?? '',
      description: json['description'] as String? ?? '',
      healthScore: (json['healthScore'] as num?)?.toDouble() ?? 0.0,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      imagePath: json['imagePath'] as String? ?? '',
      identifiedAt: DateTime.parse(json['identifiedAt'] as String),
      careTips: List<String>.from(json['careTips'] as List? ?? []),
      healthIssues: List<String>.from(json['healthIssues'] as List? ?? []),
      recommendations: List<String>.from(json['recommendations'] as List? ?? []),
      wateringFrequency: json['wateringFrequency'] as String? ?? '',
      sunlight: json['sunlight'] as String? ?? '',
      humidity: json['humidity'] as String? ?? '',
      temperature: json['temperature'] as String? ?? '',
      soilType: json['soilType'] as String? ?? '',
      origin: json['origin'] as String? ?? '',
      toxicity: json['toxicity'] as String? ?? '',
      growthRate: json['growthRate'] as String? ?? '',
      bloomSeason: json['bloomSeason'] as String? ?? '',
      healthHistory: List<double>.from(
        (json['healthHistory'] as List? ?? []).map((e) => (e as num).toDouble()),
      ),
    );
  }

  PlantIdentification copyWith({
    String? id,
    String? name,
    String? scientificName,
    String? family,
    String? description,
    double? healthScore,
    double? confidence,
    String? imagePath,
    DateTime? identifiedAt,
    List<String>? careTips,
    List<String>? healthIssues,
    List<String>? recommendations,
    String? wateringFrequency,
    String? sunlight,
    String? humidity,
    String? temperature,
    String? soilType,
    String? origin,
    String? toxicity,
    String? growthRate,
    String? bloomSeason,
    List<double>? healthHistory,
  }) {
    return PlantIdentification(
      id: id ?? this.id,
      name: name ?? this.name,
      scientificName: scientificName ?? this.scientificName,
      family: family ?? this.family,
      description: description ?? this.description,
      healthScore: healthScore ?? this.healthScore,
      confidence: confidence ?? this.confidence,
      imagePath: imagePath ?? this.imagePath,
      identifiedAt: identifiedAt ?? this.identifiedAt,
      careTips: careTips ?? this.careTips,
      healthIssues: healthIssues ?? this.healthIssues,
      recommendations: recommendations ?? this.recommendations,
      wateringFrequency: wateringFrequency ?? this.wateringFrequency,
      sunlight: sunlight ?? this.sunlight,
      humidity: humidity ?? this.humidity,
      temperature: temperature ?? this.temperature,
      soilType: soilType ?? this.soilType,
      origin: origin ?? this.origin,
      toxicity: toxicity ?? this.toxicity,
      growthRate: growthRate ?? this.growthRate,
      bloomSeason: bloomSeason ?? this.bloomSeason,
      healthHistory: healthHistory ?? this.healthHistory,
    );
  }

  String get healthLabel {
    if (healthScore >= 80) return 'מצוין';
    if (healthScore >= 60) return 'טוב';
    if (healthScore >= 40) return 'סביר';
    if (healthScore >= 20) return 'גרוע';
    return 'קריטי';
  }

  String get formattedDate {
    final d = identifiedAt;
    return '${d.day}/${d.month}/${d.year}';
  }

  static String encodeList(List<PlantIdentification> list) =>
      jsonEncode(list.map((p) => p.toJson()).toList());

  static List<PlantIdentification> decodeList(String encoded) {
    final decoded = jsonDecode(encoded) as List;
    return decoded.map((e) => PlantIdentification.fromJson(e as Map<String, dynamic>)).toList();
  }
}
