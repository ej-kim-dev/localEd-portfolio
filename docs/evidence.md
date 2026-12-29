# Evidence: what is measured, what is not

Every claim in this portfolio points here. The source code of localEd is in a private repository
because it runs on school data; the numbers below are aggregate figures that contain no student
information.

## 1. Pilot benchmark: five English oral-assessment recordings (10 Nov 2026)

**Scope.** Five practice (Pre-DP) English B speaking assessments, 24 min 15.36 s of audio in total,
processed once each on the school's Apple M4 Max (36 GiB RAM) with models already cached.
Run and reported by a separate benchmark agent (Codex), not by me by hand.

| Measure | Result |
|---|---|
| Pipeline runs completed | **5 of 5** |
| Total pipeline time | **180.61 s** for 24 min 15 s of audio (about 8× faster than real time; 36.1 s per recording on average) |
| What the pipeline time includes | Drive reads and downloads, audio decoding, Whisper ASR, local-LLM Q&A detection, speaker diarization, self-introduction name check, document rendering |
| What it excludes | Creating/sharing the Google Docs and the Google Chat round trip |
| Speech recognition only (Whisper large-v3-turbo, MLX) | **39.75 s** |
| Speech recognition, full Whisper large-v3 baseline | **78.23 s** (about 2× the turbo time) |
| Recordings where a teacher-Q&A boundary was emitted | 4 of 5 |
| Word timestamps with an invalid start/end interval | 0 of 2,660 (checks validity, not timing accuracy) |

**Failures found by the benchmark** (these drive the backlog):
- Speaker blocks mixed teacher questions and student answers; speaker labels cannot yet be used to
  filter "student only" speech.
- One recording got no Q&A boundary although its own transcript contains the teacher's questions.
- The grading rubric configured on the server was a placeholder for a *different* assessment
  (/40 instead of the speaking rubric's /30). Grading was therefore not run, and no marks were issued.

**Not measured (do not infer these):** word error rate against a human reference, speaker-attribution
accuracy, timing accuracy, grading agreement with teachers, teacher review time, Korean performance,
behaviour under concurrent load or at production scale.

## 2. School use: practice oral assessments (December 2026)

After the pilot, localEd was used for the school's practice oral assessments.

| Item | Result |
|---|---|
| Recordings transcribed | About 120 |
| Draft grades | Produced as a starting point for teachers |
| Final grades | Decided by teachers |

**Not measured:** transcription accuracy, agreement between draft and final grades, speaker-attribution
accuracy, and teacher time saved.

## 3. Handwriting test: 20 pages (November 2026)

**Scope.** The writing pages (3 to 5) of nine graduated students' scanned English articles, used with
their consent: 20 pages, 2,942 reference words. Some pages were faint or heavily corrected.

| Reader | Characters wrong | Words wrong | Seconds per page |
|---|---|---|---|
| Apple Vision OCR, Korean + English (localEd at the start) | **30.7%** | 64.5% | under 1 |
| Apple Vision OCR, English-only second pass | 20.0% | 34.9% | about 1 |
| Local vision-language model (qwen3.6:27b), now used for scans and images | **6.1%** | 7.7% | 8 to 12 |

Two cloud readers were tested on the same pages for comparison and scored 12.1% and 13.8% of
characters wrong.

**How it was scored.** Case, punctuation and spacing were ignored. Printed headers and Korean letters
were removed from every reader's output. The answer key was drafted by an AI model and checked by me
against the scans.

**Limits.** Only the local vision model was told to skip crossed-out words, so this compares two
workflows, not pure character recognition. It is one school and English handwriting only. Korean
handwriting and photographs were not tested.

## 3a. Upstage comparison (November 2026)

localEd's own file reader and local Qwen model were compared with Upstage Document Parse, the Upstage
OCR model and Solar on document questions, student-record drafts, assessment-plan forms and handwriting.
Only approved files were sent: consented work from graduated students and files without student data.
[The evaluation report](../case-study/upstage-evaluation.md) gives the setups, numbers and limits.

| Measure | Result |
|---|---|
| Document questions (2 documents, 24 questions) | 19 to 23 correct across setups; localEd through Chat 20.5 |
| Student-record drafts, second blind round (10 students, one rater) | local reader + Qwen 3.7 / 5; Upstage + Solar 3.5 / 5 |
| Slide decks read by the improved local reader | 24,492 → 61,905 characters (Upstage: 152,918) |
| Cloud cost | about $5 on the first day; later tests under $1 |

## 4. Software quality checks

| Check | Result | Scope |
|---|---|---|
| localEd automated test suite | **225 passed**, 1 skipped | Linux, Python 3.13, 10 Nov 2026, private repo commit `cc8757a`. macOS-only parts (MLX Whisper, Vision OCR) are not exercised on Linux. |
| This portfolio's demo tests | **16 passed** | `python3 -m unittest discover -s tests` in `demo/`, standard library only |
| Demo output loads in localEd's real rubric loader | **Yes**: 4 criteria, total 30, no placeholders | checked against private commit `cc8757a` |
| Demo's generated Word file opens in LibreOffice | **Yes** | LibreOffice headless conversion |

## 5. A document-processing gap found while preparing this portfolio

localEd's Word reader (built for search) turns a `.docx` into paragraphs. On the synthetic rubric in
`demo/`, it produces **58 separate paragraphs**: the band marks (`2`, `4`, `6` …) end up far from the
descriptors they belong to, so the table's meaning is lost. That is acceptable for keyword and
vector search, but not for extracting a rubric that grading will depend on. The demo in this
repository is the fix I am proposing: a table-aware reader that keeps every cell's position, so
each extracted value can cite its source.

## 6. Workload context (not results)

The school's intended annual oral-assessment workload is about **240 recordings** (≈180 English,
≈60 Korean). About 120 were processed in December 2026 (section 2). At the pilot's average of 36 s per
recording, 240 recordings would take roughly 2.4 hours of machine time. That is a projection from five
English recordings, not a measurement, and Korean performance has not been measured.

## 7. Claims this portfolio deliberately does not make

- No accuracy percentage for transcribing real oral exams (there is no human-verified reference yet).
- No comparison claim against any commercial transcription service.
- No claim of validated grading, bilingual (Korean) grading, or teacher time saved.
- No claim of model training or fine-tuning: localEd uses existing open models.
