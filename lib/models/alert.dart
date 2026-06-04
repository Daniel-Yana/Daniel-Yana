class FrostAlert {
  final int? id;
  final int sensorId;
  final String sensorName;
  final int riskLevel;
  final double temperature;
  final double humidity;
  final String message;
  final bool acknowledged;
  final DateTime createdAt;

  FrostAlert({
    this.id,
    required this.sensorId,
    required this.sensorName,
    required this.riskLevel,
    required this.temperature,
    required this.humidity,
    required this.message,
    this.acknowledged = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sensorId': sensorId,
      'sensorName': sensorName,
      'riskLevel': riskLevel,
      'temperature': temperature,
      'humidity': humidity,
      'message': message,
      'acknowledged': acknowledged ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FrostAlert.fromMap(Map<String, dynamic> map) {
    return FrostAlert(
      id: map['id'] as int?,
      sensorId: map['sensorId'] as int,
      sensorName: map['sensorName'] as String? ?? '',
      riskLevel: map['riskLevel'] as int,
      temperature: (map['temperature'] as num).toDouble(),
      humidity: (map['humidity'] as num).toDouble(),
      message: map['message'] as String,
      acknowledged: (map['acknowledged'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
