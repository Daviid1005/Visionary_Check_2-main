class BillScanAnalysis {
  final String billType; // 1_USD, 5_USD, 10_USD, etc.
  final String serialNumber;
  final bool serialNumberValid;
  final List<SecurityFeatureDetection> securityFeatures;
  final List<DetailAnalysis> detailedAnalysis;
  final double overallConfidence;
  final DateTime scannedAt;

  BillScanAnalysis({
    required this.billType,
    required this.serialNumber,
    required this.serialNumberValid,
    required this.securityFeatures,
    required this.detailedAnalysis,
    required this.overallConfidence,
    DateTime? scannedAt,
  }) : scannedAt = scannedAt ?? DateTime.now();

  bool get isAuthentic => overallConfidence > 0.75;

  String get riskLevel {
    if (overallConfidence > 0.85) return 'BAJO';
    if (overallConfidence > 0.65) return 'MEDIO';
    return 'ALTO';
  }
}

class SecurityFeatureDetection {
  final String featureName; // microprinting, watermark, security_thread, relief
  final bool detected;
  final double confidence; // 0.0 - 1.0
  final String location; // top, center, bottom, full
  final String description;
  final List<String> tips; // Consejos para verificar

  SecurityFeatureDetection({
    required this.featureName,
    required this.detected,
    required this.confidence,
    required this.location,
    required this.description,
    required this.tips,
  });

  String get status => detected ? '✓ Detectado' : '✗ No detectado';
}

class DetailAnalysis {
  final String aspect; // Color, Clarity, Pattern, Texture, etc.
  final String observation;
  final bool isGenuine;
  final double confidence;
  final String recommendation;

  DetailAnalysis({
    required this.aspect,
    required this.observation,
    required this.isGenuine,
    required this.confidence,
    required this.recommendation,
  });
}