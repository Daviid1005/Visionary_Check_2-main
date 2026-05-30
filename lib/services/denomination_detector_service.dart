import 'package:image/image.dart' as img;
import 'dart:io';
import 'tflite_model_service.dart';
import 'image_enhancer_service.dart';

class DenominationDetectorService {
  static final DenominationDetectorService _instance =
  DenominationDetectorService._internal();

  factory DenominationDetectorService() => _instance;
  DenominationDetectorService._internal();

  final TFLiteModelService _tfliteService = TFLiteModelService();
  final ImageEnhancerService _enhancer = ImageEnhancerService();

  /// Detectar denominación del billete USD
  Future<Map<String, dynamic>> detectDenomination(File imageFile) async {
    try {
      // 0. Mejorar/recortar la imagen (auto-crop, perspective, denoise, brightness/contrast)
      String pathForAnalysis = imageFile.path;
      try {
        final enhancementResult = await _enhancer.enhance(imageFile.path);
        if (enhancementResult.success) {
          pathForAnalysis = enhancementResult.enhancedPath;
        }
      } catch (e) {
        print('Error cropping in Simple Scan: $e');
      }

      final imageBytes = await File(pathForAnalysis).readAsBytes();
      var image = img.decodeImage(imageBytes);

      if (image == null) {
        return {
          'denomination': 'UNKNOWN',
          'value': 0.0,
          'confidence': 0.0,
          'message': 'No se pudo procesar la imagen',
        };
      }
      image = img.bakeOrientation(image);

      // Correr inferencia TFLite
      String finalDenomination = 'UNKNOWN';
      double value = 0.0;
      double confidence = 0.5;
      String methodUsed = 'Ninguno (Fallo)';

      try {
        final tfliteResult = await _tfliteService.classifyImage(pathForAnalysis);
        if (tfliteResult != null) {
          finalDenomination = '\$${tfliteResult.label}';
          value = double.tryParse(tfliteResult.label) ?? 0.0;
          confidence = tfliteResult.confidence;
          methodUsed = 'TFLite Model';
        }
      } catch (e) {
        print('Error en TFLite Simple Scan: $e');
      }

      // Fallback por color si TFLite no dio resultado
      if (finalDenomination == 'UNKNOWN') {
        // Analizar colores dominantes
        final dominantColors = _extractDominantColors(image);

        // Detectar denominación por color
        final (colorDenom, colorValue) = _detectByColor(dominantColors);
        finalDenomination = colorDenom;
        value = colorValue;
        methodUsed = 'Color Fallback (Heurística)';

        // Calcular confianza
        confidence = 0.5;
        if (dominantColors.isNotEmpty) confidence += 0.2;
      }

      // Analizar otras características de soporte
      final hasSecurityFeatures = _hasSecurityFeatures(image);
      final printQuality = _analyzePrintQuality(image);

      if (hasSecurityFeatures) confidence += 0.10;
      if (printQuality > 0.7) confidence += 0.10;

      print('🔍 [DETECTOR] Método usado: $methodUsed | Resultado: $finalDenomination | Confianza: ${(confidence * 100).toStringAsFixed(1)}%');

      return {
        'denomination': finalDenomination,
        'value': value,
        'confidence': confidence.clamp(0.0, 1.0),
        'message': _getMessage(finalDenomination, value, confidence),
        'currency': 'USD',
        'authentic': confidence > 0.60,
      };
    } catch (e) {
      print('Error detectando denominación: $e');
      return {
        'denomination': 'ERROR',
        'value': 0.0,
        'confidence': 0.0,
        'message': 'Error: $e',
      };
    }
  }

  /// Extraer colores dominantes
  List<Map<String, dynamic>> _extractDominantColors(img.Image image) {
    final colorMap = <String, int>{};

    for (int y = 0; y < image.height; y += 10) {
      for (int x = 0; x < image.width; x += 10) {
        try {
          final pixel = image.getPixelSafe(x, y);
          final r = pixel.r.toInt();
          final g = pixel.g.toInt();
          final b = pixel.b.toInt();

          final colorName = _getColorName(r, g, b);
          colorMap[colorName] = (colorMap[colorName] ?? 0) + 1;
        } catch (e) {
          continue;
        }
      }
    }

    final sorted = colorMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted
        .take(3)
        .map((e) => {
      'name': e.key,
      'count': e.value,
    })
        .toList();
  }

  /// Detectar denominación por color
  (String, double) _detectByColor(
      List<Map<String, dynamic>> dominantColors) {
    if (dominantColors.isEmpty) {
      return ('UNKNOWN', 0.0);
    }

    final mainColor = dominantColors.first['name'] as String;

    // USD COLOR MAPPING
    if (mainColor.contains('Verde')) {
      return ('\$1', 1.0); // Verde típico de \$1
    } else if (mainColor.contains('Marrón')) {
      return ('\$5', 5.0); // Marrón para \$5
    } else if (mainColor.contains('Azul')) {
      return ('\$10', 10.0); // Azul para \$10
    } else if (mainColor.contains('Naranja')) {
      return ('\$20', 20.0); // Naranja para \$20
    } else if (mainColor.contains('Púrpura')) {
      return ('\$50', 50.0); // Púrpura para \$50
    } else if (mainColor.contains('Verde-Azul')) {
      return ('\$100', 100.0); // Verde-azul para \$100
    }

    return ('UNKNOWN', 0.0);
  }

  /// Verificar características de seguridad
  bool _hasSecurityFeatures(img.Image image) {
    int securityIndicators = 0;

    // Detectar variaciones que indiquen seguridad
    for (int y = 0; y < image.height - 1; y += 50) {
      for (int x = 0; x < image.width - 1; x += 50) {
        try {
          final pixel1 = image.getPixelSafe(x, y);
          final pixel2 = image.getPixelSafe(x + 1, y);

          final diff = ((pixel1.r.toInt() - pixel2.r.toInt()).abs() +
              (pixel1.g.toInt() - pixel2.g.toInt()).abs() +
              (pixel1.b.toInt() - pixel2.b.toInt()).abs()) /
              3;

          if (diff > 20) {
            securityIndicators++;
          }
        } catch (e) {
          continue;
        }
      }
    }

    return securityIndicators > 10;
  }

  /// Analizar calidad de impresión
  double _analyzePrintQuality(img.Image image) {
    int sharpPixels = 0;
    int totalPixels = 0;

    for (int y = 1; y < image.height - 1; y += 20) {
      for (int x = 1; x < image.width - 1; x += 20) {
        try {
          final center = image.getPixelSafe(x, y);
          final right = image.getPixelSafe(x + 1, y);

          final diff = ((center.r.toInt() - right.r.toInt()).abs() +
              (center.g.toInt() - right.g.toInt()).abs() +
              (center.b.toInt() - right.b.toInt()).abs()) /
              3;

          if (diff > 15) {
            sharpPixels++;
          }
          totalPixels++;
        } catch (e) {
          continue;
        }
      }
    }

    return totalPixels > 0
        ? (sharpPixels / totalPixels).clamp(0.0, 1.0)
        : 0.0;
  }

  /// Obtener nombre del color
  String _getColorName(int r, int g, int b) {
    // Normalizar
    if (r > 200 && g > 200 && b > 200) return 'Blanco';
    if (r < 50 && g < 50 && b < 50) return 'Negro';

    // Detectar colores dominantes
    if (g > r && g > b) {
      if (g > 150) return 'Verde-Claro';
      return 'Verde';
    }
    if (r > g && r > b) {
      if (r > 180 && g > 100) return 'Naranja';
      if (g < 50) return 'Rojo';
      return 'Marrón';
    }
    if (b > r && b > g) {
      if (b > 150 && r > 100) return 'Púrpura';
      if (g > 100) return 'Verde-Azul';
      return 'Azul';
    }

    return 'Otro';
  }

  /// Generar mensaje
  String _getMessage(String denomination, double value, double confidence) {
    final tflite = TFLiteModelService();
    final debugInfo = tflite.isLoaded 
        ? (tflite.classificationError.isNotEmpty ? ' [TFLite ERR: ${tflite.classificationError}]' : ' [TFLite: OK]') 
        : ' [TFLite ERR: ${tflite.initializationError}]';

    if (denomination == 'UNKNOWN') {
      return 'No se pudo detectar la denominación.$debugInfo';
    }

    final percentaje = (confidence * 100).toStringAsFixed(0);

    if (confidence > 0.75) {
      return 'Billete $denomination USD detectado. Confianza: $percentaje% $debugInfo';
    } else if (confidence > 0.6) {
      return 'Posible billete $denomination USD. Confianza: $percentaje% (verifica manualmente) $debugInfo';
    } else {
      return 'Denominación poco clara. Confianza: $percentaje% $debugInfo';
    }
  }
}