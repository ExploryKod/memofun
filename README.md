# Memofun

A personal quiz and memorization tool. Courses and quizzes are written as YAML files, built from the original
lesson texts (video transcripts, readings), and played in a web app made to **revise**, not only to test:
visual courses, "check all that apply" questions, explanations for every answer, and a practice mode for the
questions you got wrong.

The first program in it is the **Google IT Support Professional Certificate** (course 5, IT Security).

## Copyright notice

The lesson texts this project is built from (video transcripts, readings, slides) belong to their authors
(for example Google and IBM, through their Coursera courses). The courses, quizzes and images made from them
are **not shared and not meant for public use**. They are kept **only locally, or behind an authentication system
(a private GitHub repository)**, and serve **only my personal learning**: I already subscribe to the courses
these materials come from, and this tool is a way to revise them more efficiently.

- Never make a repository holding this material public, and never publish it (website, store, package, public
  fork, shared bundle or app build).
- The code, the format documentation and the examples written for this project are separate from that material.
- `pnpm start` in the API and in the front first runs [`scripts/check-private-repos.sh`](./scripts/check-private-repos.sh).
  It asks GitHub (anonymously) whether `memofun-api` and `memofun-front` are private and prints
  `OK - Copyright courses can stay on GitHub as the related repo is private`; if one of them is **public**, it
  prints an error and **stops the start** until you make it private. Offline, it only warns.

## Repository layout

This repository ties two projects together as git submodules:

| Folder | What it is | Stack |
|---|---|---|
| [`memofun-api/`](./memofun-api) | API, quiz and course content (`content/`), content checker | NestJS, Nx, SQLite / MongoDB |
| [`memofun-front/`](./memofun-front) | Web app: welcome page, quizzes, courses, error practice | Angular 17, Nx |
| [`scripts/`](./scripts) | Maintenance scripts for all repos | Bash |
| [`Agents.md`](./Agents.md) | Rules for writing content (read by AI agents, useful for humans too) | |

## Quick start

Requirements: **Node.js 24** (the default SQLite storage uses Node's built-in SQLite) and **pnpm**.

```sh
git clone --recurse-submodules git@github.com:ExploryKod/memofun.git
cd memofun
```

Already cloned without submodules? Run `git submodule update --init`.

**1. API** (http://localhost:3000/api)

```sh
cd memofun-api
pnpm install
cp .env.example .env    # defaults: SQLite storage, JWT auth, content loaded from content/
pnpm start
```

Change `JWT_SECRET` in `.env`. The SQLite file (`data/memofun.sqlite`) is created on first start. Demo account:
`demo` / `password123`. Docker, MongoDB and Firebase setups are described in the
[API README](./memofun-api/README.md) (French; [English](./memofun-api/README.en.md)).

**2. Front** (http://localhost:4200)

```sh
cd memofun-front
pnpm install
pnpm start
```

The dev build calls `http://localhost:3000/api` (`src/environments/environment.development.ts`).

> The API reads the YAML content **only at startup**: restart it after changing content.

## Content

Everything you play lives in `memofun-api/content/`, one folder level per level of the program:

```
content/it-support/                          program    index.yaml (title, structure)
└── c5-it-security/                          course     index.yaml
    └── m6-company-culture-for-security/     module     index.yaml
        └── s3-incident-handling/            sub-module index.yaml (quiz order)
            ├── incident-response.raw.txt    the lesson text, saved verbatim
            ├── incident-response.quiz.yaml  the quiz
            └── incident-response.course.yaml the visual course
```

- **One lesson = one quiz** (+ its course), all sharing the same base name.
- The `index.yaml` files are the source of truth for titles, order, colors and structure.
- Quizzes have two modes: `memo` (instant feedback, to memorize) and `eval` (submit, then score).
- Quiz and question **ids never change** once published: saved errors depend on them.

The full format (questions, answers, explanations, markup, courses, structure) is in
[`memofun-api/content/README.md`](./memofun-api/content/README.md). The writing rules (courses strictly from the
lesson text, few but hard questions, distractors close to the truth, sourced outside facts) are in
[`Agents.md`](./Agents.md).

Check content before committing it (from `memofun-api/`, must report 0 errors):

```sh
CONTENT_EXTRA_QUIZ_FILES= pnpm content:check
```

## Development

| Task | API (`memofun-api/`) | Front (`memofun-front/`) |
|---|---|---|
| Dev server | `pnpm start` | `pnpm start` |
| Tests | `pnpm test` | `pnpm test` |
| Build | `pnpm build` | `pnpm build` |
| Content check | `CONTENT_EXTRA_QUIZ_FILES= pnpm content:check` | |

## Git workflow

Work happens in the submodules; the parent repository records which commit of each one belongs together.

1. Commit (on a feature branch, merged into `main`) in `memofun-api` and/or `memofun-front`.
2. In the parent repository, commit the updated submodule pointers.
3. Before pushing, check that the repositories holding course material are still private (the same check runs
   at every `pnpm start`; it reports a problem if `memofun-api` or `memofun-front` is public):

```sh
bash scripts/check-private-repos.sh
```

4. Push the submodules **first**, then the parent:

```sh
git -C memofun-api push origin main && git -C memofun-front push origin main && git push
```

To delete every branch except `main` on GitHub, in all three repositories (lists them and asks first):

```sh
bash scripts/delete-remote-branches.sh
```
