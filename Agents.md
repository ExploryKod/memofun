# memofun — rules for agents

memofun is a personal quiz and memorization tool: `memofun-api` (NestJS) and `memofun-front` (Angular) are git
submodules of this repository. Quizzes and courses are YAML files in `memofun-api/content/` (format:
`memofun-api/content/README.md`).

## Content structure

- **The `index.yaml` files are the source of truth for the structure**, which differs from one program
  (certificate) to another. **Before adding content, read the program's top `index.yaml`**: its optional
  `structure` gives the folder `levels` (quizzes sit in the last one), the `lessons` kinds, the `quizId` pattern
  and the `order` convention. Follow it; `content:check` warns when content doesn't. Without `structure`, nothing
  is enforced (examples, test content): follow the existing folders.
- Example, Google IT Support (`content/it-support/index.yaml`): levels course › module › sub-module, e.g.
  `c5-it-security/m6-company-culture-for-security/s1-risk-in-the-workplace/`; sub-module folders are
  `s<n>-<slug>`.
- **One quiz = one lesson** (a video, a reading…). Its files sit together in the lesson folder (last level), with
  the same base name:
  - `<name>.raw.txt`: the video transcript or the reading text, **saved verbatim** (never edited, never "fixed");
  - `<name>.quiz.yaml`: the quiz;
  - `<name>.course.yaml`: the course;
  - `assets/`: images of the courses of this folder.
- **Every folder has an `index.yaml`**: `title`, optional `subtitle`, `order`, optional `display`
  (`title` | `fold` | `subtitle`: how the welcome page shows it; default by depth), optional `color` (default color
  of the quizzes below; a quiz `color` wins; blue | purple | teal | orange | pink), and `quizzes` (quiz ids in
  lesson order; no `quizzes` in a folder that only has sub-folders). These titles are the single source for the
  welcome page groups and the breadcrumbs.
- Quiz ids and `order`: as the program's `structure` says (IT Support: `it-support-c{course}-m{module}-{slug}`,
  no sub-module in the id; order course × 1000 + module × 100 + sub-module × 10 + lesson, e.g. 5614).
  **Never change a quiz or question id** once published, even when files move or a structure changes: saved
  errors depend on them.

## Courses: strictly from the transcript

- A course says **only what its transcript says**, written **in the transcript's language**.
- Allowed: rephrasing, sections, tables, diagrams, mnemonics and summaries as **memory aids**, and examples
  **taken from the transcript**.
- **Visual first** (the user is a visual learner): a course must be better than the video. Every section opens
  with a visual (`diagram` flow / cycle / layers / tree, `compare` table or `steps`), then short text, the
  `pitfall` and a `mnemonic` where useful. Avoid long paragraphs.
- Not allowed: facts from outside the transcript, invented examples presented as course content, links you have
  not checked (`resources:` is only for links verified by the user or opened and checked).
- If the transcript looks wrong, **do not repeat the error and do not silently correct it**: leave the point out
  of the course and tell the user.
- If a lesson **goes against another lesson** (or a verified source), **say it clearly** to the learner: in the
  course, a `pitfall` starting with `**Contradiction**:` that names the other lesson and says which to follow; in
  the quiz, a question or `help` built on the contradiction. Tell the user too.

## Quizzes

- `mode: memo`, **4 to 6 questions per lesson (fewer for a short lesson), 2 themes at most**, usually 4 answers per question. Few but
  hard: only important concepts someone could get wrong after one viewing (a nuance, a trade-off, a "why", a
  trap the transcript points out). **No obvious or common-sense question.**
- About **half "check all that apply"** (`multiple: true`), half single choice; at least a third are scenarios.
- **Right answers come from the transcript.** Wrong answers (distractors) may be invented; they must be clearly
  wrong according to the transcript.
- A `help` explanation **only when it adds something** (the reason, the nuance, the link to another idea, why a
  tempting answer is wrong). No `help` that only repeats the answer (memo markup: `**bold**`, `==key term==`, `++right++`, `--wrong--`,
  `- ` bullets, `> ` tip). `--text--` is drawn **struck through in red**: only for something false (a wrong
  answer, a misconception). To stress a true point, even in a `pitfall`, use `**bold**`.
- **Outside facts are allowed only in `help`, always with `sources`** (declared once per quiz file). No unsourced
  outside claim anywhere.
- **Quiz titles begin with a capital letter** and stay short: the group titles (`index.yaml`) give the context
  ("Privacy policy", not "IT Security – Privacy policy").

## Quizzes that train, not just test recognition

Model: the official course tests ("Check all that apply", plausible wrong answers, applying the idea). Every quiz
mixes these three kinds of questions:

- **"Check all that apply"** (`multiple: true` on the question): use it whenever the transcript gives a list
  (factors, tools, examples, steps, who/what/why…). One answer per item, each with its own `help`; at least one
  right and one wrong answer (one right answer is allowed: the player must not tick the others). Without
  `multiple`, a question has exactly one right answer.
- **Distractors close to the truth**: a wrong answer must be tempting for someone who half-knows the course.
  Best sources, in order:
  1. a **true idea from the course that belongs elsewhere** (another objective, another tool, another step:
     "a vulnerability scan" where the answer is "a penetration test"; a *target* where the answer is a *vector*);
  2. a **near miss** of the right answer (too strong, too broad, wrong order, the opposite of a nuance the
     transcript makes: "rarely encrypted" when it says "more commonly encrypted");
  3. a plausible practice the transcript does not support.
  Never an obviously absurd answer ("the cafeteria menu"). The right answer must not stand out by its length or
  wording: keep all answers similar in length, or give `short` versions to **wrong answers too** (only an answer
  with a `short` gets the expand badge, so a `short` on the right answer alone gives it away; `content:check`
  warns).
- **Apply, don't only recognize**: about one question in four is a short **scenario** (a log line, a request, a
  scan result, two threats to rank) where the player applies the idea. The right answer still follows directly
  from the transcript.
- **Explanations** (`help`) say why each answer is right or wrong *from the transcript* (name the idea it really
  belongs to for a near-truth distractor). Outside facts only with `sources`.

## YAML pitfalls

- Quote a text that starts with `**` or `==` (`"**Bold** start"`): in YAML a value starting with `*` is an alias.
- Quote texts containing `: ` or starting with `[`, `{`, `>`, `|`, `#`.

## Before saying content is done

Run, from `memofun-api/`:

```sh
CONTENT_EXTRA_QUIZ_FILES= pnpm content:check
```

It must report **0 errors** (warnings explained to the user). Then tell the user what comes from the transcript and
what (if anything) was added, with its source.
