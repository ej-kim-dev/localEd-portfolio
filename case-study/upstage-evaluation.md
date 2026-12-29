---
title: "localEd: School’s Local AI Assistant"
author: "Eun Johng Kim · Upstage evaluation · November 2026"
---

In Korean schools, paperwork takes up a substantial sum of teachers’ time. AI could reduce the time spent searching for files, preparing forms, and drafting routine documents. But school files also contain sensitive student information, so an assistant needs clear limits on what it can access and where that information goes.

localEd was built around the needs of a private school in Suwon. It runs on a Mac Studio and works through Google Chat, which all teachers at the school already know. It can search and extract information from roughly 11,000 school files, make worksheets, draft assessment plans and student-record comments, and transcribe oral exams. The file index stays on the school’s machine.

## 1. Why localEd was built

School staff already use Google Workspace, but the information they need is spread across documents, slides, scans, recordings, and Hancom forms. Finding the right file is often the first task. The assistant then has to read it well enough to give a teacher something useful.

Teachers already have enough apps, websites, and subscriptions to manage. A separate AI page would be one more place to check. localEd was built into Google Chat so a teacher can ask for help in the same place they already talk to colleagues. Pub/Sub carries the message to the local service, and the answer comes back in the same conversation.

localEd uses retrieval-augmented generation (RAG) to make its answers specific to the school. When a teacher asks a question, it searches a local index of school files and sends relevant passages to the language model. That way, when a question is generic, it is still able to produce the desired response. When a request calls for a file, localEd can return a Google Doc, Sheet, or HWPX file with a link so that teachers can continue editing.

Running all of this on one Mac Studio was part of the challenge. The model might be able to write well, but it cannot use a table or image that the file reader missed. localEd therefore had to find the right document and read it properly before it could produce a decent draft.

## 2. What localEd does

localEd runs as a Python service on a Mac Studio, with Google Chat as its interface. It checks that the sender belongs to the school domain, decides how to handle the request, and replies in Chat. It has viewer access to the school files and content manager access to a subfolder, where it creates files when needed. While a task runs, it sends a rough time estimate and progress updates. It uses the conversation for context and asks for clarification before starting if the request is unclear.

Table 1. Components.

| Function | Component | Runs |
| :---- | :---- | :---- |
| Speech to text | mlx-whisper large-v3-turbo with word timestamps | local |
| Who spoke | sherpa-onnx diarization; names only from a speaker's own self-introduction | local |
| Language model | qwen3.6:27b through Ollama (text and images), about 50 tokens/s | local |
| Search | bge-m3 embeddings + SQLite FTS5 keywords, rank fusion, 3 excerpts per document | local |
| File readers | docx/pptx/xlsx/hwpx via zip and XML; pypdf; old .hwp/.ppt/.xls readers; ffmpeg for recordings | local |
| OCR | macOS Vision (Korean + English) with an English-only second pass; local vision model for full-page scans | local |
| Storage | Google Drive/Docs/Sheets/Chat only | Google |
| Optional reader/writer | Upstage Document Parse, OCR model, Solar (solar-pro4) | cloud, approved folders |

For RAG, localEd indexes about 11,200 Drive files on the school’s machine, with owner-only access. Its code keeps document text out of logs, deletes each job’s private temporary folder, checks quotes against sources, and names speakers only when they introduce themselves. AI marks and drafts are labelled for teacher review. Spreadsheet text is escaped so a spoken answer cannot become a formula.

## 3. Where Upstage fits

Upstage’s APIs were tested as optional parts of the localEd workflow. Document Parse read approved PDFs and slide decks, OCR was tested on handwritten pages, and Solar used extracted text to draft student-record comments. Their results were compared with the local tools to see where Upstage helped. Document Parse was especially useful for tables and images that the first local reader missed. Only files from an approved folder were sent, and names in the text were replaced with codes before Solar received it.

## 4. How it was tested

The first round compared three setups on the same requests and source files. A used localEd’s original file reader and the local Qwen model. B changed only the reader to Upstage Document Parse, so comparing A with B showed what better file reading contributed. C kept Upstage’s reading but used Solar to write the answer. Comparing B with C showed what changed when the writing model changed.

The setups were put to the test and graded on accuracy and efficiency. For tasks that had a more subjective output, teachers would rate the results.

Table 2. School tasks and test measures.

| School task | Material and setups | Grading Criteria |
| :---- | :---- | :---- |
| Document Q&A | 2 documents were given. Each combination A, B, and C was tested on questions about the documents. | Accuracy of answers; language; time |
| Student-record comments | Project files from 10 students were given. A, B, and C drafted comments first. | Quality; evidence from the files |
| Assessment plans | The 2026 curriculum plan was given. A, B, and C read the plans and wrote a new one for 2027, first as Markdown, then as HWPX. | Table content; form layout; missing details |
| Handwriting | 9 scanned handwritten papers were given. Apple Vision, Upstage OCR and Document Parse, and a local vision model were tested. | Character error; word error |

## 5. Results and changes

### 5.1 Reading school files

The first local reader missed tables and text inside images. Upstage Document Parse recovered much more from slides and PDFs, including their tables. Typed Word files showed a smaller difference (Table 3).

Table 3. Characters read by file type.

| File type | localEd  | Upstage | Ratio | Table rows kept (localEd / Upstage) |
| :---- | :---- | :---- | :---- | :---- |
| Slide decks (pptx) | 19,489 | 123,948 | 6.4x | 0 / 1,326 |
| PDF | 5,471 | 18,335 | 3.4x | 0 / 126 |
| Word (docx) | 12,106 | 12,642 | 1.0x | 0 / 12 |

This led to a local step that reads embedded images and turns tables into Markdown. In the follow-up slide-deck test, local extraction rose from 24,492 to 61,905 characters; it also added 35% to PDFs and recovered all 12 Word tables. Upstage still read 152,918 characters from those decks, showing where the local reader could improve further.

### 5.2 Answering questions from documents

On two documents and 24 questions, the setups answered 19 to 23 correctly. Solar with the full document scored 23; localEd through Chat scored 20.5. In this test, full-document context beat search excerpts. Solar took about two seconds per answer, compared with 30 to 43 seconds locally, but answered in the wrong language three times in one group.

### 5.3 Drafting student-record comments

For ten graduated students, Upstage’s richer reading raised the local writer’s first-round ratings by about one point on average. Typed-only files showed little difference. Solar was fast, but seven of its first ten drafts exceeded the 1,500-byte limit and three used prohibited names. Length and name checks were moved into code, with a shorter retry when needed. The next ten drafts met both rules. After the local reader improved, the second blind round was close: 3.7 for localEd and 3.5 for Upstage with Solar (Table 4).

Table 4. Ratings of student-record drafts (10 students).

| Round | Setup | Rating (/5) | Notes |
| :---- | :---- | :---- | :---- |
| 1 | localEd readers (A) | 3 to 5 | Upstage reading about +1 point; no difference for typed-only work |
| 1 | Upstage + Solar (C) | n/a | 7 of 10 over the byte limit; 3 drafts with banned names |
| 2 | D: local reader with pictures and tables + Qwen | 3.7 | preferred for 8 of 10 students |
| 2 | C2: Upstage + Solar, rules enforced | 3.5 | 0 of 10 over the limit |

### 5.4 Filling assessment-plan forms

The first assessment plan was rebuilt from Markdown and lost the school form’s layout. The next version filled the school’s own HWPX file, keeping its layout and checking week numbers and regulation years in code. Some fonts differed, and missing 2027 content was marked for review.

A real Chat request then exposed three gaps: a supposed criteria file was an approval form, the index skipped a converted plan, and the model described the task without starting it. Search and task routing were revised so localEd could open named files across folders, start a clear form request, and say when source information was missing. One course-design step now sets the names, weeks, points, and weights throughout the form. Missing standards codes are flagged rather than invented.

The next run produced a 783-piece plan in 32 minutes. It placed four projects into three assessment sections, used weights of 30, 30, and 40 percent, and left 52 review markers instead of inventing standards codes. The new course standards and a content review are still needed before use.

### 5.5 Questions through Google Chat

Text-based school questions produced similar answers. For a question that depended on tables, Upstage found details the first local reader missed. Only one of five initial requests was rated across all three setups: 4 for localEd and 3 for each Upstage setup. One Chat request scored 4.0, 2.8, and 3.2 respectively across five criteria. These individual cases do not establish a ranking.

With the improved local reader, the five school requests were rated again without revealing which answer was new. The average rose from 3.4 to 3.6. An assessment-plan answer improved from 2 to 4 once its tables were readable. A student-project answer fell from 3 to 2 because search found generic course plans instead of student work. Reading more text could not fix the wrong retrieval.

### 5.6 Reading handwriting

The handwriting test scored 20 writing pages from nine graduated students’ scanned articles. Some pages were faint or heavily corrected.

Table 5. Handwriting, 20 pages (2,942 reference words).

| Reader | Characters wrong | Words wrong | Seconds per page | Cost |
| ----- | ----- | ----- | ----- | ----- |
| Apple Vision OCR, Korean + English (localEd at the start) | 30.7% | 64.5% | under 1 | free |
| Apple Vision OCR, English-only second pass | 20.0% | 34.9% | about 1 | free |
| Upstage OCR model | 13.8% | 26.0% | 7.5 | about \$0.03 |
| Upstage Document Parse (OCR forced) | 12.1% | 18.8% | 10.6 | about \$0.46 |
| Local vision-language model (qwen3.6:27b) | 6.1% | 7.7% | 8 to 12 | free |

On clearer pages from six students, Apple OCR had about 25% character error, Upstage Document Parse about 6%, and the local vision model about 3%. Corrected pages were harder for all three. Apple’s confidence stayed high even when the text was wrong, so localEd now uses the local vision model for full-page scans and images, with Apple OCR as a fallback. Upstage was a substantial improvement over the original OCR path.

### 5.7 Time and cost

The local path has no per-request API charge. The first day of Upstage testing, including assessment plans, cost about \$5; later tests cost under \$1, including \$0.46 for handwriting. Solar took 2 to 15 seconds to answer, compared with 33 to 129 seconds locally. Document Parse accounted for most cloud cost, so its readings were cached by file content.

## 6. What the results mean

The largest improvement came from reading source files properly. Upstage helped most with images and tables in slides and PDFs; the improved local reader then narrowed the gap in student-record drafts. Solar was faster, but its writing did not clearly score better in this small test. Search also mattered: a well-read document was of little use when the wrong files were retrieved.

Length, name, and language rules needed code checks rather than prompts alone. For handwriting, the local vision model scored best, though it was instructed to skip crossed-out words while the OCR readers were not. The error rates therefore measure these workflows, not just character recognition.

## 7. Limits of the test

- This was one school and one rater: ten students for record comments, nine articles for handwriting, five school questions rated before and after the reader change, and one Chat request. No statistical test was run on the rating differences.
- The handwriting key was AI-drafted and checked against the scans. The local vision model alone was told to skip crossed-out words, which affects the comparison.
- Synthetic recordings produced 0.8% character error in Korean and 4.4% word error in English at roughly 30 times real-time speed. A real oral exam has not been scored against a corrected transcript, and official rubric descriptors are still placeholders.
- Handwritten Korean, photographs, and Upstage Information Extraction on school forms were not tested. Manual Upstage Studio trials with HWPX text, PDFs, and handwriting were promising but not measured. Versions and prices may change.
- The cloud tests used consented work from graduated students and files without student data. Sending current students’ files would require a school decision.

## 8. Next steps

One Mac Studio handled useful school tasks, but the tests showed how much depends on reading and finding the right source. Upstage exposed gaps in the first local reader and offered a faster option for approved material. The local reader and output checks were improved from those results.

Next, search needs to find sets of student work more reliably. Handwritten Korean and harder scans need testing, and a real oral exam needs scoring against a corrected transcript. Ratings from other teachers would show whether these early results hold beyond one rater.

## 9. Project role and record

Eun Johng Kim identified teachers’ needs, designed localEd’s workflow and access boundaries, chose approved test material, evaluated drafts, and revised the system after school tasks exposed gaps. AI coding assistants helped with implementation and experiments under his direction. He reviewed the changes and decided whether the outputs met teachers’ needs.

The live system is in a private repository; the Upstage experiments are on a separate branch. Student work, raw outputs, and the handwriting key remain in an owner-only folder. The public repository contains the case study, evidence notes, and a runnable demo with synthetic files: [github.com/ej-kim-dev/localEd-portfolio](https://github.com/ej-kim-dev/localEd-portfolio).

## Appendix: handwriting scoring details

- Pages: writing pages 3 to 5 from nine six-page scans; blank pages, prompts, brainstorm pages, and rubrics excluded.
- Answer key: original spelling and grammar kept; crossed-out words omitted; margin insertions placed at their caret.
- Scoring: case, punctuation, and spacing ignored; printed headers and Korean letters removed from every reader’s output.
- Readers: Apple Vision; Upstage Document Parse with forced OCR; Upstage OCR; and qwen3.6:27b with thinking off, instructed to skip crossed-out words.
