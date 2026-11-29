# Demo: reading and checking a rubric before grading

This demo shows one improvement prompted by a real gap in localEd. It finds a rubric in an
allowed folder, reads its table without losing the relationship between marks and descriptors,
checks the result, and asks a teacher to approve the exact output before grading could use it.

```bash
python3 -m rubric_pipeline demo                        # whole workflow, about 1 second
python3 -m unittest discover -s tests -v               # 16 tests
python3 -m rubric_pipeline extract sample_drive/allowed/assessment/speaking_rubric_synthetic.docx
python3 -m rubric_pipeline approve out/speaking_rubric_synthetic.json --by "Ms Teacher"
python3 -m rubric_pipeline check-gate out/speaking_rubric_synthetic.json
```

Python 3.10+ and the standard library only. Run the commands from this `demo/` folder.

## What is real, what is simulated

| Step | In this demo | In localEd (private) |
|---|---|---|
| Teacher request | a fixed sentence (**simulated**) | Google Chat message via Pub/Sub |
| Authorization | local folder allow-list, blocks `../` and symlinks (**real logic, local files**) | Drive folder allow-list + domain check |
| Retrieval | keyword ranking with file + position citations (**real, simple**) | hybrid vector + keyword search over an index |
| Extraction | table-aware DOCX reader with cell-level sources (**real; this is the new part**) | today's reader flattens tables (see below) |
| Validation | explicit rules, located errors (**real**) | not yet present |
| Outputs | JSON, localEd-format Markdown, HTML review page (**real, local files**) | uploaded as Google Docs |
| Approval gate | SHA-256 fingerprint of the structured JSON (**real logic**, typed teacher name) | teacher = signed-in Chat user (to build) |
| Language model | **not used**: extraction is deterministic | local LLM chooses tools and grades |

## Why this step

localEd's current Word reader was built for search. On `speaking_rubric_synthetic.docx` it
produces 58 separate paragraphs (`A`, `2`, `4` … `LANGUAGE`, descriptor, descriptor …), so the
link between a band's marks and its descriptor is lost. Grading needs that link to be exact
and checkable, so this reader keeps the table structure and cites the source cell of every value.

## Files

- `rubric_pipeline/docx_tables.py`: reads paragraphs and tables (rows, columns, merged cells)
  from `.docx` with `zipfile` + `xml`.
- `rubric_pipeline/extract.py`: recognises the rubric layout (marks row + descriptor row per
  criterion). Anything else is reported, not guessed.
- `rubric_pipeline/validate.py`: rules a teacher can read; errors block approval.
- `rubric_pipeline/approval.py`: approval tied to the exact file contents.
- `rubric_pipeline/retrieval.py`: allow-list check and cited keyword search.
- `rubric_pipeline/render.py`: JSON, Markdown in localEd's rubric format, HTML review page.
- `rubric_pipeline/samples.py`: creates the synthetic sample "Drive" (`sample_drive/`).

All sample content was written for this demo. The descriptors are original wording, not IB
text, and no student or school data is included.

## Known limits

- One table layout is recognised (marks row + descriptor row). Detected vertical merges and
  other extraction warnings block approval. The reader does not detect every unsupported feature.
- `.docx` only. PDF and scanned rubrics would need a layout-aware parser.
- Retrieval is keyword-based; it demonstrates the citation contract, not search quality.
