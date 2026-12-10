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
  tz = "UTC",
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  accepted_datetime_formats = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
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

#' Convert a strptime()-style format string to a field-capturing regex
#'
#' Unlike [.format_to_regex()], this keeps track of which calendar field each
#' capture group corresponds to, so the captured digits can be reassembled
#' regardless of the order in which the format places them (for example
#' `"%m/%d/%Y"` vs. `"%Y-%m-%d"`).
#'
#' @inheritParams .format_to_regex
#' @returns A list with:
#'   - `regex`: the unanchored regex body (not yet wrapped in `^`/`$`).
#'   - `fields`: a character vector naming the calendar field (one of `"Y"`,
#'   `"m"`, `"d"`, `"H"`, `"M"`, or `"S"`) captured by each group, in the order
#'   the groups appear in `regex`.
#' @keywords internal
.format_to_capture_regex <- function(fmt) {
  tokens <- regmatches(fmt, gregexpr("%[YmdHMS]|[^%]+", fmt))[[1]]
  group_patterns <- c(
    Y = "(\\d{4})",
    m = "(\\d{2})",
    d = "(\\d{2})",
    H = "(\\d{2})",
    M = "(\\d{2})",
    S = "(\\d{2})"
  )
  is_specifier <- grepl("^%[YmdHMS]$", tokens)
  fields <- substr(tokens[is_specifier], 2, 2)
  regex_parts <- tokens
  regex_parts[is_specifier] <- group_patterns[fields]
  list(regex = paste(regex_parts, collapse = ""), fields = fields)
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
  as.numeric(as.POSIXct(fields, tz = tz))
}

#' Try candidate date-time formats against a character vector, in base R
#'
#' The general (slower) implementation of [.try_dttm_formats()], used for
#' formats that the C parser doesn't support.
#'
#' @inheritParams .try_dttm_formats
#' @returns A list with `parsed` and `failures`, as for [.try_dttm_formats()].
#' @keywords internal
.try_dttm_formats_r <- function(x, formats, tz) {
  not_na <- !is.na(x)
  offset_group <- "(Z|z|[+-]\\d{2}:\\d{2})?"
  first <- NULL
  for (fmt in formats) {
    parts <- .format_to_capture_regex(fmt)
    pattern <- paste0("^", parts$regex, offset_group, "$")
    matches <- regmatches(x, regexec(pattern, x))
    well_shaped <- lengths(matches) > 0L
    parsed <- as.POSIXct(rep(NA_character_, length(x)), tz = tz)
    to_parse <- not_na & well_shaped
    if (any(to_parse)) {
      parsed[to_parse] <- .parse_dttm_matches(
        matches[to_parse],
        parts$fields,
        tz
      )
    }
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

#' Parse capture-group matches from `.try_dttm_formats()` into instants
#'
#' @param matches `(list)` Regex captures from [regmatches()]: the full match,
#'   one group per calendar field named in `fields`, and a trailing UTC-offset
#'   group (possibly `""` when absent).
#' @param fields `(character)` Which calendar field (`"Y"`, `"m"`, `"d"`, `"H"`,
#'   `"M"`, or `"S"`) each non-offset capture group corresponds to, in the order
#'   the groups appear.
#' @param tz `(character(1))` The time zone to assume for elements with no
#'   explicit offset.
#' @returns A [base::POSIXct] vector (in `tz`), the same length as `matches`,
#'   with `NA` at any position that describes an impossible date-time (such as
#'   `"2024-02-30"`).
#' @keywords internal
.parse_dttm_matches <- function(matches, fields, tz) {
  parts <- do.call(rbind, matches)
  n_fields <- length(fields)
  get_field <- function(letter, default) {
    idx <- which(fields == letter)
    if (length(idx) == 0L) {
      return(rep(default, nrow(parts)))
    }
    as.integer(parts[, idx + 1L])
  }
  # ISOdatetime() (unlike as.POSIXct(format = ...)) returns NA for out-of-range
  # components instead of rolling over, so it doubles as the calendar validity
  # check.
  naive <- ISOdatetime(
    year = get_field("Y", 1970L),
    month = get_field("m", 1L),
    day = get_field("d", 1L),
    hour = get_field("H", 0L),
    min = get_field("M", 0L),
    sec = get_field("S", 0L),
    tz = "UTC"
  )
  offset_chr <- parts[, n_fields + 2L]
  has_offset <- offset_chr != ""
  offset_seconds <- ifelse(has_offset, .parse_dttm_offset(offset_chr), 0)
  from_offset <- as.numeric(naive) - offset_seconds
  # Elements without an offset are wall-clock time in `tz`; reinterpret the
  # same digits (currently tagged UTC by ISOdatetime()) as local time in
  # `tz` instead.
  from_tz <- as.numeric(as.POSIXct(
    format(naive, "%Y-%m-%d %H:%M:%S", tz = "UTC"),
    tz = tz
  ))
  result_seconds <- ifelse(has_offset, from_offset, from_tz)
  as.POSIXct(result_seconds, origin = "1970-01-01", tz = tz)
}
