# Plan: CompTIA A+ (Core 1 & 2) program, IBM courses on Coursera

Status: **in progress**. Focus for now: **courses** only; quizzes come later.

Done: program skeleton; Part 1 › Module 1 › "Laptops, mobile devices and accessories" (10 lessons: verbatim
`.raw.txt` + `.course.yaml`). Courses now render **without a quiz** (the `quiz:` id is the lesson id; the
quiz of the same id may come later; `hasQuiz` is served so the "Practice" buttons only appear when it exists).

Source: Coursera, IBM, "Preparation for CompTIA A+ Certification".

## Course structure (as given)

- Part 1: Core 1: Hardware and Network Troubleshooting
- Part 2: Core 2: OS, Software, Security and Operational Procedures
- Part 3: Practice Exams for CompTIA A+ Certification: Core 1 & 2

Inside each part: modules. Inside each module: sub-modules. Inside each sub-module: readings (the
structured course), video transcripts and a cheat sheet.

## Proposed folder structure

```
memofun-api/content/comptia-a-plus/
  index.yaml                          # "Preparation for CompTIA A+ Certification (IBM)"
  p1-core-1-hardware-and-network-troubleshooting/
    index.yaml
    m1-<module-title>/
      index.yaml
      s1-<sub-module-title>/
        index.yaml
        <lesson>.raw.txt              # video transcript or reading text, verbatim
        <lesson>.course.yaml
        <lesson>.quiz.yaml            # later
  p2-core-2-os-software-security-operational-procedures/
  p3-practice-exams-core-1-and-2/
```

Program `structure` (top `index.yaml`):

- `levels: [part, module, sub-module]` (a single Coursera course, so no `course` level)
- `lessons: [video, reading, cheat-sheet]`
- `quizId: "aplus-p{part}-m{module}-{slug}"`
- `order: "part × 1000 + module × 100 + sub-module × 10 + lesson"` (e.g. Part 2, module 3, sub-module 1,
  lesson 4 = 2314)

Existing ids never change once published (see Agents.md).

## Working rules (from Agents.md)

- Transcripts and readings are saved **verbatim** in `.raw.txt`.
- A course says only what its source says, in the source's language (expected: English).
- Visual first: each section opens with a diagram / `compare` / `steps`, then short text, `pitfall`,
  `mnemonic`.
- Transcript looks wrong, or contradicts another lesson: leave the point out or flag it with
  `**Contradiction**:`, and tell the user. Never silently fix.
- Before saying content is done: `CONTENT_EXTRA_QUIZ_FILES= pnpm content:check` from `memofun-api/`, 0 errors.

## Open points

1. **Readings**: proposed to treat as source text (`.raw.txt` verbatim, `.course.yaml` built from it), like
   videos. To confirm.
2. **Cheat sheets**: proposed as a lesson of the sub-module (`cheat-sheet-<topic>.raw.txt` + `.course.yaml`,
   a compact `compare` / `steps` memory aid), or raw reference files with no course. To decide.
3. **Part 3 (practice exams)**: probably already questions, not lessons. Leave empty for now; design with the
   quiz work, unless the material is given earlier.
4. **Exam version** (220-12xx codes) for the `index.yaml` subtitle: unknown, optional.

## Next steps (after an explicit go)

1. Create the `index.yaml` skeleton (program + three parts), run `content:check`.
2. User sends the first module's material with module and sub-module titles.
3. For each lesson: save `.raw.txt`, write `.course.yaml`, list it in the folder `index.yaml`.
4. Quizzes later, per lesson (see Agents.md, "Quizzes that train").
