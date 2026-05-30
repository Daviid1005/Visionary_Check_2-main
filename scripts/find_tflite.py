import os

def main():
    root_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
    tflite_files = []
    
    for root, dirs, files in os.walk(root_dir):
        # Skip .git, .dart_tool, build
        if any(p in root for p in ['.git', '.dart_tool', 'build']):
            continue
        for fname in files:
            if fname.endswith('.tflite'):
                fpath = os.path.join(root, fname)
                tflite_files.append(fpath)
                
    print("Found TFLite files:")
    for f in tflite_files:
        print(f"  - {f} (Size: {os.path.getsize(f)} bytes)")

if __name__ == '__main__':
    main()
