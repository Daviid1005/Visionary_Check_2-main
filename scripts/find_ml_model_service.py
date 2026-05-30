import os

def main():
    lib_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', 'lib'))
    references = []
    
    for root, dirs, files in os.walk(lib_dir):
        for fname in files:
            if fname.endswith('.dart'):
                fpath = os.path.join(root, fname)
                with open(fpath, 'r', encoding='utf-8', errors='ignore') as f:
                    content = f.read()
                    if 'MLModelService' in content or 'ml_model_service.dart' in content:
                        references.append(fpath)
                        
    if references:
        print("Found references to MLModelService:")
        for ref in references:
            print(f"  - {ref}")
    else:
        print("No references to MLModelService found in lib/")

if __name__ == '__main__':
    main()
