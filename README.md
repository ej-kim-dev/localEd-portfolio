# localEd: School’s Local AI Assistant

In Korean schools, paperwork takes up a substantial sum of teachers’ time. AI can help with the search, forms, and drafts that fill a teacher’s day. School files also contain sensitive student information, so an assistant needs clear limits on what it can access and where the information goes.

I built localEd for a private school in Suwon. It runs on a Mac Studio and works through Google Chat, which teachers already use. It can search roughly 11,000 school files, make worksheets, draft assessment plans and student-record comments, and transcribe oral exams. The file index stays on the school’s machine.

Teachers already have enough apps and websites to manage. localEd uses a familiar conversation instead of asking them to learn another page: Pub/Sub carries Chat requests to the local service, and the answers or files return through Google Workspace.

| Explore | |
|---|---|
| **Case study** | [Read the case study](case-study/case-study.md) · [PDF](case-study/case-study.pdf) |
| **Upstage evaluation** | [Read the evaluation report](case-study/upstage-evaluation.md) · [PDF](case-study/upstage-evaluation.pdf) |
| **Architecture** | [See the system](docs/architecture.svg) |
| **Evidence and limits** | [See what was measured](docs/evidence.md) |
| **Runnable demo** | [Try the rubric workflow](demo/README.md) |
| **Video script** | [See the walkthrough](docs/demo-video-script.md) |
| **Next work** | [See the backlog](docs/backlog.md) |

![localEd architecture](docs/architecture.svg)

## How the private system works

localEd is a retrieval-augmented generation (RAG) system built around the school’s files. It reads documents, slides, scans, Hancom forms, and recordings, then indexes the extracted text locally. When a teacher asks a question, it finds relevant passages and gives them to the local language model before it answers. The response includes numbered sources that a teacher can check.

The assistant can also choose tools to read a file, transcribe audio, draft feedback, or create a document. Speech transcription uses Whisper on the Mac Studio. The oral-assessment workflow can produce a speaker-labelled transcript and a draft against a rubric, but speaker attribution and grading have not been validated against teacher-checked references. Any marks are labelled **AI-suggested, pending teacher review**. In the November pilot the configured rubric belonged to a different assessment, so grading was stopped when that mismatch was found.

The service checks the school domain and allowed Drive folders. Pub/Sub pulls Chat messages into the school machine without an inbound port. Logs keep counts and timings rather than student content. These limits are enforced in code. The private source repository and school data are not included here.

## What the pilot showed

Five English practice oral assessments, totalling 24 minutes 15 seconds of audio, ran through the local pipeline in 180.61 seconds on an M4 Max. All five runs completed. The same pilot exposed mixed speaker labels, one missed question-and-answer boundary, and the wrong placeholder rubric. It did **not** measure transcription accuracy against a corrected transcript, agreement with teachers’ grades, Korean recordings, or teacher time saved. [The evidence notes](docs/evidence.md) give the scope and numbers.

The rubric issue led to the [public demo](demo/README.md). The current Word reader is useful for search but separates table cells that a grading rubric needs to keep together. The demo reads a synthetic DOCX table with cell-level sources, checks its structure, and requires teacher approval of the exact JSON before grading can proceed. This approval gate works in the demo; connecting it to the private system is still planned.

## Use in December 2026

After the pilot, localEd transcribed about 120 recordings from the school's practice oral assessments and produced draft grades from them. Teachers used the drafts as a starting point and decided every final grade themselves. Agreement between the drafts and the final grades, transcription accuracy, and time saved were not measured.

## Reading handwriting

The first version read scanned handwriting with Apple's built-in OCR, which got 30.7% of characters wrong on 20 pages of English student writing. Switching scans and images to a vision model that runs on the school's Mac brought that down to 6.1%. The new model was also told to skip crossed-out words, so part of the gain comes from the workflow. [The evidence notes](docs/evidence.md) explain the scoring and its limits.

## Run the public demo

From the `demo/` folder, with Python 3.10+ and no extra packages:

```bash
python3 -m rubric_pipeline demo
python3 -m unittest discover -s tests -v
```

The demo contains synthetic material only. No school, staff, or student files are published here.

## My role

I chose the school tasks localEd should handle, designed the Google Chat workflow and local RAG setup, set the access and privacy boundaries, and checked the system against real school work. I reviewed the results, found gaps such as the flattened rubric and mixed speakers, directed changes, tested them, and deployed the service on the school’s Mac Studio. AI coding assistants, including Claude Code and Codex, helped write and revise code under my direction. The decisions about what to build, what to test, and whether an output was useful were mine.

*Eun Johng Kim · [GitHub](https://github.com/ej-kim-dev)*
