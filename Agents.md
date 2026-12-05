# memofun — rules for agents

memofun is a personal quiz and memorization tool: `memofun-api` (NestJS) and `memofun-front` (Angular) are git
submodules of this repository. Quizzes and courses are YAML files in `memofun-api/content/` (format:
`memofun-api/content/README.md`).

## Content structure

- **One quiz = one video.** Its files sit together in the module folder, with the same base name:
  - `<name>.raw.txt`: the video transcript, **saved verbatim** (never edited, never "fixed");
  - `<name>.quiz.yaml`: the quiz;
  - `<name>.course.yaml`: the course;
  - `assets/`: images of the courses of this folder.
- **Every folder has an `index.yaml`**: `title`, optional `subtitle`, `order`, and `quizzes` (quiz ids in video
  order). These titles are the single source for the welcome page groups and the breadcrumbs. Example path:
  `content/it-support/c5-it-security/m6-company-culture-for-security/`.
- Quiz ids: `<program>-c<course>-m<module>-<slug>`, e.g. `it-support-c5-m6-privacy-policy`.
  Quiz `order`: course × 1000 + module × 10 + lesson (e.g. 5063).

## Courses: strictly from the transcript

- A course says **only what its transcript says**, written **in the transcript's language**.
- Allowed: rephrasing, sections, tables, diagrams, mnemonics and summaries as **memory aids**, and examples
  **taken from the transcript**.
- Not allowed: facts from outside the transcript, invented examples presented as course content, links you have
  not checked (`resources:` is only for links verified by the user or opened and checked).
- If the transcript looks wrong, **do not repeat the error and do not silently correct it**: leave the point out
  of the course and tell the user.

## Quizzes

- `mode: memo`, about 4 themes of 4 to 6 questions, usually 4 answers per question (one correct, unless the
  question is meant to have several).
- **Right answers come from the transcript.** Wrong answers (distractors) may be invented; they must be clearly
  wrong according to the transcript.
- Every answer has a `help` explanation (memo markup: `**bold**`, `==key term==`, `++right++`, `--wrong--`,
  `- ` bullets, `> ` tip).
- **Outside facts are allowed only in `help`, always with `sources`** (declared once per quiz file). No unsourced
  outside claim anywhere.
- **Quiz titles begin with a capital letter** and stay short: the group titles (`index.yaml`) give the context
  ("Privacy policy", not "IT Security – Privacy policy").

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
