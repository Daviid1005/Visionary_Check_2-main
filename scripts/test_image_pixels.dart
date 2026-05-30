import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  print('Decodificando una imagen de prueba...');
  // Buscar un archivo .jpg o .png en el dataset para probar
  final dir = Directory('assets/datasets/billetes/usa_currency');
  if (!dir.existsSync()) {
    print('El directorio del dataset no existe.');
    return;
  }
  
  File? sampleFile;
  for (final entity in dir.listSync(recursive: true)) {
    if (entity is File && (entity.path.endsWith('.jpg') || entity.path.endsWith('.jpeg') || entity.path.endsWith('.png'))) {
      sampleFile = entity;
      break;
    }
  }
  
  if (sampleFile == null) {
    print('No se encontro ninguna imagen de prueba.');
    return;
  }
  
  print('Cargando imagen de prueba: ${sampleFile.path}');
  final bytes = sampleFile.readAsBytesSync();
  final image = img.decodeImage(bytes);
  if (image == null) {
    print('Error decodificando la imagen.');
    return;
  }
  
  print('Dimensiones: ${image.width}x${image.height}');
  print('Formato de pixel: ${image.format}');
  
  final pixel = image.getPixel(0, 0);
  print('Pixel(0,0): r=${pixel.r}, g=${pixel.g}, b=${pixel.b}');
  print('Pixel(0,0) runtimeType: r=${pixel.r.runtimeType}, g=${pixel.g.runtimeType}');
  
  // Imprimir rango de algunos pixeles
  for (int i = 0; i < 5; i++) {
    final p = image.getPixel(i * 10, i * 10);
    print('Pixel(${i*10}, ${i*10}): r=${p.r}, g=${p.g}, b=${p.b}');
  }
}
