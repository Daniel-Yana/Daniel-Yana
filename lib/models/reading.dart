class Reading {
  final int? id;
  final int sensorId;
  final double temperature;
  final double ambientHumidity;
  final double soilHumidity;
  final double atmosphericPressure;
  final int riskLevel;
  final DateTime timestamp;

  Reading({
    this.id,
    required this.sensorId,
    required this.temperature,
    required this.ambientHumidity,
    required this.soilHumidity,
    required this.atmosphericPressure,
    required this.riskLevel,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sensorId': sensorId,
      'temperature': temperature,
      'ambientHumidity': ambientHumidity,
      'soilHumidity': soilHumidity,
      'atmosphericPressure': atmosphericPressure,
      'riskLevel': riskLevel,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Reading.fromMap(Map<String, dynamic> map) {
    return Reading(
      id: map['id'] as int?,
      sensorId: map['sensorId'] as int,
      temperature: (map['temperature'] as num).toDouble(),
      ambientHumidity: (map['ambientHumidity'] as num).toDouble(),
      soilHumidity: (map['soilHumidity'] as num).toDouble(),
      atmosphericPressure: (map['atmosphericPressure'] as num).toDouble(),
      riskLevel: map['riskLevel'] as int,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  factory Reading.fromJson(Map<String, dynamic> json) {
    return Reading(
      sensorId: json['sensorId'] as int? ?? 0,
      temperature: (json['temperature'] as num).toDouble(),
      ambientHumidity: (json['ambientHumidity'] as num).toDouble(),
      soilHumidity: (json['soilHumidity'] as num).toDouble(),
      atmosphericPressure: (json['atmosphericPressure'] as num).toDouble(),
      riskLevel: json['riskLevel'] as int? ?? 1,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }
}
