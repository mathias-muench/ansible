---
name: pdf-embed-md
description: >-
  Use this skill whenever a PDF must carry its own extracted text as an
  embedded-file attachment in place: embed a markdown file (<stem>.md) into
  native PDFs with a visible text layer, and OCR scanned PDFs first, embedding
  <stem>.txt. The deliverable is the attachment inside the same PDF — no new
  files are created; OCR is only preprocessing for scans. Triggers on requests
  to embed, attach, or extract text into a PDF, make a scanned PDF
  searchable/readable, or prepare PDFs to be read back via the Read tool.
compatibility: Requires uv and Tesseract with language data (scoop install tesseract tesseract-languages) for the OCR path. pymupdf, pymupdf4llm (incl. pymupdf-layout/onnxruntime), and pytesseract resolve via uv; no native deps beyond Tesseract.
---

# pdf-embed-md

Embed a PDF's own text as an embedded-file attachment **in the same PDF, in place** — only the target PDF changes, no new or deleted files. OCR is a preprocessing step for scanned PDFs only; the embedded attachment is the deliverable.

## Scripts

Script paths are relative to this skill's directory — the folder containing this `SKILL.md`. Resolve `<skill-dir>/scripts/<name>` to an absolute path before running; never hardcode it (the skill may live in a project `.opencode/skills/` or the global `~/.config/opencode/skills/`), and do not assume the working directory is the skill dir — keep the user's repository as the working directory.

- `<skill-dir>/scripts/embed_md.py` — detect native vs scanned, extract markdown (native) or OCR text (scanned), embed it as `<stem>.md` / `<stem>.txt` in the PDF in place. If an embedded file with that name already exists, nothing is written. Prints a JSON summary to stdout, diagnostics to stderr. Never prompts interactively.

## Run

```bash
uv run <skill-dir>/scripts/embed_md.py <input.pdf> <lang>
```

`<lang>` is a Tesseract 3-letter code (`deu`, `eng`), not the 2-letter ISO code (`de`). Example:

```bash
uv run <skill-dir>/scripts/embed_md.py IMG_20260728_0001-1.pdf deu
```

Read the JSON on stdout (`file`, `mode`, `attachment`, `mime`, `chars`, `status`); diagnostics go to stderr. Exit codes: `0` embedded or already present, `1` processing failure, `2` invalid arguments — see `uv run <skill-dir>/scripts/embed_md.py --help`. `status` is `embedded` or `exists`; when an embedded file with the same name already exists the PDF is left untouched, so re-running is a safe no-op.

## What gets embedded

- **Native** PDF — first page has visible text (`get_texttrace()` `type == 0`): `<stem>.md`, MIME `text/markdown`, via `pymupdf4llm.to_markdown(use_ocr=False)`.
- **Scanned** PDF — no visible text (or only an invisible OCR layer, e.g. Canon `3 Tr`): render every page at native DPI + pytesseract → `<stem>.txt`, MIME `text/plain`.

Detection is deterministic (render mode), no heuristics.

## Extract (read back)

The markdown is a PDF **embedded-file attachment**, not page text: `page.get_text()` and other normal PDF text extraction will not return it. List and read attachments with pymupdf instead:

```bash
uv run --with pymupdf python -c "import pymupdf; d = pymupdf.open('file.pdf'); print(d.embfile_names()); print(d.embfile_get('stem.md').decode('utf-8'))"
```

`embfile_names()` lists the embedded files, `embfile_get(<name>)` returns the bytes.

## Validated working (do not deviate)

- Detection: `any(t.get("type") == 0 for t in page.get_texttrace())` — render mode 0 = visible, 3 = invisible (OCR layer). No thresholds, no fallbacks.
- Native DPI for OCR: `largest_image_width_px / page.rect.width` (1:1, no resampling).
- Native → `to_markdown(use_ocr=False)` — layout engine yields clean tables; core `find_tables` garbles borderless tables.
- Scanned → `get_pixmap(matrix=Matrix(scale, scale), colorspace=csRGB)` + pytesseract default segmentation.
- Attach: `embfile_add` then set `/Subtype` via `xref_set_key` on the new EmbeddedFile stream (the xref range added by `embfile_add`). `embfile_upd` is buggy — never use it. Skip embedding when `name in doc.embfile_names()`.
- Save: `incremental=True, encryption=PDF_ENCRYPT_KEEP` (in-place; default `encryption=1` errors with "changing encryption").
- Fail fast: `assert` on missing scan image / missing EmbeddedFile stream.

## Validated NOT working (do not repeat)

- tesseract CLI directly on `pdfimages` extracts — JPEG artifacts produce garbage.
- `--psm 6` — worse than default auto segmentation.
- pdfplumber on pure scans — mangled output.
- `embfile_upd` with bytes — crashes (`m_internal` AttributeError).
- Full save to the opened path without `incremental=True` — raises "save to original must be incremental".
- Heuristic detection (image-coverage ratio / text-length threshold) — the invoice's invisible Canon OCR layer defeats it; use render-mode instead.

See `BASELINE.md` for the measured pymupdf-migration baseline (render/OCR parity numbers vs the previous pypdfium2+pikepdf stack).
