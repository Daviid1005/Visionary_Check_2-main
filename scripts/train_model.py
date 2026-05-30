import os
import numpy as np
import tensorflow as tf
from tensorflow.keras.preprocessing import image_dataset_from_directory
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Dense, GlobalAveragePooling2D, Dropout
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.applications.mobilenet_v2 import preprocess_input

def train_and_export():
    # 1. Rutas del dataset y destino
    dataset_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'assets', 'datasets', 'billetes', 'usa_currency'))
    output_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'assets', 'models'))
    
    if not os.path.exists(dataset_dir):
        print(f"❌ Error: La ruta del dataset no existe: {dataset_dir}")
        return
        
    print(f"📂 Cargando dataset desde: {dataset_dir}")
    
    # 2. Configuración de parámetros y detección de clases
    BATCH_SIZE = 16
    IMG_SIZE = (224, 224)
    EPOCHS = 10

    # Obtener todas las subcarpetas del dataset excluyendo 'test_set' y archivos sueltos
    class_names = [d for d in os.listdir(dataset_dir)
                   if os.path.isdir(os.path.join(dataset_dir, d)) and d != 'test_set']
    class_names.sort()
    
    print(f"✅ Clases para entrenar detectadas dinámicamente: {class_names}")
    
    # 3. Cargar datasets especificando class_names explícitamente (ignora test_set)
    train_dataset = image_dataset_from_directory(
        dataset_dir,
        class_names=class_names,
        validation_split=0.2,
        subset="training",
        seed=123,
        image_size=IMG_SIZE,
        batch_size=BATCH_SIZE
    )
    
    validation_dataset = image_dataset_from_directory(
        dataset_dir,
        class_names=class_names,
        validation_split=0.2,
        subset="validation",
        seed=123,
        image_size=IMG_SIZE,
        batch_size=BATCH_SIZE
    )
    
    # Guardar las etiquetas en labels.txt
    os.makedirs(output_dir, exist_ok=True)
    labels_path = os.path.join(output_dir, 'labels.txt')
    with open(labels_path, 'w') as f:
        for name in class_names:
            f.write(f"{name}\n")
    print(f"📝 Archivo de etiquetas guardado en: {labels_path}")
    
    # 4. Optimizar lectura de datos
    AUTOTUNE = tf.data.AUTOTUNE
    train_dataset = train_dataset.prefetch(buffer_size=AUTOTUNE)
    validation_dataset = validation_dataset.prefetch(buffer_size=AUTOTUNE)
    
    # 5. Cargar base MobileNetV2 pre-entrenada sin la capa superior de clasificación
    base_model = MobileNetV2(input_shape=(224, 224, 3), include_top=False, weights='imagenet')
    base_model.trainable = False  # Congelar pesos base
    
    # 6. Construir el modelo
    model = Sequential([
        tf.keras.layers.Input(shape=(224, 224, 3)),
        tf.keras.layers.Lambda(preprocess_input), # Preprocesamiento MobileNetV2 (-1 a 1)
        base_model,
        GlobalAveragePooling2D(),
        Dropout(0.2),
        Dense(len(class_names), activation='softmax') # Capa de clasificación
    ])
    
    model.compile(
        optimizer='adam',
        loss='sparse_categorical_crossentropy',
        metrics=['accuracy']
    )
    
    model.summary()
    
    # 7. Entrenar el modelo
    print("\n🚀 Iniciando entrenamiento del modelo...")
    model.fit(
        train_dataset,
        validation_data=validation_dataset,
        epochs=EPOCHS
    )
    
    # 8. Convertir a TensorFlow Lite directamente desde memoria
    print("\n🛠️ Convirtiendo modelo a TensorFlow Lite (TFLite)...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    tflite_model = converter.convert()
    
    # 9. Guardar archivo final .tflite
    tflite_model_path = os.path.join(output_dir, 'banknote_model.tflite')
    with open(tflite_model_path, 'wb') as f:
        f.write(tflite_model)
        
    print(f"🎉 Modelo TFLite exportado con éxito a: {tflite_model_path}")
        
if __name__ == '__main__':
    train_and_export()
