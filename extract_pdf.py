import sys
import os
import re

sys.stdout.reconfigure(encoding='utf-8')

def extract_strings(filename):
    with open(filename, 'rb') as f:
        content = f.read()
    # Find printable ASCII strings
    strings = re.findall(b'[ -~]{4,}', content)
    return b'\n'.join(strings).decode('utf-8', errors='ignore')

def extract_text_pypdf(filename):
    try:
        import pypdf
        reader = pypdf.PdfReader(filename)
        text = ""
        for page in reader.pages:
            text += page.extract_text() + "\n"
        return text
    except ImportError:
        return None
    except Exception as e:
        return f"Error with pypdf: {e}"

def main():
    files = [
        "PDFs/RISC_TOY_Manual_251029_120812.pdf",
        "PDFs/Project_251119_115049.pdf"
    ]
    
    for f in files:
        print(f"--- Extracting from {f} ---")
        if not os.path.exists(f):
            print("File not found.")
            continue
            
        text = extract_text_pypdf(f)
        if text:
            with open("pdf_text.txt", "a", encoding="utf-8") as out:
                out.write(f"--- {f} ---\n{text}\n\n")
        else:
            with open("pdf_text.txt", "a", encoding="utf-8") as out:
                out.write(f"--- {f} (Strings) ---\n{extract_strings(f)}\n\n")
        print("\n" + "="*50 + "\n")

if __name__ == "__main__":
    main()
