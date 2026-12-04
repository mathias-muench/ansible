# /// script
# dependencies = ["pymupdf", "pymupdf4llm", "pytesseract"]
# ///
"""Embed a PDF's extracted text as an attachment in the PDF itself, in place.

Native PDFs (visible text layer) get <stem>.md (text/markdown) via
pymupdf4llm; scanned PDFs are OCR'd at native DPI via pytesseract and get
<stem>.txt (text/plain). A JSON summary goes to stdout, diagnostics to
stderr. Never prompts interactively.

If an embedded file with the same name already exists, nothing is written
and the JSON reports "status": "exists". Exit codes: 0 = embedded or
already present, 1 = processing failure, 2 = invalid arguments.
"""

import argparse
import json
import sys
from pathlib import Path

import pymupdf
import pymupdf4llm
import pytesseract


def has_visible_text(page):
    return any(t.get("type") == 0 for t in page.get_texttrace())


def native_scale(path):
    doc = pymupdf.open(str(path))
    page = doc[0]
    imgs = page.get_images(full=True)
    assert imgs, "scan has no image on first page"
    best = max(imgs, key=lambda t: t[2] * t[3])
    scale = best[2] / page.rect.width
    doc.close()
    return scale


def attach(doc, name, data, mime):
    before = doc.xref_length()
    doc.embfile_add(name, data, filename=name)
    after = doc.xref_length()
    found = None
    for x in range(before, after):
        t = doc.xref_get_key(x, "Type")
        if t[0] == "name" and "EmbeddedFile" in t[1]:
            found = x
            break
    assert found is not None, "no EmbeddedFile stream after embfile_add"
    doc.xref_set_key(found, "Subtype", "/" + mime.replace("/", "#2F"))


def extract(pdf_path, lang):
    doc = pymupdf.open(str(pdf_path))
    native = has_visible_text(doc[0])
    doc.close()
    if native:
        data = pymupdf4llm.to_markdown(str(pdf_path), use_ocr=False).encode("utf-8")
        return "native", pdf_path.stem + ".md", "text/markdown", data
    scale = native_scale(pdf_path)
    doc = pymupdf.open(str(pdf_path))
    text = "\n".join(
        pytesseract.image_to_string(
            page.get_pixmap(
                matrix=pymupdf.Matrix(scale, scale),
                colorspace=pymupdf.csRGB,
                alpha=False,
            ).pil_image(),
            lang=lang,
        )
        for page in doc
    )
    doc.close()
    return "scanned", pdf_path.stem + ".txt", "text/plain", text.encode("utf-8")


def main():
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument("pdf", help="target PDF; modified in place")
    parser.add_argument(
        "lang", help="Tesseract 3-letter language code for the OCR path (e.g. deu, eng)"
    )
    args = parser.parse_args()
    pdf_path = Path(args.pdf)
    mode, name, mime, data = extract(pdf_path, args.lang)
    doc = pymupdf.open(str(pdf_path))
    if name in doc.embfile_names():
        summary = {
            "file": str(pdf_path.resolve()),
            "mode": mode,
            "attachment": name,
            "mime": mime,
            "chars": len(doc.embfile_get(name)),
            "status": "exists",
        }
        doc.close()
    else:
        attach(doc, name, data, mime)
        doc.save(str(pdf_path), incremental=True, encryption=pymupdf.PDF_ENCRYPT_KEEP)
        doc.close()
        summary = {
            "file": str(pdf_path.resolve()),
            "mode": mode,
            "attachment": name,
            "mime": mime,
            "chars": len(data),
            "status": "embedded",
        }
    print(
        f"mode={mode} attachment={name} mime={mime} status={summary['status']} chars={summary['chars']}",
        file=sys.stderr,
    )
    print(json.dumps(summary))


if __name__ == "__main__":
    main()
