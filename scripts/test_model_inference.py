import tensorflow as tf
import numpy as np
import os

def main():
    model_path = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'assets', 'models', 'banknote_model.tflite'))
    labels_path = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'assets', 'models', 'labels.txt'))
    
    if not os.path.exists(model_path):
        print(f"[ERROR] Model file not found: {model_path}")
        return
        
    print(f"[INFO] Loading model: {model_path}")
    interpreter = tf.lite.Interpreter(model_path=model_path)
    interpreter.allocate_tensors()
    
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    
    print("\n[INPUT DETAILS]")
    for i, detail in enumerate(input_details):
        print(f"  Input {i}: name='{detail['name']}', shape={detail['shape']}, dtype={detail['dtype']}, quantization={detail['quantization']}")
        
    print("\n[OUTPUT DETAILS]")
    for i, detail in enumerate(output_details):
        print(f"  Output {i}: name='{detail['name']}', shape={detail['shape']}, dtype={detail['dtype']}, quantization={detail['quantization']}")

    if os.path.exists(labels_path):
        with open(labels_path, 'r') as f:
            labels = [line.strip() for line in f if line.strip()]
        print(f"\n[LABELS] Found ({len(labels)}): {labels}")
    else:
        print("\n[ERROR] Labels file not found!")

    # Run with random float inputs to see if the outputs change or are constant
    print("\n[INFERENCE TEST] Running inference with random inputs...")
    for j in range(3):
        # Generate random input in range [0, 255]
        random_input = np.random.uniform(0.0, 255.0, size=input_details[0]['shape']).astype(np.float32)
        interpreter.set_tensor(input_details[0]['index'], random_input)
        interpreter.invoke()
        output_data = interpreter.get_tensor(output_details[0]['index'])
        print(f"  Run {j+1} - Max probability index: {np.argmax(output_data[0])}, Probs: {output_data[0]}")

if __name__ == '__main__':
    main()
