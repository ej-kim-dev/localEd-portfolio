# Demo video script (about 2½ minutes)

Record in one take with a terminal and a browser side by side. Use only this repository's
synthetic files. Do not show the private repository, Google accounts, or any school or student
documents.

| Time | Screen | Say (adapt freely) |
|---|---|---|
| 0:00–0:20 | README, architecture diagram | "I teach at a school in Suwon. Paperwork takes up a substantial sum of teachers’ time, so I built localEd inside the Google Chat they already use. It searches school files on a Mac Studio, drafts documents, and helps with oral assessments while keeping the index at school." |
| 0:20–0:45 | `docs/evidence.md`, section 1 | "In a pilot on five English oral assessments, 24 minutes of audio, all five runs completed in about three minutes. The benchmark also found real failures: mixed speaker labels, a missed Q&A boundary, and a placeholder rubric for the wrong assessment. I don't claim an accuracy figure yet, because there is no human-checked reference." |
| 0:45–1:00 | `demo/README.md`, the "what is real" table | "The wrong rubric made a gap in the document reader clear. This demo keeps the table structure and makes a teacher check the extracted rubric. It uses synthetic files and needs no installs." |
| 1:00–1:50 | terminal: `python3 -m rubric_pipeline demo` (scroll slowly) | Step 2: "A file outside the allowed folders is refused, even through `../`." Step 3: "Retrieval cites the file and the position of each match." Step 4: "The table becomes four criteria, each band with its marks and its descriptor, and every value names its source cell." Step 5: "A broken draft gives three precise errors instead of a guess." Step 6: "The demo blocks grading until a teacher approves the structured JSON. Editing that JSON blocks it again; production integration remains planned." |
| 1:50–2:10 | browser: `out/speaking_rubric_synthetic.review.html` | "This is the page the teacher reviews: every descriptor next to the cell it came from, plus the validation results." |
| 2:10–2:25 | terminal: `python3 -m unittest discover -s tests -v` | "Sixteen tests cover the reader, extraction, validation, access control and the approval gate." |
| 2:25–2:40 | case study PDF, last section | "Next, I want to test the extraction against more forms and check the speaker and Q&A failures against transcripts a teacher has corrected." |

Tips: increase the terminal font size, clear the screen before each command, and keep the
browser zoom at about 125%.
