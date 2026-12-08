---
name: python-style
description: >-
  Use this skill when writing, editing, reviewing, or designing Python code —
  .py files, Python packages, modules, scripts, tests, pytest, ruff, type hints,
  pydantic models, or Python dependency and API design. Describes the author's
  central Python style and conventions — minimal focused code, idiomatic
  libraries, let-it-crash error philosophy, atomic writes, constants over
  configuration, and comment conventions. Consult before non-trivial Python
  edits, even if the user only says "fix this script" or "add a function"
  without naming Python.
---

# Python Style

- **Focus, Focus, Focus.** Avoid all boilerplate that does not belong to
  funcionality. No pretty output, no error handling, no elaborate arg parsing.
- **Minimal does not mean obfuscated.** Code shall be idiomatic. Be generous
  with libraries the allow to show the task in code. Be greedy with libraries
  that add bells, whistels and sugar.
- **Avoid useless variables and functions.** A variable that is referred only
  once, a short function called only once, all this only requests cross
  reference look up from the reader. Instead use perfect Structured Programming.
- No early returns, breaks, exits. Large code block are no problem as long as
  they do not contain surprises.
- **Dependencies express intent idiomatically** — they are welcome when they
  make the code say _what_ happens instead of _how_:
  - `mistralai`: typed content chunks (`DocumentURLChunk`, `ImageURLChunk`),
    `client.chat.parse(response_format=<pydantic model>)`.
  - `pydantic`: `Split`/`Booking` are the parse-time contract — JSON schema for
    Mistral, parse-back type, raw-number cross-checks on construction.
    `Entry`/`Zeile` is the plain ledger shape; a `TypeAdapter(list[Entry])`
    validates the ledger array on every load.
- **Let it crash** (Erlang mantra). No `try/except` anywhere; the original
  exception with its traceback is the error report. No fallback, no graceful
  degradation, no retry. If behavior deviates from the expectation: fail.
  Predictability first. If normal execution already raises, do not add `if`,
  `assert`, `try/except`, or another guard just to make that crash explicit.
  Dereferencing `None` from a required lookup is enough. Route "not found" only
  when the program has an actual not-found path; a possible `None` return alone
  does not create one.
- **Errors crash, states route.** Distinguish real errors (hash mismatch,
  refused device action, unparseable input) from valid states ("not found",
  "unset", "already absent"). States drive decisions and reports; they are never
  exceptions and never wrapped as such.
- **No error handling ≠ no error visibility.** pydantic `ValidationError`
  pinpoints the offending field; the SDK raises precise HTTP errors; the run
  stops at the exact document. The user fixes or removes the file and reruns —
  the ledger (saved after every document) resumes losslessly. The one sanctioned
  `try/except` wraps only the model answer: it records a stub, it never swallows
  (ADR-0016). Everything else — API, network, Belegjahr, unprocessable file
  types — still crashes.
- **Atomic ledger writes.** Temp file + `os.replace` — two lines that make a
  crash mid-write impossible to corrupt the ledger.
- **Constants over configuration.** Model, system prompt, form dicts, GWG
  threshold: top-of-file constants. No CLI options at all — fixed positional
  argv (`process YEAR DIR`, `report YEAR`); the ledger name is the rule
  `ledgerYYYY.json`, wrong invocations crash. The VAT opt-in is a hard-coded
  fact, not a setting.
- **No comments unless the code cannot say it.** Section comments structure the
  file; the rest is code.
- **Comments as memory.** A comment must match the value or code it annotates.
  Anything that once failed carries the failure evidence (error, refusal, cause)
  in its comment, so a future edit does not retry it.
- **Auto-formatting is enabled.** Do not fight the formatters, accept the
  standard format.
