// lib/services/bill_filter_service.dart
//
// Aplica diferentes filtros de imagen para detectar características
// de seguridad en billetes: número de serie, denominación, hologramas,
// marca de agua, patrones de impresión y detección de fotocopias.

import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;

// ══════════════════════════════════════════════════════════════════
//  TIPOS DE FILTRO DISPONIBLES
// ══════════════════════════════════════════════════════════════════

enum BillFilterType {
  original,        // Imagen original sin filtros
  grayscale,       // Escala de grises — resalta patrones de tinta
  edgeDetection,   // Detección de bordes (Sobel) — contornos y microtextura
  contrastBoost,   // Alto contraste — número de serie y denominación
  uvSimulation,    // Simulación UV — filamentos y marcas de seguridad
  channelRed,      // Canal rojo — tinta magnética y sellos
  channelGreen,    // Canal verde — fibras de seguridad
  channelBlue,     // Canal azul — hilo de seguridad
  invertedColors,  // Colores invertidos — watermark y fondos ocultos
  sharpen,         // Nitidez — microtexto e impresión fina
  threshold,       // Umbral binario — detección de fotocopias
}

// ══════════════════════════════════════════════════════════════════
//  RESULTADO DE FILTRO
// ══════════════════════════════════════════════════════════════════

class FilterResult {
  final BillFilterType type;
  final String filteredImagePath;
  final String label;
  final String description;
  final String detectionTarget; // Qué característica busca este filtro
  final double analysisScore;   // Score 0–1 de la característica detectada
  final String analysisDetail;  // Texto descriptivo del resultado
  final bool featureDetected;

  const FilterResult({
    required this.type,
    required this.filteredImagePath,
    required this.label,
    required this.description,
    required this.detectionTarget,
    required this.analysisScore,
    required this.analysisDetail,
    required this.featureDetected,
  });
}

// ══════════════════════════════════════════════════════════════════
//  RESULTADO GLOBAL DEL ESCANEO CON FILTROS
// ══════════════════════════════════════════════════════════════════

class FilterScanResult {
  final List<FilterResult> filters;
  final double overallScore;
  final bool isLikelyAuthentic;
  final String denomination;
  final String serialNumber;
  final List<String> detectedSecurityFeatures;
  final List<String> suspiciousFindings;

  const FilterScanResult({
    required this.filters,
    required this.overallScore,
    required this.isLikelyAuthentic,
    required this.denomination,
    required this.serialNumber,
    required this.detectedSecurityFeatures,
    required this.suspiciousFindings,
  });
}

// ══════════════════════════════════════════════════════════════════
//  SERVICIO PRINCIPAL
// ══════════════════════════════════════════════════════════════════

class BillFilterService {
  static final BillFilterService _instance = BillFilterService._internal();
  factory BillFilterService() => _instance;
  BillFilterService._internal();

  // Directorio temporal para imágenes filtradas
  static const String _tempPrefix = 'bill_filter_';

  // ── APLICAR TODOS LOS FILTROS ───────────────────────────────────
  Future<FilterScanResult> applyAllFilters(String imagePath) async {
    final bytes = await File(imagePath).readAsBytes();
    final original = img.decodeImage(bytes);
    if (original == null) {
      return _errorResult();
    }

    final dir = Directory(imagePath).parent.path;
    final results = <FilterResult>[];

    // Aplicar cada filtro en secuencia
    for (final type in BillFilterType.values) {
      try {
        final result = await _applyFilter(original, type, dir);
        results.add(result);
      } catch (e) {
        print('⚠️ Error aplicando filtro $type: $e');
      }
    }

    return _buildGlobalResult(results, original);
  }

  // ── APLICAR FILTRO INDIVIDUAL ───────────────────────────────────
  Future<FilterResult> applyFilter(String imagePath, BillFilterType type) async {
    final bytes = await File(imagePath).readAsBytes();
    final original = img.decodeImage(bytes);
    if (original == null) throw Exception('No se pudo decodificar la imagen');

    final dir = Directory(imagePath).parent.path;
    return _applyFilter(original, type, dir);
  }

  // ── DISPATCHER DE FILTROS ───────────────────────────────────────
  Future<FilterResult> _applyFilter(
      img.Image original,
      BillFilterType type,
      String dir,
      ) async {
    img.Image filtered;
    String label, description, target, detail;
    double score;
    bool detected;

    switch (type) {
    // ── Original ──────────────────────────────────────────────
      case BillFilterType.original:
        filtered = img.copyResize(original,
            width: original.width, height: original.height);
        label = 'Original';
        description = 'Imagen sin modificar';
        target = 'Vista general';
        score = 1.0;
        detected = true;
        detail = 'Imagen base del billete';
        break;

    // ── Escala de grises ──────────────────────────────────────
      case BillFilterType.grayscale:
        filtered = _applyGrayscale(original);
        final result = _analyzeGrayscalePatterns(filtered);
        label = 'Escala de grises';
        description = 'Resalta patrones de tinta y relieve';
        target = 'Patrones de tinta';
        score = result.score;
        detected = result.detected;
        detail = result.detail;
        break;

    // ── Detección de bordes (Sobel) ───────────────────────────
      case BillFilterType.edgeDetection:
        filtered = _applySobelEdgeDetection(original);
        final result = _analyzeEdgeDensity(filtered);
        label = 'Detección de bordes';
        description = 'Revela microtextura e impresión calcográfica';
        target = 'Microtextura y bordes';
        score = result.score;
        detected = result.detected;
        detail = result.detail;
        break;

    // ── Alto contraste ────────────────────────────────────────
      case BillFilterType.contrastBoost:
        filtered = _applyContrastBoost(original);
        final result = _analyzeTextRegions(filtered);
        label = 'Alto contraste';
        description = 'Resalta número de serie y denominación';
        target = 'Número de serie / Denominación';
        score = result.score;
        detected = result.detected;
        detail = result.detail;
        break;

    // ── Simulación UV ─────────────────────────────────────────
      case BillFilterType.uvSimulation:
        filtered = _applyUVSimulation(original);
        final result = _analyzeUVPatterns(filtered);
        label = 'Simulación UV';
        description = 'Detecta filamentos y marcas de seguridad fluorescentes';
        target = 'Filamentos UV / Hilo de seguridad';
        score = result.score;
        detected = result.detected;
        detail = result.detail;
        break;

    // ── Canal rojo ────────────────────────────────────────────
      case BillFilterType.channelRed:
        filtered = _extractChannel(original, 'R');
        final result = _analyzeRedChannel(filtered, original);
        label = 'Canal rojo';
        description = 'Tinta magnética y sellos de autenticidad';
        target = 'Tinta magnética';
        score = result.score;
        detected = result.detected;
        detail = result.detail;
        break;

    // ── Canal verde ───────────────────────────────────────────
      case BillFilterType.channelGreen:
        filtered = _extractChannel(original, 'G');
        final result = _analyzeGreenChannel(filtered, original);
        label = 'Canal verde';
        description = 'Fibras de seguridad y fondo del papel';
        target = 'Fibras de seguridad';
        score = result.score;
        detected = result.detected;
        detail = result.detail;
        break;

    // ── Canal azul ────────────────────────────────────────────
      case BillFilterType.channelBlue:
        filtered = _extractChannel(original, 'B');
        final result = _analyzeBlueChannel(filtered, original);
        label = 'Canal azul';
        description = 'Hilo de seguridad embebido';
        target = 'Hilo de seguridad';
        score = result.score;
        detected = result.detected;
        detail = result.detail;
        break;

    // ── Colores invertidos ────────────────────────────────────
      case BillFilterType.invertedColors:
        filtered = _applyInvert(original);
        final result = _analyzeWatermarkRegions(original);
        label = 'Colores invertidos';
        description = 'Revela marca de agua y fondos ocultos';
        target = 'Marca de agua';
        score = result.score;
        detected = result.detected;
        detail = result.detail;
        break;

    // ── Nitidez ───────────────────────────────────────────────
      case BillFilterType.sharpen:
        filtered = _applySharpen(original);
        final result = _analyzeMicrotext(filtered);
        label = 'Nitidez aumentada';
        description = 'Amplía microtexto e impresión fina';
        target = 'Microtexto';
        score = result.score;
        detected = result.detected;
        detail = result.detail;
        break;

    // ── Umbral binario ────────────────────────────────────────
      case BillFilterType.threshold:
        filtered = _applyThreshold(original);
        final result = _analyzePhotocopyPatterns(filtered, original);
        label = 'Umbral binario';
        description = 'Detecta patrones de fotocopia e impresora láser';
        target = 'Detección de fotocopia';
        score = result.score;
        detected = result.detected;
        detail = result.detail;
        break;
    }

    // Guardar imagen filtrada en disco
    final outputPath = '$dir/${_tempPrefix}${type.name}.jpg';
    final encoded = img.encodeJpg(filtered, quality: 88);
    await File(outputPath).writeAsBytes(encoded);

    return FilterResult(
      type: type,
      filteredImagePath: outputPath,
      label: label,
      description: description,
      detectionTarget: target,
      analysisScore: score,
      analysisDetail: detail,
      featureDetected: detected,
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  FILTROS — IMPLEMENTACIONES
  // ════════════════════════════════════════════════════════════════

  // ── Escala de grises ponderada (luminancia BT.601) ──────────────
  img.Image _applyGrayscale(img.Image src) {
    final out = img.Image(width: src.width, height: src.height);
    for (int y = 0; y < src.height; y++) {
      for (int x = 0; x < src.width; x++) {
        final px = src.getPixel(x, y);
        final lum = (px.r * 0.299 + px.g * 0.587 + px.b * 0.114).round();
        out.setPixelRgb(x, y, lum, lum, lum);
      }
    }
    return out;
  }

  // ── Detección de bordes Sobel ───────────────────────────────────
  img.Image _applySobelEdgeDetection(img.Image src) {
    final gray = _applyGrayscale(src);
    final out  = img.Image(width: src.width, height: src.height);
    // Rellenar con negro
    for (int y = 0; y < src.height; y++) {
      for (int x = 0; x < src.width; x++) {
        out.setPixelRgb(x, y, 0, 0, 0);
      }
    }

    for (int y = 1; y < src.height - 1; y++) {
      for (int x = 1; x < src.width - 1; x++) {
        // Kernel Sobel 3×3
        final tl = gray.getPixel(x-1, y-1).r.toDouble();
        final tc = gray.getPixel(x,   y-1).r.toDouble();
        final tr = gray.getPixel(x+1, y-1).r.toDouble();
        final ml = gray.getPixel(x-1, y  ).r.toDouble();
        final mr = gray.getPixel(x+1, y  ).r.toDouble();
        final bl = gray.getPixel(x-1, y+1).r.toDouble();
        final bc = gray.getPixel(x,   y+1).r.toDouble();
        final br = gray.getPixel(x+1, y+1).r.toDouble();

        final gx = -tl + tr - 2*ml + 2*mr - bl + br;
        final gy = -tl - 2*tc - tr + bl + 2*bc + br;
        final mag = math.sqrt(gx*gx + gy*gy).clamp(0, 255).round();

        // Colorear: bordes fuertes en amarillo, débiles en azul oscuro
        if (mag > 80) {
          out.setPixelRgb(x, y, 255, (mag * 0.9).round(), 0);
        } else if (mag > 30) {
          out.setPixelRgb(x, y, 0, mag * 2, 180);
        } else {
          out.setPixelRgb(x, y, 0, 0, mag ~/ 2);
        }
      }
    }
    return out;
  }

  // ── Alto contraste (S-curve + gamma) ───────────────────────────
  img.Image _applyContrastBoost(img.Image src) {
    final lut = List<int>.generate(256, (i) {
      // S-curve de contraste
      final normalized = i / 255.0;
      final boosted = (normalized - 0.5) * 2.5 + 0.5;
      return (boosted.clamp(0.0, 1.0) * 255).round();
    });

    final out = img.Image(width: src.width, height: src.height);
    for (int y = 0; y < src.height; y++) {
      for (int x = 0; x < src.width; x++) {
        final px = src.getPixel(x, y);
        out.setPixelRgb(
          x, y,
          lut[px.r.toInt().clamp(0, 255)],
          lut[px.g.toInt().clamp(0, 255)],
          lut[px.b.toInt().clamp(0, 255)],
        );
      }
    }
    return out;
  }

  // ── Simulación UV (boost azul/verde + suprimir rojo) ────────────
  img.Image _applyUVSimulation(img.Image src) {
    final out = img.Image(width: src.width, height: src.height);
    for (int y = 0; y < src.height; y++) {
      for (int x = 0; x < src.width; x++) {
        final px = src.getPixel(x, y);
        final r  = px.r.toInt();
        final g  = px.g.toInt();
        final b  = px.b.toInt();

        // Filamentos UV aparecen como manchas brillantes azul/verde
        // Suprimir el canal rojo (papel), amplificar azul y verde
        final newR = (r * 0.1).round().clamp(0, 255);
        final newG = (g * 1.4 + b * 0.3).round().clamp(0, 255);
        final newB = (b * 1.8 + g * 0.2).round().clamp(0, 255);

        out.setPixelRgb(x, y, newR, newG, newB);
      }
    }
    return out;
  }

  // ── Extracción de canal ─────────────────────────────────────────
  img.Image _extractChannel(img.Image src, String channel) {
    final out = img.Image(width: src.width, height: src.height);
    for (int y = 0; y < src.height; y++) {
      for (int x = 0; x < src.width; x++) {
        final px = src.getPixel(x, y);
        int v;
        switch (channel) {
          case 'R': v = px.r.toInt(); break;
          case 'G': v = px.g.toInt(); break;
          case 'B': v = px.b.toInt(); break;
          default:  v = px.r.toInt();
        }
        out.setPixelRgb(x, y, v, v, v);
      }
    }
    return out;
  }

  // ── Inversión de colores ────────────────────────────────────────
  img.Image _applyInvert(img.Image src) {
    final out = img.Image(width: src.width, height: src.height);
    for (int y = 0; y < src.height; y++) {
      for (int x = 0; x < src.width; x++) {
        final px = src.getPixel(x, y);
        out.setPixelRgb(
          x, y,
          255 - px.r.toInt(),
          255 - px.g.toInt(),
          255 - px.b.toInt(),
        );
      }
    }
    return out;
  }

  // ── Nitidez (unsharp mask 3×3) ──────────────────────────────────
  img.Image _applySharpen(img.Image src) {
    const kernel = [
      0, -1,  0,
      -1,  5, -1,
      0, -1,  0,
    ];
    final out = img.Image(width: src.width, height: src.height);

    for (int y = 1; y < src.height - 1; y++) {
      for (int x = 1; x < src.width - 1; x++) {
        int r = 0, g = 0, b = 0;
        int ki = 0;
        for (int ky = -1; ky <= 1; ky++) {
          for (int kx = -1; kx <= 1; kx++) {
            final px = src.getPixel(x + kx, y + ky);
            r += px.r.toInt() * kernel[ki];
            g += px.g.toInt() * kernel[ki];
            b += px.b.toInt() * kernel[ki];
            ki++;
          }
        }
        out.setPixelRgb(
          x, y,
          r.clamp(0, 255),
          g.clamp(0, 255),
          b.clamp(0, 255),
        );
      }
    }
    return out;
  }

  // ── Umbral binario adaptativo ────────────────────────────────────
  img.Image _applyThreshold(img.Image src) {
    final gray = _applyGrayscale(src);

    // Calcular umbral global (método Otsu simplificado)
    final hist = List<int>.filled(256, 0);
    for (int y = 0; y < gray.height; y++) {
      for (int x = 0; x < gray.width; x++) {
        hist[gray.getPixel(x, y).r.toInt()]++;
      }
    }
    final total = gray.width * gray.height;
    double sum = 0;
    for (int i = 0; i < 256; i++) sum += i * hist[i];

    double sumB = 0, wB = 0, max = 0;
    int threshold = 127;
    for (int t = 0; t < 256; t++) {
      wB += hist[t];
      if (wB == 0) continue;
      final wF = total - wB;
      if (wF == 0) break;
      sumB += t * hist[t];
      final mB = sumB / wB;
      final mF = (sum - sumB) / wF;
      final between = wB * wF * (mB - mF) * (mB - mF);
      if (between > max) {
        max = between;
        threshold = t;
      }
    }

    final out = img.Image(width: src.width, height: src.height);
    for (int y = 0; y < gray.height; y++) {
      for (int x = 0; x < gray.width; x++) {
        final v = gray.getPixel(x, y).r.toInt();
        final bin = v > threshold ? 255 : 0;
        out.setPixelRgb(x, y, bin, bin, bin);
      }
    }
    return out;
  }

  // ════════════════════════════════════════════════════════════════
  //  ANÁLISIS — por filtro
  // ════════════════════════════════════════════════════════════════

  _AnalysisResult _analyzeGrayscalePatterns(img.Image gray) {
    // Calcular varianza local como indicador de riqueza de patrones
    double variance = 0;
    int n = 0;
    double mean = 0;

    for (int y = 0; y < gray.height; y += 4) {
      for (int x = 0; x < gray.width; x += 4) {
        mean += gray.getPixel(x, y).r.toDouble();
        n++;
      }
    }
    mean /= n;

    for (int y = 0; y < gray.height; y += 4) {
      for (int x = 0; x < gray.width; x += 4) {
        final diff = gray.getPixel(x, y).r.toDouble() - mean;
        variance += diff * diff;
      }
    }
    variance /= n;

    final std = math.sqrt(variance);
    // Billetes auténticos tienen std entre 40-80 (riqueza de impresión)
    final score = (std / 80.0).clamp(0.0, 1.0);
    final detected = std > 35;

    return _AnalysisResult(
      score: score,
      detected: detected,
      detail: detected
          ? 'Patrones de tinta ricos (σ=${std.toStringAsFixed(1)})'
          : 'Patrones de tinta pobres — posible fotocopia (σ=${std.toStringAsFixed(1)})',
    );
  }

  _AnalysisResult _analyzeEdgeDensity(img.Image edges) {
    // Contar píxeles brillantes = bordes detectados
    int edgePixels = 0;
    final total = edges.width * edges.height;

    for (int y = 0; y < edges.height; y += 2) {
      for (int x = 0; x < edges.width; x += 2) {
        final px = edges.getPixel(x, y);
        final lum = (px.r * 0.299 + px.g * 0.587 + px.b * 0.114);
        if (lum > 60) edgePixels++;
      }
    }

    final density = edgePixels / (total / 4.0);
    // Densidad ideal para microtextura: 0.05–0.30
    final score = density > 0.05 && density < 0.35
        ? (density / 0.20).clamp(0.0, 1.0)
        : density < 0.05 ? density / 0.05 * 0.3 : 0.4;

    final detected = density > 0.05;
    return _AnalysisResult(
      score: score,
      detected: detected,
      detail: detected
          ? 'Microtextura presente (densidad=${(density*100).toStringAsFixed(1)}%)'
          : 'Microtextura ausente — imagen borrosa o falsa',
    );
  }

  _AnalysisResult _analyzeTextRegions(img.Image boosted) {
    // Detectar regiones con alto contraste local (zonas de texto)
    int highContrastRegions = 0;
    final step = 20;

    for (int y = step; y < boosted.height - step; y += step) {
      for (int x = step; x < boosted.width - step; x += step) {
        final c = boosted.getPixel(x, y).r.toInt();
        final neighbors = [
          boosted.getPixel(x-step, y).r.toInt(),
          boosted.getPixel(x+step, y).r.toInt(),
          boosted.getPixel(x, y-step).r.toInt(),
          boosted.getPixel(x, y+step).r.toInt(),
        ];
        final maxDiff = neighbors.map((n) => (c - n).abs()).reduce(math.max);
        if (maxDiff > 100) highContrastRegions++;
      }
    }

    final totalRegions = (boosted.width ~/ step) * (boosted.height ~/ step);
    final ratio = highContrastRegions / totalRegions;
    final score = (ratio * 3.0).clamp(0.0, 1.0);
    final detected = ratio > 0.15;

    return _AnalysisResult(
      score: score,
      detected: detected,
      detail: detected
          ? 'Texto y números detectados (${highContrastRegions} regiones)'
          : 'Escasa detección de texto — verificar posición del billete',
    );
  }

  _AnalysisResult _analyzeUVPatterns(img.Image uv) {
    // Buscar zonas brillantes (filamentos UV aparecen como puntos brillantes
    // en azul/verde sobre fondo oscuro)
    int brightSpots = 0;

    for (int y = 0; y < uv.height; y += 3) {
      for (int x = 0; x < uv.width; x += 3) {
        final px = uv.getPixel(x, y);
        final b = px.b.toInt();
        final g = px.g.toInt();
        // Spots brillantes azul/verde = posibles filamentos
        if (b > 180 && g > 120) brightSpots++;
      }
    }

    final area = (uv.width ~/ 3) * (uv.height ~/ 3);
    final spotRatio = brightSpots / area;
    // Entre 2% y 15% = patrón de filamentos normal
    final score = spotRatio > 0.02 && spotRatio < 0.15
        ? 0.8 + spotRatio * 2
        : (spotRatio * 5.0).clamp(0.0, 0.6);

    final detected = spotRatio > 0.02;
    return _AnalysisResult(
      score: score.clamp(0.0, 1.0),
      detected: detected,
      detail: detected
          ? 'Posibles filamentos UV detectados (${(spotRatio*100).toStringAsFixed(1)}% área)'
          : 'Sin señal UV notable — verificar con luz UV real',
    );
  }

  _AnalysisResult _analyzeRedChannel(img.Image redGray, img.Image original) {
    // El canal rojo resalta la tinta magnética en billetes USD
    // Buscar zonas donde el rojo domina sobre verde y azul
    int magneticZones = 0;
    int total = 0;

    for (int y = 0; y < original.height; y += 4) {
      for (int x = 0; x < original.width; x += 4) {
        final px = original.getPixel(x, y);
        final r = px.r.toInt();
        final g = px.g.toInt();
        final b = px.b.toInt();
        if (r > g + 30 && r > b + 30 && r > 80) magneticZones++;
        total++;
      }
    }

    final ratio = magneticZones / total;
    final score = (ratio * 5.0).clamp(0.0, 1.0);
    final detected = ratio > 0.05;

    return _AnalysisResult(
      score: score,
      detected: detected,
      detail: detected
          ? 'Zonas de tinta roja/magnética detectadas (${(ratio*100).toStringAsFixed(1)}%)'
          : 'Poca presencia de tinta roja/magnética',
    );
  }

  _AnalysisResult _analyzeGreenChannel(img.Image greenGray, img.Image original) {
    // Canal verde para fibras de seguridad
    double greenMean = 0;
    int n = 0;
    double variance = 0;

    for (int y = 0; y < original.height; y += 4) {
      for (int x = 0; x < original.width; x += 4) {
        final g = original.getPixel(x, y).g.toDouble();
        greenMean += g;
        n++;
      }
    }
    greenMean /= n;

    for (int y = 0; y < original.height; y += 4) {
      for (int x = 0; x < original.width; x += 4) {
        final diff = original.getPixel(x, y).g.toDouble() - greenMean;
        variance += diff * diff;
      }
    }
    variance /= n;

    // Fibras de seguridad crean varianza moderada en canal verde
    final std = math.sqrt(variance);
    final score = ((std - 20) / 60.0).clamp(0.0, 1.0);
    final detected = std > 25;

    return _AnalysisResult(
      score: score,
      detected: detected,
      detail: detected
          ? 'Variación de fibras detectada en canal verde (σ=${std.toStringAsFixed(1)})'
          : 'Canal verde uniforme — posible papel normal',
    );
  }

  _AnalysisResult _analyzeBlueChannel(img.Image blueGray, img.Image original) {
    // Hilo de seguridad aparece como una franja vertical con alto contenido azul
    final w = original.width;
    final h = original.height;
    double maxColBlue = 0;

    for (int x = w ~/ 5; x < w * 4 ~/ 5; x += 2) {
      double colBlue = 0;
      for (int y = 0; y < h; y += 4) {
        final px = original.getPixel(x, y);
        colBlue += px.b.toDouble() - px.r.toDouble();
      }
      colBlue /= (h / 4);
      if (colBlue > maxColBlue) maxColBlue = colBlue;
    }

    final score = (maxColBlue / 80.0).clamp(0.0, 1.0);
    final detected = maxColBlue > 20;

    return _AnalysisResult(
      score: score,
      detected: detected,
      detail: detected
          ? 'Posible hilo de seguridad azul detectado (Δ=${maxColBlue.toStringAsFixed(1)})'
          : 'Hilo de seguridad azul no identificado',
    );
  }

  _AnalysisResult _analyzeWatermarkRegions(img.Image original) {
    // La marca de agua es una zona de densidad media (~120-180)
    // con gradiente suave en todo el centro del billete
    int watermarkCandidates = 0;
    int checked = 0;

    final x0 = original.width  ~/ 4;
    final x1 = original.width  * 3 ~/ 4;
    final y0 = original.height ~/ 4;
    final y1 = original.height * 3 ~/ 4;

    for (int y = y0; y < y1; y += 6) {
      for (int x = x0; x < x1; x += 6) {
        final px = original.getPixel(x, y);
        final lum = (px.r * 0.299 + px.g * 0.587 + px.b * 0.114).round();
        // Zona de watermark: luminancia media, baja saturación
        final sat = ((px.r.toInt() - px.b.toInt()).abs() +
            (px.r.toInt() - px.g.toInt()).abs()) / 2;
        if (lum > 110 && lum < 200 && sat < 40) watermarkCandidates++;
        checked++;
      }
    }

    final ratio = watermarkCandidates / checked;
    final score = (ratio * 2.0).clamp(0.0, 1.0);
    final detected = ratio > 0.30;

    return _AnalysisResult(
      score: score,
      detected: detected,
      detail: detected
          ? 'Zona de marca de agua probable (${(ratio*100).toStringAsFixed(0)}% área central)'
          : 'Marca de agua no identificada claramente',
    );
  }

  _AnalysisResult _analyzeMicrotext(img.Image sharpened) {
    // Microtexto = alta frecuencia espacial localizada
    int finePatternsCount = 0;

    for (int y = 2; y < sharpened.height - 2; y += 3) {
      for (int x = 2; x < sharpened.width - 2; x += 3) {
        final c = sharpened.getPixel(x, y).r.toInt();
        int edgeCount = 0;
        for (int dy = -1; dy <= 1; dy++) {
          for (int dx = -1; dx <= 1; dx++) {
            if (dx == 0 && dy == 0) continue;
            final n = sharpened.getPixel(x+dx, y+dy).r.toInt();
            if ((c - n).abs() > 50) edgeCount++;
          }
        }
        if (edgeCount >= 4) finePatternsCount++;
      }
    }

    final totalSampled = (sharpened.width ~/ 3) * (sharpened.height ~/ 3);
    final ratio = finePatternsCount / totalSampled;
    final score = (ratio * 4.0).clamp(0.0, 1.0);
    final detected = ratio > 0.10;

    return _AnalysisResult(
      score: score,
      detected: detected,
      detail: detected
          ? 'Microtexto/impresión fina detectada (${finePatternsCount} zonas)'
          : 'Microtexto no detectado — posible baja resolución o falsificación',
    );
  }

  _AnalysisResult _analyzePhotocopyPatterns(img.Image binary, img.Image original) {
    // Fotocopias tienen: blobs grandes, bordes dentados, poca variación tonal
    // En imagen binaria: contar transiciones blanco↔negro
    int transitions = 0;

    for (int y = 0; y < binary.height; y += 2) {
      int prev = binary.getPixel(0, y).r.toInt();
      for (int x = 1; x < binary.width; x += 2) {
        final curr = binary.getPixel(x, y).r.toInt();
        if ((curr - prev).abs() > 100) transitions++;
        prev = curr;
      }
    }

    // Contar niveles tonales distintos en imagen original
    final Set<int> tones = {};
    for (int y = 0; y < original.height; y += 8) {
      for (int x = 0; x < original.width; x += 8) {
        final px = original.getPixel(x, y);
        final lum = (px.r * 0.299 + px.g * 0.587 + px.b * 0.114).round();
        tones.add(lum ~/ 8); // Agrupar en bins de 8
      }
    }

    final tonalRichness = tones.length / 32.0; // Normalizado sobre 32 bins
    final transitionDensity = transitions / (binary.width * binary.height / 4.0);

    // Fotocopia: pocas transiciones, pocos tonos
    final isPhotocopy = tonalRichness < 0.3 && transitionDensity < 0.05;
    final score = isPhotocopy
        ? 0.1
        : ((tonalRichness + transitionDensity * 5) / 2.0).clamp(0.0, 1.0);

    return _AnalysisResult(
      score: score,
      detected: !isPhotocopy, // "detected" = auténtico en este caso
      detail: isPhotocopy
          ? '⚠ Patrones de fotocopia detectados (tonos=${tones.length}, trans=${transitions})'
          : 'Sin patrones de fotocopia (tonos=${tones.length} bins, trans=${transitions})',
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  RESULTADO GLOBAL
  // ════════════════════════════════════════════════════════════════

  FilterScanResult _buildGlobalResult(
      List<FilterResult> filters, img.Image original) {
    if (filters.isEmpty) return _errorResult();

    // Pesos por importancia para autenticidad
    final weights = {
      BillFilterType.edgeDetection:  0.20,
      BillFilterType.threshold:      0.18,
      BillFilterType.sharpen:        0.15,
      BillFilterType.uvSimulation:   0.12,
      BillFilterType.grayscale:      0.10,
      BillFilterType.channelBlue:    0.08,
      BillFilterType.contrastBoost:  0.07,
      BillFilterType.channelRed:     0.05,
      BillFilterType.channelGreen:   0.05,
    };

    double weightedScore = 0.0;
    double totalWeight   = 0.0;
    final detected  = <String>[];
    final suspicious = <String>[];

    for (final f in filters) {
      final w = weights[f.type] ?? 0.0;
      weightedScore += f.analysisScore * w;
      totalWeight   += w;

      if (f.featureDetected) {
        detected.add('✓ ${f.label}: ${f.analysisDetail}');
      } else if (f.type != BillFilterType.original) {
        suspicious.add('⚠ ${f.label}: ${f.analysisDetail}');
      }
    }

    final overall = totalWeight > 0
        ? (weightedScore / totalWeight).clamp(0.0, 1.0)
        : 0.5;

    // Extraer denominación del análisis de contraste
    final denomFilter = filters.firstWhere(
          (f) => f.type == BillFilterType.contrastBoost,
      orElse: () => filters.first,
    );

    return FilterScanResult(
      filters: filters,
      overallScore: overall,
      isLikelyAuthentic: overall >= 0.50,
      denomination: 'Ver análisis IA',
      serialNumber: 'Usar OCR',
      detectedSecurityFeatures: detected,
      suspiciousFindings: suspicious,
    );
  }

  FilterScanResult _errorResult() => const FilterScanResult(
    filters: [],
    overallScore: 0.0,
    isLikelyAuthentic: false,
    denomination: 'Error',
    serialNumber: 'N/A',
    detectedSecurityFeatures: [],
    suspiciousFindings: ['Error procesando la imagen'],
  );

  // ── Limpiar archivos temporales ─────────────────────────────────
  Future<void> cleanTempFiles(String dir) async {
    try {
      final d = Directory(dir);
      await for (final f in d.list()) {
        if (f is File && f.path.contains(_tempPrefix)) {
          await f.delete();
        }
      }
    } catch (_) {}
  }
}

// ── Clase auxiliar interna ──────────────────────────────────────────
class _AnalysisResult {
  final double score;
  final bool   detected;
  final String detail;
  const _AnalysisResult({
    required this.score,
    required this.detected,
    required this.detail,
  });
}