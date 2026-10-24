"""Read-only PDF evidence. No RPG logic is inferred by this extractor."""
import hashlib
import json
import pathlib
import pymupdf

root = pathlib.Path(__file__).resolve().parents[1]
source = root / 'references' / 'Individualidades.pdf'
out = root / 'tmp' / 'book'
out.mkdir(parents=True, exist_ok=True)
doc = pymupdf.open(source)
pages = [{'pdfPage': i + 1, 'text': page.get_text(sort=True)} for i, page in enumerate(doc)]
(out / 'pages.json').write_text(json.dumps(pages, ensure_ascii=False, indent=2), encoding='utf-8')
(out / 'outline.json').write_text(json.dumps(doc.get_toc(), ensure_ascii=False, indent=2), encoding='utf-8')
(out / 'all.txt').write_text('\n\n'.join(f"=== PDF {p['pdfPage']} ===\n{p['text']}" for p in pages), encoding='utf-8')
print(json.dumps({'pages': len(doc), 'sha256': hashlib.sha256(source.read_bytes()).hexdigest(), 'outline': doc.get_toc()}, ensure_ascii=False))
for i in [0, 1, 2, 3]:
    doc[i].get_pixmap(matrix=pymupdf.Matrix(1, 1)).save(out / f'page-{i+1}.png')
print('\n'.join(f"=== PDF {p['pdfPage']} ===\n{p['text']}" for p in pages[:5]))
