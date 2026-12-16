# target class: Period

#' Convert to a duration
#'
#' Checks whether a vector can be converted to a [lubridate::Period-class]
#' without losing information, returning it silently if so. Otherwise an
#' informative error message is signaled.
#'
#' `Period` is chosen as the target class because it preserves the calendar
#' components (years, months, days, hours, minutes, seconds) of an [RFC
#' 3339](https://datatracker.ietf.org/doc/html/rfc3339) / [ISO
#' 8601](https://en.wikipedia.org/wiki/ISO_8601) duration string separately,
#' rather than collapsing them into a single number of seconds. That fidelity
#' comes at a cost: years and months have no fixed length, so comparisons
#' (`min_value`, `max_value`, `allowed_values` in [stabilize_dur()]) use
#' lubridate's approximate, nominal lengths (a 365.25-day year, a 30.4375-day
#' month) and may not reflect the actual elapsed time implied by a specific
#' calendar date.
#'
#' Character vectors must use the [RFC
#' 3339](https://datatracker.ietf.org/doc/html/rfc3339) `duration` format: `"P"`
#' followed by an optional number of years (`Y`), months (`M`), and days (`D`),
#' then an optional `"T"`-prefixed block of hours (`H`), minutes (`M`), and
#' seconds (`S`) (for example `"P3Y6M4DT12H30M5S"`, `"P23DT23H"`, or `"PT1M"`);
#' or a stand-alone week form (`"P4W"`). The date/time form and the week form
#' cannot be mixed, fractional components are not permitted, and `"P"` or `"PT"`
#' alone (with no components) are not valid durations. [base::difftime] values
#' (including [hms::hms()]) are converted directly, preserving their unit.
#' Numeric and integer values are interpreted according to `treat_number_as`, by
#' default as a (fractional) number of seconds. Seconds and milliseconds are
#' broken into day/hour/minute/second components, with no year or month
#' component, since a number of seconds cannot unambiguously imply a calendar
#' length. Days go into the day component, with any fractional part broken into
#' hours, minutes, and seconds (so `0.5` days is 12 hours). `treat_number_as` is
#' ignored for non-numeric input.
#'
#' `to_dur()` requires the \pkg{lubridate} package.
#'
#' @param treat_number_as (`character(1)`) How to interpret numeric input:
#'   `"seconds"` or `"milliseconds"` as a length of time, `"days"` as a number
#'   of days, or `"error"` to reject numbers. Ignored for non-numeric input.
#' @inheritParams rlang::args_dots_empty
#' @inheritParams .shared-params
#'
#' @returns The input as a [lubridate::Period-class] vector, or an error
#'   condition with classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_null(),
#'   .doc_err(c("coerce", "duration"), r"---(when `x` cannot be converted to a duration, including numbers when `treat_number_as = "error"`.)---"),
#'   .doc_err_incompatible("duration", "a duration")
#' )
#' ```
#' @family duration functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' to_dur(lubridate::period(year = 1, month = 2, day = 3))
#' to_dur("P3Y6M4DT12H30M5S")
#' to_dur("PT1M")
#' to_dur("P4W")
#' to_dur(c("P1D", NA))
#' to_dur(3661)
#' to_dur(86400000, treat_number_as = "milliseconds")
#' to_dur(1.5, treat_number_as = "days")
#' try(to_dur(3661, treat_number_as = "error"))
#' to_dur(as.difftime(90, units = "mins"))
#' to_dur(NULL)
#' try(to_dur("P"))
#' try(to_dur(c("P1D", "not-a-duration")))
to_dur <- function(
  x,
  ...,
  allow_null = TRUE,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  check_dots_empty0(..., call = call)
  UseMethod("to_dur")
}

#' @export
#' @rdname to_dur
to_duration <- to_dur

#' @export
#' @rdname to_dur
to_dur.NULL <- function(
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
#' @rdname to_dur
to_dur.Period <- function(x, ...) {
  return(x)
}

#' @export
#' @rdname to_dur
to_dur.character <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  rlang::check_installed(
    "lubridate",
    reason = "to parse character duration values"
  )
  # RFC 3339 duration grammar: an optional Y/M/D date part followed by an
  # optional "T"-prefixed H/M/S time part, or a stand-alone week form; the two
  # forms cannot be mixed, and (unlike full ISO 8601) fractional components are
  # not permitted.
  res <- .Call(stbl_chr_to_dur, x)
  parts <- res[["result"]]
  failures <- !res[["valid"]]

  .check_conversion_failures(
    x,
    failures,
    x_class,
    .duration_type_obj(),
    "invalid or ambiguous duration format",
    x_arg,
    call,
    to_arg
  )

  .copy_names(
    .new_period_vec(
      year = parts[[1]],
      month = parts[[2]],
      day = parts[[3]],
      hour = parts[[4]],
      minute = parts[[5]],
      second = parts[[6]]
    ),
    x
  )
}

#' @export
#' @rdname to_dur
to_dur.factor <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  to_dur(
    .as_chr_named(x),
    ...,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname to_dur
to_dur.difftime <- function(x, ..., call = caller_env()) {
  rlang::check_installed(
    "lubridate",
    reason = "to convert difftime values to a duration"
  )
  # lubridate::as.period() on a difftime also converts to seconds and then
  # breaks them into days, hours, minutes, and seconds (so 2 weeks is "14d 0H
  # 0M 0S"), which is exactly what .seconds_to_period() does.
  return(.copy_names(.seconds_to_period(as.numeric(x, units = "secs")), x))
}

#' @export
#' @rdname to_dur
to_dur.numeric <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  treat_number_as <- rlang::arg_match(treat_number_as, error_call = call)
  if (treat_number_as == "error") {
    .stop_cant_convert(
      from_class = x_class,
      to_class = "duration",
      x_arg = x_arg,
      to_arg = to_arg,
      call = call
    )
  }
  rlang::check_installed(
    "lubridate",
    reason = "to convert numeric values to a duration"
  )
  result <- switch(
    treat_number_as,
    seconds = .seconds_to_period(x),
    milliseconds = .seconds_to_period(x / 1000),
    days = .days_to_dur(x)
  )
  .copy_names(result, x)
}

#' Convert seconds to durations
#'
#' A vectorized equivalent of [lubridate::seconds_to_period()] that builds the
#' result directly, which is much faster than lubridate's slot-by-slot approach.
#' Seconds are broken into days, hours, minutes, and seconds (never months or
#' years), and the sign applies to every component.
#'
#' @param x `(numeric)` Seconds.
#' @returns A [lubridate::Period-class] vector.
#' @keywords internal
.seconds_to_period <- function(x) {
  span <- as.double(x)
  remainder <- abs(span)
  day <- remainder %/% 86400
  remainder <- remainder %% 86400
  hour <- remainder %/% 3600
  remainder <- remainder %% 3600
  minute <- remainder %/% 60
  second <- remainder %% 60
  direction <- sign(span)
  # Multiplying every component (including the always-zero year and month) by
  # the sign propagates NA and NaN the same way lubridate does.
  .new_period_vec(
    year = 0 * direction,
    month = 0 * direction,
    day = day * direction,
    hour = hour * direction,
    minute = minute * direction,
    second = second * direction
  )
}

#' Convert days to durations
#'
#' Whole days go into the day component. Lubridate breaks any fractional day
#' into hours, minutes, and seconds, so `0.5` days is 12 hours.
#'
#' @param x `(numeric)` Days.
#' @returns A [lubridate::Period-class] vector.
#' @keywords internal
.days_to_dur <- function(x) {
  whole_days <- trunc(x)
  remainder <- .seconds_to_period((x - whole_days) * 86400)
  .new_period_vec(
    year = 0,
    month = 0,
    day = whole_days,
    hour = remainder@hour,
    minute = remainder@minute,
    second = remainder@.Data
  )
}

#' @export
to_dur.list <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  if (.is_empty_list(x)) {
    return(to_dur(character()))
  }
  to_dur.default(
    x,
    ...,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
to_dur.default <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  try_fetch(
    vctrs::vec_cast(x, .duration_type_obj(), x_arg = x_arg, call = call),
    error = function(cnd) {
      .stop_cant_convert(
        from_class = x_class,
        to_class = "duration",
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    }
  )
}

#' Build a vector of [lubridate::Period-class] from component vectors
#'
#' `lubridate::period()` pairs a `num` vector elementwise against `units`,
#' rather than building one period per row, so it can't build a vector of
#' independent periods from parallel component vectors. This constructs the
#' `Period` object directly instead, which is vectorized over its slots.
#'
#' @param year,month,day,hour,minute,second `(numeric)` Parallel vectors of
#'   period components, the same length.
#' @returns A [lubridate::Period-class] vector the same length as the inputs.
#' @keywords internal
.new_period_vec <- function(year, month, day, hour, minute, second) {
  methods::new(
    "Period",
    .Data = as.numeric(second),
    year = as.numeric(year),
    month = as.numeric(month),
    day = as.numeric(day),
    hour = as.numeric(hour),
    minute = as.numeric(minute)
  )
}

#' Convert to length-1 duration
#'
#' Checks whether a vector can be converted to a length-1
#' [lubridate::Period-class] vector.
#'
#' @inheritParams to_dur
#' @inheritParams .shared-params
#'
#' @returns The input as a length-1 [lubridate::Period-class] vector, or an
#'   error condition with classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_empty(),
#'   .doc_err_null(),
#'   .doc_err(c("coerce", "duration"), r"---(when `x` cannot be converted to a duration, including numbers when `treat_number_as = "error"`.)---"),
#'   .doc_err_incompatible("duration", "a duration"),
#'   .doc_err_scalar()
#' )
#' ```
#' @family duration functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' to_dur_scalar("P1D")
#' try(to_dur_scalar(c("P1D", "P2D")))
to_dur_scalar <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  allow_null = FALSE,
  allow_zero_length = FALSE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  .to_cls_scalar(
    x,
    is_rlang_cls_scalar = .is_scalar_dur,
    to_cls_fn = to_dur,
    to_cls_args = c(list(treat_number_as = treat_number_as), list(...)),
    allow_null = allow_null,
    allow_zero_length = allow_zero_length,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' Test for a length-1 duration vector
#'
#' @inheritParams .shared-params-check
#' @returns `TRUE` if `x` is a length-1 [lubridate::Period-class] vector, else
#'   `FALSE`.
#' @keywords internal
.is_scalar_dur <- function(x) {
  inherits(x, "Period") && length(x) == 1L
}

#' An empty duration object for error messages
#'
#' [object_type()] renders a [lubridate::Period-class] as `"Period"`, but the
#' duration family uses `"duration"` in its conversion classes and messages, to
#' match the `to_dur()`/`stabilize_dur()` function names. This returns an empty
#' object that renders as `"duration"` so error subclasses read
#' `<stbl-error-incompatible_values-duration>`.
#'
#' @returns A zero-length object whose [object_type()] is `"duration"`.
#' @keywords internal
.duration_type_obj <- function() {
  structure(double(), class = "duration")
}
