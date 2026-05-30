import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

void main() async {
  print('Iniciando prueba de inferencia TFLite en Dart...');
  final modelPath = 'assets/models/banknote_model.tflite';
  final labelsPath = 'assets/models/labels.txt';
  
  if (!File(modelPath).existsSync()) {
    print('Error: El modelo no existe en $modelPath');
    return;
  }
  
  // Cargar modelo
  final interpreter = Interpreter.fromFile(File(modelPath));
  print('Modelo cargado. Input details: ${interpreter.getInputTensors()}');
  print('Output details: ${interpreter.getOutputTensors()}');
  
  // Leer etiquetas
  final labels = File(labelsPath).readAsLinesSync();
  print('Etiquetas: $labels');
  
  // Crear input artificial (todo ceros)
  final input = Float32List(1 * 224 * 224 * 3);
  final output = Float32List(1 * labels.length);
  
  print('Corriendo inferencia con input plano (todo 0.0)...');
  interpreter.run(input, output);
  print('Inferencia completada.');
  print('Output: $output');
  
  interpreter.close();
}
