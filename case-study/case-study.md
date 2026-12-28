---
title: "localEd: a school AI assistant that works where teachers already work"
author: "Eun Johng Kim · Case study · November 2026, updated December 2026"
---

[Portfolio repository and runnable demo](https://github.com/ej-kim-dev/localEd-portfolio)

## Why I built it

In Korean schools, paperwork takes up a substantial sum of teachers’ time. At the private school in Suwon where I teach, useful information is spread across Drive documents, slides, scans, Hancom forms, and recordings. Teachers already use Google Chat, and another AI website would give them one more place to check. School files also contain sensitive student information, so access and data flow had to be part of the design.

localEd runs on a Mac Studio at the school and meets teachers in Google Chat. It indexes roughly 11,000 files locally, uses retrieval-augmented generation to answer from school material, and can create worksheets, assessment plans, and student-record drafts. It also transcribes oral assessments and prepares feedback for teacher review. The private system is broader than the rubric demo in this repository.

## What I built and how I worked

I chose the tasks, designed the Chat workflow and local retrieval system, set the privacy boundaries, and decided what a teacher should be able to check before using a result. I used AI coding assistants (Claude Code and Codex) to help implement changes. I directed the work, reviewed the code and outputs, tested them against school tasks, and deployed the service on the Mac Studio. When a test exposed a gap, I changed the workflow or the checks rather than treating a plausible draft as finished.

![localEd architecture](../docs/architecture.svg){width=100%}

A teacher sends a request in Chat. Pub/Sub carries it to the local service without opening an inbound port. The service checks access, searches the local file index when needed, and uses local models for writing, transcription, and speaker separation. Results go back through Chat or into a Google Drive results folder. [The architecture diagram](https://github.com/ej-kim-dev/localEd-portfolio/blob/main/docs/architecture.svg) shows the parts.

- **School files:** localEd reads Google Docs, Sheets, and Slides; PDFs and scans; DOCX, PPTX, XLSX, and HWPX; older office formats; images; and recordings. It combines keyword and vector search, with numbered source references.
- **Local models:** Whisper (MLX) handles speech, Qwen through Ollama handles writing and tool calls, bge-m3 supports search, and sherpa-onnx helps separate speakers. The models run on the school machine. Google Workspace carries requests and results.
- **Checks in code:** Drive folders are allow-listed; logs exclude student content; temporary recordings are deleted after decoding. Citation IDs are checked and unmatched quotes are flagged. Draft marks stay labelled *AI-suggested, pending teacher review*. A teacher still has to check whether a source really supports an answer.
- **What remains incomplete:** speaker labels have not been validated against a human reference, and in the November pilot the configured rubric belonged to a different assessment. The production teacher-approval gate for rubrics has not yet been integrated.

## What the oral-assessment pilot showed

On 10 November 2026, five English practice assessments (24 minutes 15 seconds of audio) ran through the pipeline on one Apple M4 Max. All five completed in 180.61 seconds, from Drive download through transcript rendering. Google Doc creation and the Chat round trip were outside that timing. Whisper large-v3-turbo took 39.75 seconds for speech recognition, compared with 78.23 seconds for full large-v3.

The completed runs exposed problems that matter more than a fast demo:

- Teacher questions and student answers sometimes shared a speaker label. Forcing two speakers made the result worse. A change that keeps automatic speaker count and merges stray short speakers has been drafted, but not merged or measured again.
- One recording had no question-and-answer boundary even though the transcript contained teacher questions. That case belongs in a regression test.
- The server’s rubric was for a different assessment (/40 rather than /30). Grading was stopped; no marks were issued.
- In two places Whisper gave different versions of a learner’s grammar. The recording needs to be heard before that wording is used for assessment.

There is no accuracy figure here for real oral-exam transcription, speaker attribution, agreement with teacher grades, Korean recordings, or teacher time saved. [The evidence notes](https://github.com/ej-kim-dev/localEd-portfolio/blob/main/docs/evidence.md) state exactly what was and was not measured. The private test suite had 225 passing tests on Linux; the Mac-only speech and OCR parts were outside that run.

## After the pilot

In December 2026, localEd transcribed about 120 recordings from the school’s practice oral assessments and produced draft grades. Teachers used the drafts as a starting point and decided every final grade. How closely the drafts matched the final grades was not measured.

I also tested how localEd reads handwriting, using 20 pages from nine graduated students who gave consent. The OCR it started with got 30.7% of characters wrong. A vision model running on the school’s Mac got 6.1% wrong, so localEd now uses it for scans and images. Only the vision model was told to skip crossed-out words, so this compares two workflows rather than pure recognition.

## Why the demo focuses on a document

The wrong rubric exposed a document-reading gap. localEd’s current Word reader was made for search. On the synthetic rubric in this repository, it produces 58 separate paragraphs, leaving marks far from their descriptors. That is risky when a later task depends on the table’s structure.

The public [rubric demo](https://github.com/ej-kim-dev/localEd-portfolio/tree/main/demo) works through that step with synthetic files. It retrieves from an allowed local folder, refuses paths outside it, reads the DOCX table with a source cell for each value, and checks bands, descriptors, duplicates, and the stated total. A broken draft reports three located errors. Approval is tied to the exact JSON contents with a SHA-256 fingerprint; editing the JSON voids approval. The output matches localEd’s rubric format, but the approval gate is still a demo feature and has not been connected to the private service.

The demo uses the Python standard library and has 16 tests. The next check is a small extraction benchmark on synthetic and public forms, followed by a teacher-checked transcript set and another run on the speaker failures. Those results will show whether the changes help in actual school use.
