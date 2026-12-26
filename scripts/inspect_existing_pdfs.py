from pathlib import Path
import fitz
import json

root = Path("docs")
out = Path("pdf-inspection")
out.mkdir(exist_ok=True)

summary = {}
for name in ("Extensa2519-WinXP-Guide-EN.pdf", "Extensa2519-WinXP-Guide.pdf"):
    path = root / name
    doc = fitz.open(path)
    text_dir = out / (path.stem + "-text")
    image_dir = out / (path.stem + "-pages")
    text_dir.mkdir(exist_ok=True)
    image_dir.mkdir(exist_ok=True)
    pages = []
    for index, page in enumerate(doc):
        text = page.get_text("text", sort=True)
        (text_dir / f"page-{index+1:02d}.txt").write_text(text, encoding="utf-8")
        pix = page.get_pixmap(matrix=fitz.Matrix(1.25, 1.25), alpha=False)
        pix.save(image_dir / f"page-{index+1:02d}.png")
        pages.append({
            "page": index + 1,
            "width": page.rect.width,
            "height": page.rect.height,
            "text_chars": len(text),
            "text": text,
        })
    summary[name] = {
        "pages": len(doc),
        "metadata": doc.metadata,
        "pages_detail": pages,
    }
(out / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
for name, record in summary.items():
    print(f"\n===== {name} ({record['pages']} pages) =====")
    for p in record["pages_detail"]:
        print(f"\n--- PAGE {p['page']} ({p['width']} x {p['height']}) ---")
        print(p["text"])
