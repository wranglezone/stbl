#' Convert to date with additional checks
#'
#' Compared to [to_date()], `stabilize_date()` checks more details, but is
#' slower. `stabilise_date()` is a synonym of `stabilize_date()`.
#'
#' @inheritParams .shared-params
#'
#' @returns The input as a [base::Date] vector, or an error condition with
#'   classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_allowed_names(),
#'   .doc_err_allowed_values(),
#'   .doc_err_na(),
#'   .doc_err_named(),
#'   .doc_err_null(),
#'   .doc_err_tz('the time zone is needed (for date-time or `treat_number_as = "seconds"` or `"milliseconds"` input)'),
#'   .doc_err_coerce("date", extra = r"---(, including numbers when `treat_number_as = "error"`)---"),
#'   .doc_err_unique(),
#'   .doc_err_incompatible("date"),
#'   .doc_err_range(),
#'   .doc_err_size(),
#'   .doc_err_named_fn()
#' )
#' ```
#' @family date functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' stabilize_date(as.Date("2024-01-01"))
#' stabilize_date("2024-01-01")
#' stabilize_date(NULL)
#' try(stabilize_date(NULL, allow_null = FALSE))
#' try(stabilize_date(c(as.Date("2024-01-01"), NA), allow_na = FALSE))
#' stabilize_date(
#'   "11/13/2018",
#'    accepted_datetime_formats = locale_datetime_formats("en_US.UTF-8")
#' )
#' try(stabilize_date("2024-01-01", min_value = "2024-06-01"))
#' try(stabilize_date("2024-12-01", max_value = "2024-06-01"))
#' try(stabilize_date(
#'   c("2024-01-01", "2024-01-02"),
#'   allowed_values = "2024-01-01"
#' ))
stabilize_date <- function(
  x,
  ...,
  tz = "UTC",
  treat_number_as = c("days", "seconds", "milliseconds", "error"),
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  min_value = NULL,
  max_value = NULL,
  allowed_values = NULL,
  accepted_datetime_formats = locale_datetime_formats(),
  x_arg = caller_arg(x),
  call = caller_env(),
  x_class = object_type(x)
) {
  .stabilize_cls(
    x,
    to_cls_fn = to_date,
    to_cls_args = list(
      tz = tz,
      treat_number_as = treat_number_as,
      accepted_datetime_formats = accepted_datetime_formats
    ),
    check_cls_value_fn = .check_value_date,
    check_cls_value_fn_args = list(
      min_value = min_value,
      max_value = max_value,
      allowed_values = allowed_values
    ),
    allow_null = allow_null,
    allow_na = allow_na,
    named = named,
    min_size = min_size,
    max_size = max_size,
    unique = unique,
    x_arg = x_arg,
    call = call,
    x_class = x_class,
    ...
  )
}

#' @export
#' @rdname stabilize_date
stabilise_date <- stabilize_date

#' Convert to length-1 date with additional checks
#'
#' Checks whether a vector can be converted to a length-1 [base::Date] vector.
#' `stabilize_date_scalar()` is optimized to check for length-1 date vectors
#' (compared to [stabilize_date()] with `max_size = 1`). `stabilise_date_scalar`
#' is a synonym of `stabilize_date_scalar()`.
#'
#' @inheritParams .shared-params
#'
#' @returns The input as a length-1 [base::Date] vector, or an error condition
#'   with classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_allowed_names(),
#'   .doc_err_allowed_values(scalar = TRUE),
#'   .doc_err_empty(),
#'   .doc_err_na(),
#'   .doc_err_named(),
#'   .doc_err_null(),
#'   .doc_err_tz('the time zone is needed (for date-time or `treat_number_as = "seconds"` or `"milliseconds"` input)'),
#'   .doc_err_coerce("date", extra = r"---(, including numbers when `treat_number_as = "error"`)---"),
#'   .doc_err_incompatible("date"),
#'   .doc_err_scalar(),
#'   .doc_err_range(),
#'   .doc_err_named_fn()
#' )
#' ```
#' @family date functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' stabilize_date_scalar(as.Date("2024-01-01"))
#' stabilize_date_scalar("2024-01-01")
#' try(stabilize_date_scalar(c("2024-01-01", "2024-01-02")))
#' try(stabilize_date_scalar(NULL))
#' stabilize_date_scalar(NULL, allow_null = TRUE)
stabilize_date_scalar <- function(
  x,
  ...,
  tz = "UTC",
  treat_number_as = c("days", "seconds", "milliseconds", "error"),
  allow_null = FALSE,
  allow_zero_length = FALSE,
  allow_na = TRUE,
  named = NULL,
  min_value = NULL,
  max_value = NULL,
  allowed_values = NULL,
  accepted_datetime_formats = locale_datetime_formats(),
  x_arg = caller_arg(x),
  call = caller_env(),
  x_class = object_type(x)
) {
  .stabilize_cls_scalar(
    x,
    to_cls_scalar_fn = to_date_scalar,
    to_cls_scalar_args = list(
      tz = tz,
      treat_number_as = treat_number_as,
      accepted_datetime_formats = accepted_datetime_formats
    ),
    check_cls_value_fn = .check_value_date,
    check_cls_value_fn_args = list(
      min_value = min_value,
      max_value = max_value,
      allowed_values = allowed_values
    ),
    allow_null = allow_null,
    allow_zero_length = allow_zero_length,
    allow_na = allow_na,
    named = named,
    x_arg = x_arg,
    call = call,
    x_class = x_class,
    ...
  )
}

#' @export
#' @rdname stabilize_date_scalar
stabilise_date_scalar <- stabilize_date_scalar

#' Check date values against min, max, and allowed values
#'
#' @inheritParams .shared-params
#' @returns `NULL`, invisibly, if `x` passes all checks.
#' @keywords internal
.check_value_date <- function(
  x,
  min_value,
  max_value,
  allowed_values = NULL,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  min_value <- to_date_scalar(min_value, allow_null = TRUE, call = call)
  max_value <- to_date_scalar(max_value, allow_null = TRUE, call = call)

  .check_range(
    x,
    min_value = min_value,
    max_value = max_value,
    format_value = as.character,
    x_arg = x_arg,
    call = call
  )
  allowed_values <- to_date(
    allowed_values,
    allow_null = TRUE,
    call = call
  )
  .check_allowed_values(
    x,
    allowed_values = allowed_values,
    x_arg = x_arg,
    call = call
  )
  invisible(NULL)
}

#' Convert a strptime()-style format string to a shape-checking regex
#'
#' Used to verify that a character vector's *shape* matches a candidate format
#' before handing it to [as.Date()], since that function silently ignores
#' unmatched trailing characters rather than failing.
#'
#' @param fmt (`character(1)`) A `strptime()`-style format string built from
#'   `%Y`, `%m`, `%d`, `%H`, `%M`, and `%S` specifiers and literal separators.
#' @returns A `character(1)` regular expression, anchored with `^` and `$`, that
#'   matches strings shaped like `fmt`.
#' @keywords internal
.format_to_regex <- function(fmt) {
  pattern <- gsub("%Y", "\\d{4}", fmt, fixed = TRUE)
  # Each specifier is substituted separately with fixed = TRUE; a single gsub()
  # with a specifier-matching regex would need the replacement to go through
  # non-fixed backslash processing, which mangles "\\d".
  for (specifier in c("%m", "%d", "%H", "%M", "%S")) {
    pattern <- gsub(specifier, "\\d{2}", pattern, fixed = TRUE)
  }
  paste0("^", pattern, "$")
}

#' Try candidate date formats against a character vector
#'
#' Tries each format in `formats`, in order, and returns the first one that
#' parses every non-`NA` element of `x` without failure. If none succeed for
#' every element, returns the result of the first format tried, so that error
#' messages describe a concrete (if incomplete) failure rather than an arbitrary
#' one.
#'
#' @param x `(character)` The vector to parse.
#' @param formats `(character)` Candidate `strptime()`-style format strings,
#'   tried in order.
#' @returns A list with `parsed` (a [base::Date] vector) and `failures` (a
#'   logical vector, the same length as `x`, `TRUE` where an element could not
#'   be parsed with the chosen format).
#' @keywords internal
.try_date_formats <- function(x, formats) {
  res <- .Call(stbl_chr_to_date, x, formats)
  if (is.null(res)) {
    # The formats use something the C parser doesn't handle (for example %y or
    # %b, or a format without %Y, %m, and %d).
    return(.try_date_formats_r(x, formats))
  }
  list(parsed = .Date(res[["result"]]), failures = !res[["valid"]])
}

#' Try candidate date formats against a character vector, in base R
#'
#' The general (slower) implementation of [.try_date_formats()], used for
#' formats that the C parser doesn't support.
#'
#' @inheritParams .try_date_formats
#' @returns A list with `parsed` and `failures`, as for [.try_date_formats()].
#' @keywords internal
.try_date_formats_r <- function(x, formats) {
  not_na <- !is.na(x)
  first <- NULL
  for (fmt in formats) {
    regex <- .format_to_regex(fmt)
    well_shaped <- grepl(regex, x)
    parsed <- as.Date(x, format = fmt)
    failures <- not_na & (!well_shaped | is.na(parsed))
    result <- list(parsed = parsed, failures = failures)
    if (is.null(first)) {
      first <- result
    }
    if (!any(failures)) {
      return(result)
    }
  }
  first
}
