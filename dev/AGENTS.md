# AGENTS.md

## Repository overview

**stbl** — Stabilize Objects

A set of consistent, opinionated functions to quickly check objects,
convert them to the desired configuration, or deliver informative error
messages when that is not possible.

<https://stbl.wrangle.zone/>, <https://github.com/wranglezone/stbl>

### Philosophy

stbl follows [Postel’s
Law](https://en.wikipedia.org/wiki/Robustness_principle): be liberal in
what you accept (convert when safe), conservative in what you return
(ensure inputs have the expected classes and features). The goal is to
fail fast with clear error messages before expensive operations, and to
intelligently convert compatible types (e.g., `"1"` to `1L`).

### Function families

| Family | Purpose | Speed | Example |
|----|----|----|----|
| `to_*()` | Fast type conversion | Fast | `to_int("1")` → `1L` |
| `is_*_ish()` | Check if convertible (single logical) | Fast | `is_int_ish(1.0)` → `TRUE` |
| `are_*_ish()` | Check if convertible (element-wise) | Fast | `are_int_ish(c(1, 1.5))` → `c(TRUE, FALSE)` |
| `stabilize_*()` | Comprehensive validation | Slower | `stabilize_int(x, min_value = 0)` |
| `specify_*()` | Create pre-configured validators | N/A | `specify_int(min_value = 0)` |

**Supported types (but future development may add more):**
`chr`/`character`, `dbl`/`double`, `int`/`integer`, `lgl`/`logical`,
`fct`/`factor`, `lst`/`list`

**Variants:** - `*_scalar()` — optimized for length-1 values - British
spellings — `stabilise_*()` as synonyms

### Overall structure

The project follows standard R package conventions with these key
directories:

stbl/ ├── R/ \# R source code │ ├── aaa-conditions.R \# Error helpers
(.stbl_abort, .stop_cant_convert, etc.) │ ├── aaa-shared_params.R \#
Shared roxygen parameter definitions │ ├── stbl-package.R \#
Auto-generated package docs │ └── \*.R \# Function definitions, 1 file
~= 1 exported function ├── .github/ │ ├── ISSUE_TEMPLATE/ \# GitHub
issue templates │ └── workflows/ \# CI/CD configurations ├── .agents/ │
└── skills/ \# Agent skill definitions ├── tests/testthat/ \# Test suite
├── man/ \# Generated documentation ├── AGENTS.md \# Main agent setup
file ├── DESCRIPTION \# Package metadata ├── NAMESPACE \# Auto-generated
export information ├── NEWS.md \# Changelog └── Various config files \#
.gitignore, codecov.yml, etc.

------------------------------------------------------------------------

## Standard workflow

For any feature, fix, or refactor:

1.  **Update packages**:
    [`pak::pak()`](https://pak.r-lib.org/reference/pak.html)
2.  **Run tests** — confirm passing before changes:
    `devtools::test(reporter = "check")`. If any fail, stop and ask.
3.  **Plan** — identify affected R files; check if new exports are
    needed.
4.  **Test first** — write failing test, then implement:
    `devtools::test(filter = "name", reporter = "check")`.
5.  **Implement** — minimal code to pass tests.
6.  **Refactor** — clean up, keep tests green.
7.  **Document** — document any new or changed exports.
8.  **Verify**: Run `devtools::test(reporter = "check")`, then
    `devtools::check(error_on = "warning")` (as separate calls so the
    full check doesn’t run if there are test failures). Resolve
    warnings, errors, and NOTEs.
9.  **News** — update `NEWS.md` (see the news skill). Add a bullet at
    the top of the dev section: user-facing, one line, function name
    first, ending with `(#N).`; never guess an issue number.

------------------------------------------------------------------------

## General

- When working through Posit Assistant, prefer tools like the edit tool
  over shell edit commands.
- Use (git) bash for shell, not powershell.
- R console: use `--quiet --vanilla`.
- R versions: assume the installed R is the current release. We support
  the current release and the previous 4 minor versions (e.g. when R 4.6
  is current, we support 4.2 through 4.6). `Depends: R (>= ...)` in
  `DESCRIPTION` is the declared minimum; it must never be newer than the
  oldest supported version, and is only raised when we need a feature
  from a newer R. Don’t use features newer than that minimum. For
  example, at the time of this writing, 4.1 is the declared minimum
  because we don’t use anything from 4.2+, but we are “free” to increase
  that minimum to 4.2 if we need something from 4.2, and we can go to
  4.3 once 4.7 is released and we need something from 4.3.
- Always run `air format .` after generating or editing R code.
- Comments explain *why*, not *what*.
- Line-ending-only diffs (CRLF vs LF), e.g. in `tests/testthat/_snaps/`
  or `man/`, are noise on Windows. `.gitattributes` normalizes them to
  LF on commit. Ignore them; do not try to fix them. To confirm, use
  `git diff --ignore-cr-at-eol`.
- Do not remove comments ending in `----` (RStudio document outline
  markers) or `# nocov` comments (code coverage exclusions).

### Namespacing

Use `pkg::fn()` for all external package functions, with these
exceptions: - Functions from the `base` package - Functions from `stbl`
itself (including explicitly imported functions) - Functions from
`testthat` (and related packages like `httptest2`, `shinytest2`) when
writing tests - Functions from `shiny` when working within a Shiny app

### Writing

- Use sentence case for headings.
- Use US English.

### Proofreading

If the user asks you to proofread a file, act as an expert proofreader
and editor with a deep understanding of clear, engaging, and
well-structured writing.

Work paragraph by paragraph, always starting by making a TODO list that
includes individual items for each top-level heading.

Fix spelling, grammar, and other minor problems without asking the user.
Label any unclear, confusing, or ambiguous sentences with a FIXME
comment.

Only report what you have changed.

## Skills

| Triggers | Path |
|----|----|
| create GitHub issues | @.agents/skills/create-issue/SKILL.md |
| document functions | @.agents/skills/document/SKILL.md |
| from github | @.agents/skills/github/SKILL.md |
| implement issue / work on \#NNN | @.agents/skills/implement-issue/SKILL.md |
| add a NEWS bullet / update NEWS.md | @.agents/skills/news/SKILL.md |
| writing R functions / API design / error handling | @.agents/skills/r-code/SKILL.md |
| search / rewrite code | @.agents/skills/search-code/SKILL.md |
| writing or reviewing tests | @.agents/skills/tdd-workflow/SKILL.md |
