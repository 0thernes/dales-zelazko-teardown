"""Render each page of a PDF to PNG so formulas can be read exactly (text extraction drops symbols)."""
import sys
import fitz  # PyMuPDF

def main(pdf_path: str, out_dir: str, zoom: float = 2.0) -> None:
    doc = fitz.open(pdf_path)
    for i, page in enumerate(doc, start=1):
        pix = page.get_pixmap(matrix=fitz.Matrix(zoom, zoom), alpha=False)
        pix.save(f"{out_dir}/page-{i:02d}.png")
    print(f"pages={doc.page_count}")
    meta = doc.metadata or {}
    for k in ("title", "author", "creator", "producer", "creationDate", "modDate"):
        # ascii() keeps this safe on consoles that are not UTF-8 (the title contains a Polish Z-dot).
        print(f"{k}={ascii(meta.get(k))}")

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], float(sys.argv[3]) if len(sys.argv) > 3 else 2.0)
