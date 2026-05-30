import tensorflow as tf
import numpy as np
import os

def main():
    model_path = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'assets', 'models', 'banknote_model.tflite'))
    
    if not os.path.exists(model_path):
        print(f"[ERROR] Model file not found")
        return
        
    interpreter = tf.lite.Interpreter(model_path=model_path)
    interpreter.allocate_tensors()
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    
    labels = ['10_dollar', '1_dollar', '20_dollar', '2_dollar', '5_dollar']
    
    # 1. All zeros (black image)
    black_input = np.zeros(input_details[0]['shape'], dtype=np.float32)
    interpreter.set_tensor(input_details[0]['index'], black_input)
    interpreter.invoke()
    out_black = interpreter.get_tensor(output_details[0]['index'])[0]
    print(f"Black input prediction: {labels[np.argmax(out_black)]} (idx: {np.argmax(out_black)})")
    print(f"  Probs: {out_black}")
    
    # 2. All 255s (white image)
    white_input = np.ones(input_details[0]['shape'], dtype=np.float32) * 255.0
    interpreter.set_tensor(input_details[0]['index'], white_input)
    interpreter.invoke()
    out_white = interpreter.get_tensor(output_details[0]['index'])[0]
    print(f"White input prediction: {labels[np.argmax(out_white)]} (idx: {np.argmax(out_white)})")
    print(f"  Probs: {out_white}")
    
    # 3. All 127s (gray image)
    gray_input = np.ones(input_details[0]['shape'], dtype=np.float32) * 127.5
    interpreter.set_tensor(input_details[0]['index'], gray_input)
    interpreter.invoke()
    out_gray = interpreter.get_tensor(output_details[0]['index'])[0]
    print(f"Gray input prediction: {labels[np.argmax(out_gray)]} (idx: {np.argmax(out_gray)})")
    print(f"  Probs: {out_gray}")

if __name__ == '__main__':
    main()
