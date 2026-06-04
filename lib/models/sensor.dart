class Sensor {
  final int? id;
  final String code;
  final String name;
  final String type;
  final String model;
  final String connectionType;
  final String? macAddress;
  final String? ipAddress;
  final double? latitude;
  final double? longitude;
  final String location;
  final bool isActive;
  final DateTime createdAt;

  Sensor({
    this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.model,
    this.connectionType = 'wifi',
    this.macAddress,
    this.ipAddress,
    this.latitude,
    this.longitude,
    this.location = '',
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'type': type,
      'model': model,
      'connectionType': connectionType,
      'macAddress': macAddress,
      'ipAddress': ipAddress,
      'latitude': latitude,
      'longitude': longitude,
      'location': location,
      'isActive': isActive ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Sensor.fromMap(Map<String, dynamic> map) {
    return Sensor(
      id: map['id'] as int?,
      code: map['code'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      model: map['model'] as String,
      connectionType: map['connectionType'] as String? ?? 'wifi',
      macAddress: map['macAddress'] as String?,
      ipAddress: map['ipAddress'] as String?,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      location: map['location'] as String? ?? '',
      isActive: (map['isActive'] as int? ?? 1) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Sensor copyWith({
    int? id,
    String? code,
    String? name,
    String? type,
    String? model,
    String? connectionType,
    String? macAddress,
    String? ipAddress,
    double? latitude,
    double? longitude,
    String? location,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Sensor(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      type: type ?? this.type,
      model: model ?? this.model,
      connectionType: connectionType ?? this.connectionType,
      macAddress: macAddress ?? this.macAddress,
      ipAddress: ipAddress ?? this.ipAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      location: location ?? this.location,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
