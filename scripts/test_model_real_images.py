import tensorflow as tf
import numpy as np
import os
from PIL import Image

def main():
    model_path = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'assets', 'models', 'banknote_model.tflite'))
    labels_path = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'assets', 'models', 'labels.txt'))
    dataset_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'assets', 'datasets', 'billetes', 'usa_currency'))
    
    if not os.path.exists(model_path):
        print(f"[ERROR] Model file not found: {model_path}")
        return
    if not os.path.exists(labels_path):
        print(f"[ERROR] Labels file not found: {labels_path}")
        return
    if not os.path.exists(dataset_dir):
        print(f"[ERROR] Dataset directory not found: {dataset_dir}")
        return
        
    print(f"[INFO] Loading model: {model_path}")
    interpreter = tf.lite.Interpreter(model_path=model_path)
    interpreter.allocate_tensors()
    
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    
    with open(labels_path, 'r') as f:
        labels = [line.strip() for line in f if line.strip()]
        
    print(f"[INFO] Classes: {labels}")
    
    # Iterate through all class subdirectories
    subdirs = [d for d in os.listdir(dataset_dir) if os.path.isdir(os.path.join(dataset_dir, d)) and d != 'test_set']
    subdirs.sort()
    
    for subdir in subdirs:
        class_path = os.path.join(dataset_dir, subdir)
        files = [f for f in os.listdir(class_path) if f.lower().endswith(('.jpg', '.jpeg', '.png'))]
        print(f"\nEvaluating folder: {subdir} ({len(files)} files)")
        
        # Take up to 3 files
        test_files = files[:3]
        for fname in test_files:
            fpath = os.path.join(class_path, fname)
            
            # Load and preprocess image using PIL to resize to 224x224
            img = Image.open(fpath).convert('RGB')
            img_resized = img.resize((224, 224))
            img_array = np.array(img_resized, dtype=np.float32)
            
            # Add batch dimension [1, 224, 224, 3]
            input_data = np.expand_dims(img_array, axis=0)
            
            interpreter.set_tensor(input_details[0]['index'], input_data)
            interpreter.invoke()
            output_data = interpreter.get_tensor(output_details[0]['index'])
            
            max_idx = np.argmax(output_data[0])
            pred_label = labels[max_idx]
            confidence = output_data[0][max_idx]
            
            print(f"  File: {fname}")
            print(f"    Prediction: {pred_label} (confidence: {confidence:.4f})")
            print(f"    Raw probabilities: {output_data[0]}")

if __name__ == '__main__':
    main()
