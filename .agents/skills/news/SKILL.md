---
name: news
description: Write or update NEWS.md bullets for an R package. Use when adding a changelog entry, cleaning up NEWS.md, or deciding whether to credit a contributor.
metadata:
  trigger: "add a NEWS bullet / update NEWS.md"
---

# Write NEWS bullets

`NEWS.md` is for users of the package. It tells them that a feature exists and the basics of what it does, not how it was built.

## Bullet format

- One bullet per line: `* ` followed by a single line of text. No hard-wrapped lines, and no blank lines between bullets.
- Put new bullets at the top of the section for the development version (`# pkg (development version)`).
- Present tense, positive framing. Start the sentence with the function name (backticks and `()`): `` * `fn()` now accepts ... `` or `` * `fn()` installs ... ``, not `* Fixed ...`.
- Keep it short: say that the function or change exists and the very basics of what it does. Details such as default values, file locations, internal helpers, or how something is parsed belong in the documentation, not here.
- End with the issue number (and the contributor, if one should be credited) before the final period: `` * `fn()` now accepts ... (#42). `` or `` * `fn()` now accepts ... (@user, #42). ``
- If a related bullet already exists in the development version section, consider merging the new bullet into it instead of adding a new bullet. Combine issue numbers at the end of the surviving bullet: `` * `fn()` now accepts ... (#3, #9, #11). ``. Credit each contributor who should be credited, once.

## Issue numbers

**Never guess or invent an issue number.** Only use a number you received from the user, read from the branch name (`git branch --show-current`), or looked up with `gh` (for example `gh issue list`).

## Crediting contributors

Credit a contributor only if they are not the package maintainer.

1. Find the maintainer in `DESCRIPTION`: the `Maintainer` field, or the person with the `"cre"` role in `Authors@R`. In R, `desc::desc_get_maintainer()` returns it.
2. Find the current user: `gh api user --jq '.login, .name'` for the GitHub handle and name, and `git config user.name` / `git config user.email` for the git identity.
3. Compare the names and email addresses. If they match the maintainer, do not add a handle. If they don't match, credit the user with `@handle` from `gh api user --jq .login`.
4. If you cannot tell, or the bullet is for work by someone else (for example, an issue implemented on behalf of a named contributor), ask the user instead of guessing.

## Consolidate bullets for unreleased versions

Everything under a development version heading that has not been released will be seen by users as one release, so write the final result, not the history of development.

- Merge related changes into a single bullet.
- Drop bullets that were superseded by later changes, and drop internal-only changes (test refactors, internal helpers, documentation of workflow) that users cannot see.
- Keep every issue number from the bullets you merge or drop, combined at the end of the surviving bullet: `(#3, #9, #11)`. Credit each contributor who should be credited, once.

## Checklist

- Every bullet is a single line, and there are no blank lines between bullets.
- Each bullet starts with a function name where applicable and contains no implementation details.
- Each bullet ends with `(#N).` or `(@user, #N).` using a verified issue number.
- The maintainer is not credited.
