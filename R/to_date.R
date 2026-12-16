# target class: Date

#' Convert to date
#'
#' Checks whether a vector can be converted to a [base::Date] without losing
#' information, returning it silently if so. Otherwise an informative error
#' message is signaled.
#'
#' By default, character vectors must use the [RFC
#' 3339](https://datatracker.ietf.org/doc/html/rfc3339) `full-date` format
#' (`"YYYY-MM-DD"`); any other shape (such as `"11/13/2018"`) is rejected unless
#' it matches one of the `accepted_datetime_formats`. `POSIXct` and `POSIXlt`
#' values are truncated to their date component, discarding the time-of-day and
#' timezone offset. Numeric and integer values are interpreted according to
#' `treat_number_as`, by default as the number of days since the Unix epoch
#' (`"1970-01-01"`). Seconds and milliseconds since the epoch are converted to
#' the date in the time zone named by `tz` (`"UTC"` by default), rounding down.
#' `POSIXct` values are likewise converted to `tz` before truncating. `tz` is
#' ignored for other types of input, and `treat_number_as` is ignored for non-numeric input.
#'
#' @inheritParams rlang::args_dots_empty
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
#'   .doc_err_null(),
#'   .doc_err_tz('the time zone is needed (for date-time or `treat_number_as = "seconds"` or `"milliseconds"` input)'),
#'   .doc_err_coerce("date", extra = r"---(, including numbers when `treat_number_as = "error"`)---"),
#'   .doc_err_incompatible("date")
#' )
#' ```
#' @family date functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' to_date(as.Date("2024-01-01"))
#' to_date("2024-01-01")
#' to_date(c("2024-01-01", NA))
#' to_date(0L)
#' to_date(1704110400, treat_number_as = "seconds")
#' try(to_date(0, treat_number_as = "error"))
#' to_date(as.POSIXct("2024-01-01 23:00:00", tz = "UTC"))
#' to_date(NULL)
#' try(to_date("11/13/2018"))
#' to_date("11/13/2018", accepted_datetime_formats = "%m/%d/%Y")
#' try(to_date(c("2024-01-01", "not-a-date")))
to_date <- function(
  x,
  ...,
  allow_null = TRUE,
  tz = "UTC",
  treat_number_as = c("days", "seconds", "milliseconds", "error"),
  accepted_datetime_formats = "%Y-%m-%d",
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  check_dots_empty0(..., call = call)
  UseMethod("to_date")
}

#' @export
to_date.Date <- function(x, ...) {
  return(x)
}

#' @export
#' @rdname to_date
to_date.NULL <- function(
  x,
  ...,
  allow_null = TRUE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env()
) {
  .to_null(x, allow_null = allow_null, x_arg = x_arg, call = call)
}

#' @export
#' @rdname to_date
to_date.character <- function(
  x,
  ...,
  accepted_datetime_formats = "%Y-%m-%d",
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  # Each format is shape-checked before parsing so ambiguous input such as
  # "11/13/2018" is rejected rather than silently reinterpreted.
  result <- .try_date_formats(x, accepted_datetime_formats)
  .check_conversion_failures(
    x,
    result$failures,
    x_class,
    .date_type_obj(),
    "invalid or ambiguous date format",
    x_arg,
    call,
    to_arg
  )
  return(.copy_names(result$parsed, x))
}

#' @export
#' @rdname to_date
to_date.factor <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  to_date(
    .as_chr_named(x),
    ...,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname to_date
to_date.POSIXct <- function(x, ..., tz = "UTC", call = caller_env()) {
  # Convert to `tz` first, because as.Date.POSIXct() would otherwise use UTC
  # regardless of the tzone attribute.
  x <- to_dttm(x, tz = tz, call = call)
  return(as.Date(x, tz = attr(x, "tzone")))
}

#' @export
#' @rdname to_date
to_date.POSIXlt <- function(x, ...) {
  return(as.Date(x))
}

#' @export
#' @rdname to_date
to_date.numeric <- function(
  x,
  ...,
  tz = "UTC",
  treat_number_as = c("days", "seconds", "milliseconds", "error"),
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  treat_number_as <- rlang::arg_match(treat_number_as, error_call = call)
  switch(
    treat_number_as,
    days = .days_to_date(x),
    seconds = ,
    milliseconds = .epoch_to_date(
      x,
      tz = tz,
      treat_number_as = treat_number_as,
      x_arg = x_arg,
      to_arg = to_arg,
      call = call,
      x_class = x_class
    ),
    error = .stop_cant_convert(
      from_class = x_class,
      to_class = "date",
      x_arg = x_arg,
      to_arg = to_arg,
      call = call
    )
  )
}

#' Convert days since the Unix epoch to dates
#'
#' @inheritParams .shared-params
#' @returns A [base::Date] vector.
#' @keywords internal
.days_to_date <- function(x) {
  # Same result as as.Date(x, origin = "1970-01-01"), without the round trip
  # through the origin date.
  .Date(unclass(x) + 0)
}

#' Convert seconds or milliseconds since the Unix epoch to dates
#'
#' Goes through [to_dttm()] and then truncates to the UTC date, so calendar
#' details are handled by base R rather than by our own arithmetic.
#'
#' @inheritParams .shared-params
#' @returns A [base::Date] vector.
#' @keywords internal
.epoch_to_date <- function(
  x,
  tz,
  treat_number_as,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  dttm <- to_dttm(
    x,
    tz = tz,
    treat_number_as = treat_number_as,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
  return(to_date(dttm, tz = tz, call = call))
}

#' @export
to_date.list <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  if (.is_empty_list(x)) {
    return(to_date(character()))
  }
  to_date.default(
    x,
    ...,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
to_date.default <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  try_fetch(
    vctrs::vec_cast(x, as.Date("2026-01-01"), x_arg = x_arg, call = call),
    error = function(cnd) {
      .stop_cant_convert(
        from_class = x_class,
        to_class = "date",
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    }
  )
}

#' Convert to length-1 date
#'
#' Checks whether a vector can be converted to a length-1 [base::Date] vector.
#'
#' @inheritParams .shared-params
#' @inheritParams to_date
#'
#' @returns The input as a length-1 [base::Date] vector, or an error condition
#'   with classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_empty(),
#'   .doc_err_null(),
#'   .doc_err_tz('the time zone is needed (for date-time or `treat_number_as = "seconds"` or `"milliseconds"` input)'),
#'   .doc_err_coerce("date", extra = r"---(, including numbers when `treat_number_as = "error"`)---"),
#'   .doc_err_incompatible("date"),
#'   .doc_err_scalar()
#' )
#' ```
#' @family date functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' to_date_scalar("2024-01-01")
#' try(to_date_scalar(c("2024-01-01", "2024-01-02")))
to_date_scalar <- function(
  x,
  ...,
  tz = "UTC",
  treat_number_as = c("days", "seconds", "milliseconds", "error"),
  accepted_datetime_formats = "%Y-%m-%d",
  allow_null = FALSE,
  allow_zero_length = FALSE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  .to_cls_scalar(
    x,
    is_rlang_cls_scalar = .is_scalar_date,
    to_cls_fn = to_date,
    to_cls_args = c(
      list(
        tz = tz,
        treat_number_as = treat_number_as,
        accepted_datetime_formats = accepted_datetime_formats
      ),
      list(...)
    ),
    allow_null = allow_null,
    allow_zero_length = allow_zero_length,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' Test for a length-1 date vector
#'
#' @inheritParams .shared-params-check
#' @returns `TRUE` if `x` is a length-1 [base::Date] vector, else `FALSE`.
#' @keywords internal
.is_scalar_date <- function(x) {
  inherits(x, "Date") && length(x) == 1L
}

#' An empty date object for error messages
#'
#' [object_type()] renders a [base::Date] as `"Date"`, but the date family uses
#' the lowercase `"date"` in its conversion classes and messages. This returns
#' an empty object that renders as `"date"` so error subclasses read
#' `<stbl-error-incompatible_values-date>`.
#'
#' @returns A zero-length object whose [object_type()] is `"date"`.
#' @keywords internal
.date_type_obj <- function() {
  structure(double(), class = "date")
}
