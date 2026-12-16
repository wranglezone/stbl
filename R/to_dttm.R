# target class: POSIXct

#' Convert to date-time
#'
#' Checks whether a vector can be converted to a [base::POSIXct] without losing
#' information, returning it silently if so. Otherwise an informative error
#' message is signaled. `to_datetime()` is a synonym of `to_dttm()`.
#'
#' Character vectors must use the [RFC
#' 3339](https://datatracker.ietf.org/doc/html/rfc3339) `date-time` format
#' (`"YYYY-MM-DDTHH:MM:SS"`, optionally followed by fractional seconds and
#' either `"Z"` or a numeric offset such as `"+05:00"`); any other shape is
#' rejected unless `accepted_datetime_formats` is supplied (see below). A space
#' may be used instead of `"T"` to separate the date and time. All values are
#' normalized to the time zone named by `tz` (`"UTC"` by default); the
#' underlying instant in time is preserved, only its display time zone changes.
#'
#' Numeric and integer values are interpreted according to `treat_number_as`, by
#' default as the number of seconds since the Unix epoch (`"1970-01-01 00:00:00
#' UTC"`). Milliseconds are converted to seconds by dividing by 1000, which
#' preserves whole milliseconds for realistic dates. Doubles can't represent
#' whole milliseconds beyond roughly the year 287,000, so values that large have
#' already lost precision before conversion. Note that [format()] truncates
#' rather than rounds fractional seconds, so a value such as `12:00:00.1228` may
#' display as `12:00:00.122`; the stored value is not affected.
#' With `treat_number_as = "days"`, numbers are days since the epoch, giving
#' midnight UTC. `treat_number_as` is ignored for other types of input.
#'
#' If `accepted_datetime_formats` is not `NULL`, character vectors are tried
#' against each `strptime()`-style format in turn (with an optional trailing
#' `"Z"` or numeric UTC offset), and the first format that parses every non-`NA`
#' element is used. Values without an offset are interpreted as wall-clock time
#' in `tz`.
#'
#' [base::Date] values are treated as midnight UTC on that date.
#'
#' @inheritParams rlang::args_dots_empty
#' @inheritParams .shared-params
#'
#' @returns The input as a [base::POSIXct] vector, or an error condition with
#'   classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_null(),
#'   .doc_err_tz(),
#'   .doc_err_coerce("datetime", extra = r"---(, including numbers when `treat_number_as = "error"`)---"),
#'   .doc_err_incompatible("datetime")
#' )
#' ```
#' @family datetime functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' to_dttm(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
#' to_dttm("2024-01-01T12:00:00Z")
#' to_dttm("2024-01-01T12:00:00-05:00")
#' to_dttm(c("2024-01-01T12:00:00Z", NA))
#' to_dttm(0L)
#' to_dttm(1704110400000, treat_number_as = "milliseconds")
#' try(to_dttm(0, treat_number_as = "error"))
#' to_dttm(as.Date("2024-01-01"))
#' to_dttm(NULL)
#' try(to_dttm("2024-01-01 12:00:00"))
#' to_dttm("11/13/2018 12:00:00", accepted_datetime_formats = "%m/%d/%Y %H:%M:%S")
#' try(to_dttm(c("2024-01-01T12:00:00Z", "not-a-datetime")))
to_dttm <- function(
  x,
  ...,
  allow_null = TRUE,
  tz = "UTC",
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  accepted_datetime_formats = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  check_dots_empty0(..., call = call)
  UseMethod("to_dttm")
}

#' @export
#' @rdname to_dttm
to_datetime <- to_dttm

#' @export
#' @rdname to_dttm
to_dttm.POSIXct <- function(x, ..., tz = "UTC", call = caller_env()) {
  tz <- .check_tz(tz, call = call)
  attr(x, "tzone") <- tz
  return(x)
}

#' @export
#' @rdname to_dttm
to_dttm.NULL <- function(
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
#' @rdname to_dttm
to_dttm.character <- function(
  x,
  ...,
  tz = "UTC",
  accepted_datetime_formats = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  tz <- .check_tz(tz, call = call)
  if (!is.null(accepted_datetime_formats)) {
    return(.to_dttm_formats(
      x,
      accepted_datetime_formats = accepted_datetime_formats,
      tz = tz,
      x_arg = x_arg,
      to_arg = to_arg,
      call = call,
      x_class = x_class
    ))
  }
  res <- .Call(stbl_chr_to_dttm, x, NULL)
  .check_conversion_failures(
    x,
    !res[["valid"]],
    x_class,
    .datetime_type_obj(),
    "invalid or ambiguous date-time format",
    x_arg,
    call,
    to_arg
  )
  parsed <- .POSIXct(res[["result"]], tz = tz)
  return(.copy_names(parsed, x))
}

#' Convert character to date-time using `accepted_datetime_formats`
#'
#' @inheritParams .shared-params
#' @param tz `(character(1))` A validated time zone.
#' @returns A [base::POSIXct] vector in `tz`.
#' @keywords internal
.to_dttm_formats <- function(
  x,
  accepted_datetime_formats,
  tz,
  x_arg,
  to_arg,
  call,
  x_class
) {
  result <- .try_dttm_formats(x, accepted_datetime_formats, tz = tz)
  .check_conversion_failures(
    x,
    result$failures,
    x_class,
    .datetime_type_obj(),
    "invalid or ambiguous date-time format",
    x_arg,
    call,
    to_arg
  )
  attr(result$parsed, "tzone") <- tz
  return(.copy_names(result$parsed, x))
}

#' Convert an RFC 3339 time-offset to a number of seconds
#'
#' @param x `(character)` Time-offset strings, each either `"Z"`/`"z"` or a
#'   numeric offset such as `"+05:00"` or `"-05:30"`.
#' @returns A numeric vector of offsets from UTC, in seconds. Local time minus
#'   the offset gives the UTC instant.
#' @keywords internal
.parse_dttm_offset <- function(x) {
  is_zulu <- x %in% c("Z", "z")
  sign <- ifelse(startsWith(x, "-"), -1, 1)
  hours <- as.integer(substr(x, 2, 3))
  minutes <- as.integer(substr(x, 5, 6))
  offset_seconds <- sign * (hours * 3600 + minutes * 60)
  offset_seconds[is_zulu] <- 0
  return(offset_seconds)
}

#' @export
#' @rdname to_dttm
to_dttm.factor <- function(
  x,
  ...,
  tz = "UTC",
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  to_dttm(
    .as_chr_named(x),
    ...,
    tz = tz,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname to_dttm
to_dttm.POSIXlt <- function(x, ..., tz = "UTC", call = caller_env()) {
  tz <- .check_tz(tz, call = call)
  return(as.POSIXct(x, tz = tz))
}

#' @export
#' @rdname to_dttm
to_dttm.Date <- function(x, ..., tz = "UTC", call = caller_env()) {
  tz <- .check_tz(tz, call = call)
  # A Date has no time-of-day; treat it as midnight UTC on that date, then
  # display in the requested time zone (matching as.POSIXct.Date()).
  return(as.POSIXct(x, tz = tz))
}

#' @export
#' @rdname to_dttm
to_dttm.numeric <- function(
  x,
  ...,
  tz = "UTC",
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
      to_class = "datetime",
      x_arg = x_arg,
      to_arg = to_arg,
      call = call
    )
  }
  tz <- .check_tz(tz, call = call)
  if (treat_number_as == "days") {
    return(to_dttm(
      to_date(
        x,
        tz = tz,
        treat_number_as = "days",
        x_arg = x_arg,
        to_arg = to_arg,
        call = call,
        x_class = x_class
      ),
      tz = tz,
      call = call
    ))
  }
  if (treat_number_as == "milliseconds") {
    x <- x / 1000
  }
  # Same result as as.POSIXct(x, origin = "1970-01-01", tz = tz), without the
  # round trip through the origin date-time.
  return(.POSIXct(unclass(x) + 0, tz = tz))
}

#' @export
to_dttm.list <- function(
  x,
  ...,
  tz = "UTC",
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  if (.is_empty_list(x)) {
    return(to_dttm(character(), tz = tz, call = call))
  }
  to_dttm.default(
    x,
    ...,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
to_dttm.default <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  try_fetch(
    vctrs::vec_cast(x, .datetime_type_obj(), x_arg = x_arg, call = call),
    error = function(cnd) {
      .stop_cant_convert(
        from_class = x_class,
        to_class = "datetime",
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    }
  )
}

#' Convert to length-1 date-time
#'
#' Checks whether a vector can be converted to a length-1 [base::POSIXct]
#' vector. `to_datetime_scalar()` is a synonym of `to_dttm_scalar()`.
#'
#' @inheritParams .shared-params
#' @inheritParams to_dttm
#'
#' @returns The input as a length-1 [base::POSIXct] vector, or an error
#'   condition with classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_empty(),
#'   .doc_err_null(),
#'   .doc_err_tz(),
#'   .doc_err_coerce("datetime", extra = r"---(, including numbers when `treat_number_as = "error"`)---"),
#'   .doc_err_incompatible("datetime"),
#'   .doc_err_scalar()
#' )
#' ```
#' @family datetime functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' to_dttm_scalar("2024-01-01T12:00:00Z")
#' try(to_dttm_scalar(c(
#'   "2024-01-01T12:00:00Z",
#'   "2024-01-02T12:00:00Z"
#' )))
to_dttm_scalar <- function(
  x,
  ...,
  tz = "UTC",
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  accepted_datetime_formats = NULL,
  allow_null = FALSE,
  allow_zero_length = FALSE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  .to_cls_scalar(
    x,
    is_rlang_cls_scalar = .fast_false,
    to_cls_fn = to_dttm,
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

#' @export
#' @rdname to_dttm_scalar
to_datetime_scalar <- to_dttm_scalar

#' An empty date-time object for error messages
#'
#' [object_type()] renders a [base::POSIXct] as `"POSIXct"`, but the datetime
#' family uses `"datetime"` in its conversion classes and messages, to match the
#' `to_dttm()`/`stabilize_dttm()` function names. This returns an empty object
#' that renders as `"datetime"` so error subclasses read
#' `<stbl-error-incompatible_values-datetime>`.
#'
#' @returns A zero-length object whose [object_type()] is `"datetime"`.
#' @keywords internal
.datetime_type_obj <- function() {
  structure(double(), class = "datetime")
}

#' Try candidate date-time formats against a character vector
#'
#' Like [.try_date_formats()], but for date-time strings, with an optional
#' trailing UTC offset (`"Z"` or a numeric offset such as `"+05:00"`). Elements
#' with an offset are converted using that offset; elements without one are
#' treated as wall-clock time in `tz`.
#'
#' @inheritParams .try_date_formats
#' @param tz `(character(1))` The time zone to assume for date-times with no
#'   explicit offset, and to attach to the result.
#' @returns A list with `parsed` (a [base::POSIXct] vector, in `tz`) and
#'   `failures` (a logical vector, the same length as `x`).
#' @keywords internal
.try_dttm_formats <- function(x, formats, tz) {
  res <- .Call(stbl_chr_to_dttm, x, formats)
  if (is.null(res)) {
    # The formats use something the C parser doesn't handle (for example %y or
    # %b, or the same specifier twice).
    return(.try_dttm_formats_r(x, formats, tz))
  }
  parsed <- res[["result"]]
  failures <- !res[["valid"]]
  local <- res[["local"]]
  if (any(local)) {
    parsed[local] <- .wall_clock_to_instant(parsed[local], tz)
    failures <- failures | (local & is.na(parsed))
  }
  list(parsed = .POSIXct(parsed, tz = tz), failures = failures)
}

#' Reinterpret wall-clock readings as local time in a time zone
#'
#' @param secs `(numeric)` Seconds since the epoch, where each value is the
#'   wall-clock reading (date and time of day) to interpret as if it were in
#'   UTC.
#' @param tz `(character(1))` A validated time zone.
#' @returns A numeric vector of seconds since the epoch for the same
#'   wall-clock readings in `tz`; `NA` for readings that don't exist in `tz`.
#' @keywords internal
.wall_clock_to_instant <- function(secs, tz) {
  if (tz %in% c("UTC", "GMT", "Etc/UTC", "Etc/GMT")) {
    return(secs)
  }
  fields <- as.POSIXlt(.POSIXct(secs, tz = "UTC"))
  # Let the time zone decide whether daylight saving time applies.
  fields$isdst <- -1L
  instant <- as.numeric(as.POSIXct(fields, tz = tz))
  # Platforms differ: some return NA for a reading in a DST gap, others shift it
  # to a nearby valid instant. Reading the instant back in `tz` and comparing
  # with the input catches both.
  back <- as.POSIXlt(.POSIXct(instant, tz = tz))
  round_trip <- as.numeric(
    ISOdatetime(
      back$year + 1900L,
      back$mon + 1L,
      back$mday,
      back$hour,
      back$min,
      floor(back$sec),
      tz = "UTC"
    )
  )
  instant[!is.na(instant) & round_trip != floor(secs)] <- NA_real_
  instant
}

#' Try candidate date-time formats against a character vector, in base R
#'
#' The general (slower) implementation of [.try_dttm_formats()], used for
#' formats that the C parser doesn't support. Shapes are checked with
#' [.format_to_regex()] and values are parsed by [as.POSIXct()], so any
#' `strptime()` specifier works. As in the C parser, a format with no date
#' specifiers reads as 1970-01-01.
#'
#' @inheritParams .try_dttm_formats
#' @returns A list with `parsed` and `failures`, as for [.try_dttm_formats()].
#' @keywords internal
.try_dttm_formats_r <- function(x, formats, tz) {
  not_na <- !is.na(x)
  offset_regex <- "(?:Z|z|[+-]\\d{2}:\\d{2})"
  first <- NULL
  for (fmt in formats) {
    # A format with its own %z already carries the offset.
    has_own_offset <- grepl("%z", fmt, fixed = TRUE)
    plain <- grepl(.format_to_regex(fmt), x, perl = TRUE)
    with_offset <- rep(FALSE, length(x))
    if (!has_own_offset) {
      with_offset <- !plain &
        grepl(.format_to_regex(fmt, suffix = offset_regex), x, perl = TRUE)
    }
    well_shaped <- plain | with_offset
    offset_chr <- rep("", length(x))
    offset_chr[with_offset] <- sub(
      ".*(Z|z|[+-]\\d{2}:\\d{2})$",
      "\\1",
      x[with_offset]
    )
    body <- x
    body[with_offset] <- substr(
      x[with_offset],
      1L,
      nchar(x[with_offset]) - nchar(offset_chr[with_offset])
    )
    # Base R fills an unspecified date with today's; use the epoch date instead
    # so results are reproducible and match the C parser.
    parse_fmt <- fmt
    if (!grepl("%[YyCmdejbBhFDUWVuaA]", fmt)) {
      body <- paste("1970-01-01", body)
      parse_fmt <- paste("%Y-%m-%d", fmt)
    }
    naive <- rep(NA_real_, length(x))
    to_parse <- not_na & well_shaped
    if (any(to_parse)) {
      naive[to_parse] <- as.numeric(as.POSIXct(
        body[to_parse],
        format = parse_fmt,
        tz = "UTC"
      ))
    }
    has_offset <- offset_chr != ""
    parsed <- naive
    parsed[has_offset] <- naive[has_offset] -
      .parse_dttm_offset(offset_chr[has_offset])
    # Without an offset, the reading is wall-clock time in `tz`. A format with
    # %z was already converted to an instant by base R.
    local <- !has_offset & !is.na(naive) & !has_own_offset
    if (any(local)) {
      parsed[local] <- .wall_clock_to_instant(parsed[local], tz)
    }
    failures <- not_na & (!well_shaped | is.na(parsed))
    result <- list(parsed = .POSIXct(parsed, tz = tz), failures = failures)
    if (is.null(first)) {
      first <- result
    }
    if (!any(failures)) {
      return(result)
    }
  }
  first
}
