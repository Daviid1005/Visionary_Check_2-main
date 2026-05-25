class AuthenticityResult {
  final bool isAuthentic;
  final double confidence; // 0.0 - 1.0
  final String denomination;
  final String message;
  final List<String> detectedFeatures;
  final List<String> suspiciousIndicators;
  final String? serialNumber;
  final bool? serialNumberValid;
  final DateTime timestamp;

  AuthenticityResult({
    required this.isAuthentic,
    required this.confidence,
    required this.denomination,
    required this.message,
    this.detectedFeatures = const [],
    this.suspiciousIndicators = const [],
    this.serialNumber,
    this.serialNumberValid,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Porcentaje de confianza formateado
  String get confidencePercentage =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  /// Estado legible
  String get status => isAuthentic ? 'AUTÉNTICO' : 'SOSPECHOSO';

  /// Convertir a Map para almacenar
  Map<String, dynamic> toMap() => {
    'isAuthentic': isAuthentic,
    'confidence': confidence,
    'denomination': denomination,
    'message': message,
    'detectedFeatures': detectedFeatures.join('|'),
    'suspiciousIndicators': suspiciousIndicators.join('|'),
    'serialNumber': serialNumber,
    'serialNumberValid': serialNumberValid,
    'timestamp': timestamp.toIso8601String(),
  };
}