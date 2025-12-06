class TelemetryReading {
  const TelemetryReading({
    required this.humidity,
    required this.temperature,
    required this.updatedAt,
  });

  final double humidity;
  final double temperature;
  final DateTime updatedAt;

  factory TelemetryReading.fromJson(Map<String, dynamic> json) {
    return TelemetryReading(
      humidity: (json['humidity'] as num).toDouble(),
      temperature: (json['temperature'] as num).toDouble(),
      updatedAt: DateTime.parse(
        json['updated_at'] as String? ??
            json['updatedAt'] as String? ??
            DateTime.now().toIso8601String(),
      ),
    );
  }

  TelemetryReading copyWith({
    double? humidity,
    double? temperature,
    DateTime? updatedAt,
  }) {
    return TelemetryReading(
      humidity: humidity ?? this.humidity,
      temperature: temperature ?? this.temperature,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static TelemetryReading fallback() => TelemetryReading(
    humidity: 68,
    temperature: 22.4,
    updatedAt: DateTime.now(),
  );
}
