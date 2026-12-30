---
name: document
description: Document package functions. Use when asked to document functions.
metadata:
  trigger: "document functions"
---

# Document functions

*All* R functions in `R/` should be documented in roxygen2 `#'` style, including internal/unexported functions.

- Run `air format .` then `devtools::document()` after changing any roxygen2 docs.
- Changes that `devtools::document()` makes because of a different installed version of roxygen2 or another tool (for example a bumped `RoxygenNote`/`Config/roxygen2/version`, or re-rendered link targets in unrelated `man/*.Rd` files) are always fine. Don't revert them.
- Use sentence case for all headings.
- Wrap roxygen comments at 80 characters, filling each line as full as possible. After editing a line, re-flow the rest of its paragraph (or `@param`/`@returns` entry, or bullet) so no line ends early just because it was previously wrapped differently. Continuation lines of tags are indented 2 spaces; continuation lines of bullets align with the text after the bullet marker.
  - It is fine to break a markdown link inside its link text, for example `[Agent` at the end of one line and `Skills specification](url)` at the start of the next. Rd renders it as a single `\href{url}{Agent Skills specification}`. Start the link on the line where it begins to fit, rather than pushing the whole link to the next line.
  - A URL that is longer than the remaining width cannot be broken. Leave it where it falls, even if the line exceeds 80 characters.
  - Do not re-flow `@examples`/`@examplesIf` code, fenced code blocks, or tables. Avoid breaking inside a backtick code span.
- Files matching `R/import-standalone-*.R` are imported from other packages and have their own conventions. Do not modify their documentation.
- After documenting functions, run `devtools::document(roclets = c('rd', 'collate', 'namespace'))`.
- Whenever you add a new (non-internal) documentation topic, also add the topic to `_pkgdown.yml`.
- Use `pkgdown::check_pkgdown()` to check that all topics are included in the reference index.

## Error classes in `@returns`

For functions that throw stbl errors, don't hand-write the list of classes. Include `man/rmd/error-classes.md` as a child chunk, then build the bullets with `.doc_errors()` in an asis chunk (see `R/aaa-doc_errors.R`):

```r
#' @returns (`integer`) The input as an integer vector, or an error condition with classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_null(),
#'   .doc_err_coerce("integer"),
#'   .doc_err(c("some", "subclass"), "when something happens.")
#' )
#' ```
```

Use the shared `.doc_err_*()` helpers when one exists, `.doc_err()` for one-off entries, and `.doc_err_other()` for bullets that aren't a stbl subclass. Entries are sorted alphabetically and duplicate subclasses error.

## Shared parameters

**Parameters used in more than one function** go in `R/aaa-shared_params.R` under `@name .shared-params`. Functions inherit them with `@inheritParams .shared-params`. See `R/aaa-shared_params.R` for current definitions (if it exists).

Shared params blocks: alphabetize parameters, use `@name .shared-params` (with leading dot), include `@keywords internal`, end with `NULL`.

Multiple shared-params groups (e.g. `.shared-params-io`, `.shared-params-parsing`) are appropriate when parameters are only shared within a file and closely related files.

## Parameter documentation format

```r
#' @param param_name (`TYPE`) Brief description (usually 1-3 sentences. Can
#'   include [cross_references()]. Additional details on continuation lines if
#'   needed.
```

Function-specific `@param` definitions always appear *before* any `@inheritParams` lines. If all parameters are defined locally, omit `@inheritParams` entirely.

### Type notation

These are non-exhaustive examples. Other classes (such as `httr2_response`) are possible

| Notation | Meaning |
|----------|---------|
| ``(`character`)`` | Character vector |
| ``(`character(1)`)`` | Single string |
| ``(`logical(1)`)`` | Single logical |
| ``(`integer`)`` | Integer vector |
| ``(`integer(1)`)`` | Single integer |
| ``(`double`)`` | Double vector |
| ``(`vector(0)`)`` | A prototype (zero-length vector) |
| ``(`vector`)`` | A vector of unspecified type |
| ``(`list`)`` | List |
| ``(`data.frame`)`` | Data frame or tibble |
| ``(`tibble`)`` | Explicit tibble (when we KNOW the return is always a tibble) |
| ``(`NULL`)`` | NULL only |
| ``(`function` or `NULL`)`` | A function or NULL |
| ``(`my_class`)`` | A class-specific type (use the actual class name) |
| ``(`any`)`` | Any type |
| ``(`NULL`, invisibly)`` | For returns, note `invisible()` returns with the type |

### Enumerated values

When a parameter takes one of a fixed set of values, document them with a bullet list:

```r
#' @param method (`character(1)`) The aggregation method. Can be one of:
#'   * `"mean"`: Arithmetic mean.
#'   * `"median"`: Median value.
#'   * `"sum"`: Total sum.
```

## Returns

Use `@returns` (not `@return`). Include a type or types when it's informative:

```r
#' @returns (`tibble`) A summary tibble.
#' @returns (`logical(1)`) `TRUE` if `x` is a valid record.
#' @returns (`tibble` or `list`) Either a tibble or a list, depending on the input.
#' @returns (`NULL`, invisibly) Called for warning side effect.
```

**Structured returns with columns:**

```r
#' @returns (`tibble`) A [tibble::tibble()] with columns:
#'   - `name`: Record name.
#'   - `value`: Numeric value.
#'   - `status`: Status (`"active"` or `"inactive"`).
```

## Exported functions

```r
#' Title in sentence case
#'
#' Description paragraph providing context and details.
#'
#' @param param_name (`TYPE`) Description.
#' @inheritParams .shared-params
#'
#' @returns (`TYPE`) Description of return value.
#' @seealso [related_function()]
#' @export
#'
#' @examples
#' example_code()
```

- Blank `#'` lines separate: title/description, description/params, and `@export`/`@examples`.
- `@seealso` (optional) goes between `@returns` and `@export`.
- `@details` can supplement the description when needed.

## Internal (unexported) functions

Internal helpers (identified by a dot prefix, e.g. `.parse_response()`) use abbreviated documentation. Mark them with `@keywords internal` and omit `@export`:

```r
#' Title in sentence case
#'
#' @param one_off_param (`TYPE`) Description.
#' @inheritParams .shared-params
#' @returns (`TYPE`) What it returns.
#' @keywords internal
```

Description paragraph is optional (only include when usage isn't obvious), fewer blank `#'` lines, and no `@examples`.

## S3 methods and `@rdname` grouping

Use `@rdname` to group related functions under one help page. This applies to:
- **S3 methods we own** (generic defined in this package): generic gets full docs, methods get `@rdname` + `@export`.
- **Related exported functions** (e.g. multiple variants of the same operation): primary function gets full docs, variants get `@rdname` + `@export`.

```r
#' Format a summary object
#'
#' @param x (`any`) The object to format.
#' @param ... Additional arguments passed to methods.
#' @returns (`character(1)`) A formatted summary string.
#' @keywords internal
.format_summary <- function(x, ...) {
  UseMethod(".format_summary")
}

#' @rdname .format_summary
#' @export
.format_summary.data_summary <- function(x, ...) {
  # method implementation
}
```

**S3 methods we don't own** (generic from another package) need standalone documentation:

```r
#' Title describing the method
#'
#' @param x (`TYPE`) Description.
#' @param ... Additional arguments (ignored).
#' @returns (`TYPE`) Description.
#' @exportS3Method pkg::generic
method.class <- function(x, ...) { ... }
```

## Style notes

**Cross-references:** Use square brackets — `[fetch_records()]` (internal), `[tibble::tibble()]` (external), `[topic_name]` (topics).

**Section comment headers** optionally organize code within a file, lowercase with dashes to column 80:

```r
# helpers ----------------------------------------------------------------------
```

Only use such headers in complex files. The need for section comment headers might indicate that the file should be split into multiple files.

**Examples:** Exported functions include `@examples`. Use `@examplesIf interactive()` for network-dependent or slow functions. Use section-style comments (`# Section ---`) to organize longer example blocks. Internal functions do not get examples.
