import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteClassificationResult {
  final String label;
  final double confidence;

  TFLiteClassificationResult({required this.label, required this.confidence});
}

class TFLiteModelService {
  static final TFLiteModelService _instance = TFLiteModelService._internal();
  factory TFLiteModelService() => _instance;
  TFLiteModelService._internal();

  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isLoaded = false;
  String _initializationError = '';
  String _classificationError = '';

  bool get isLoaded => _isLoaded;
  String get initializationError => _initializationError;
  String get classificationError => _classificationError;

  static const String _modelPath = 'assets/models/banknote_model.tflite';
  static const String _labelsPath = 'assets/models/labels.txt';

  /// Inicializa el intérprete TFLite y carga las etiquetas
  Future<void> initialize() async {
    if (_isLoaded) return;
    try {
      print('🧠 Inicializando servicio TFLite...');
      
      // Cargar intérprete
      _interpreter = await Interpreter.fromAsset(_modelPath);
      
      // Cargar etiquetas
      final labelsString = await rootBundle.loadString(_labelsPath);
      _labels = labelsString
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      _isLoaded = true;
      _initializationError = '';
      print('🧠 TFLite cargado con éxito. ${_labels.length} clases encontradas: $_labels');
    } catch (e) {
      _initializationError = e.toString();
      print('❌ Error al inicializar TFLite: $e');
    }
  }

  /// Clasifica una imagen local y devuelve la denominación más probable
  Future<TFLiteClassificationResult?> classifyImage(String imagePath) async {
    try {
      _classificationError = '';
      await initialize();
      if (_interpreter == null || _labels.isEmpty) {
        print('⚠️ TFLite no inicializado correctamente');
        return null;
      }

      // 1. Leer y decodificar la imagen
      final imageBytes = await File(imagePath).readAsBytes();
      var originalImage = img.decodeImage(imageBytes);
      if (originalImage == null) {
        print('⚠️ No se pudo decodificar la imagen para TFLite');
        return null;
      }

      // 1.1 Corregir orientación basada en metadatos EXIF (crítico para fotos tomadas en vertical)
      originalImage = img.bakeOrientation(originalImage);

      // 1.2 Si la imagen está en vertical (portrait), rotarla 90 grados para alinear el billete en horizontal (landscape)
      if (originalImage.width < originalImage.height) {
        print('🔄 [TFLite] Rotando imagen vertical a horizontal (90 grados)...');
        originalImage = img.copyRotate(originalImage, angle: 90);
      }

      // 2. Preprocesamiento: redimensionar a 224x224
      final resizedImage = img.copyResize(originalImage, width: 224, height: 224);

      // 3. Crear buffer de entrada estructurado [1, 224, 224, 3] (esperado por tflite_flutter run)
      // El modelo TFLite incluye la capa Lambda(preprocess_input) internamente,
      // por lo que enviamos los píxeles directamente como float [0.0, 255.0].
      var input = List.generate(
        1,
        (i) => List.generate(
          224,
          (y) => List.generate(
            224,
            (x) {
              final pixel = resizedImage.getPixel(x, y);
              return [
                pixel.r.toDouble(),
                pixel.g.toDouble(),
                pixel.b.toDouble(),
              ];
            },
          ),
        ),
      );

      // 4. Preparar el buffer de salida estructurado [1, cantidad_de_clases]
      var output = List.generate(1, (i) => List<double>.filled(_labels.length, 0.0));

      // 5. Correr inferencia usando los buffers estructurados
      _interpreter!.run(input, output);

      // Calcular promedio del valor de los píxeles para depuración
      double sum = 0.0;
      int count = 0;
      for (var batch in input) {
        for (var row in batch) {
          for (var col in row) {
            sum += col[0] + col[1] + col[2];
            count += 3;
          }
        }
      }
      final meanVal = count > 0 ? sum / count : 0.0;

      // 6. Obtener la clase con mayor confianza
      final probabilities = output[0];
      double maxProbability = -1.0;
      int maxIndex = -1;

      for (int i = 0; i < probabilities.length; i++) {
        if (probabilities[i] > maxProbability) {
          maxProbability = probabilities[i];
          maxIndex = i;
        }
      }

      if (maxIndex != -1) {
        final rawLabel = _labels[maxIndex];
        // Formatear etiqueta legible, ej: "1_dollar" -> "1"
        final formattedLabel = _formatLabel(rawLabel);
        
        print('📊 Predicción TFLite: $rawLabel (${(maxProbability * 100).toStringAsFixed(1)}%) | Píxel medio: ${meanVal.toStringAsFixed(1)} | Salida cruda: $probabilities');
        return TFLiteClassificationResult(
          label: formattedLabel,
          confidence: maxProbability,
        );
      }
    } catch (e) {
      _classificationError = e.toString();
      print('❌ Error al clasificar imagen con TFLite: $e');
    }
    return null;
  }

  /// Limpia las etiquetas y la denominación ("1_dollar" -> "1")
  String _formatLabel(String label) {
    // Si la etiqueta es "1_dollar", extrae "1"
    final regExp = RegExp(r'^(\d+)_dollar$');
    final match = regExp.firstMatch(label);
    if (match != null) {
      return match.group(1)!;
    }
    return label;
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isLoaded = false;
  }
}
