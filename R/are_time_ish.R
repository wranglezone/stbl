#' Check if an object can be safely converted to time-of-day
#'
#' @description `are_time_ish()` is a vectorized predicate function that checks
#'   whether each element of its input can be safely converted to an
#'   [hms::hms()] time-of-day vector.
#'
#'   `is_time_ish()` is a scalar predicate function that checks if all elements
#'   of its input can be safely converted to an [hms::hms()] vector.
#'
#' These functions don't require the \pkg{hms} package, because they don't
#' construct the result.
#'
#' @inheritParams rlang::args_dots_empty
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inheritParams to_time
#'
#' @returns `are_time_ish()` returns a logical vector with the same length as
#'   the input. `is_time_ish()` returns a `length-1 logical` (`TRUE` or
#'   `FALSE`) for the entire vector.
#' @family time functions
#' @family check functions
#' @export
#'
#' @examples
#' are_time_ish(c("13:20:00Z", "13:20:00", NA))
#' is_time_ish(c("13:20:00Z", "13:20:00", NA))
#'
#' are_time_ish(c(3600, 86400))
#' are_time_ish(c(0.5, 1.5), treat_number_as = "days")
#' are_time_ish(3600, treat_number_as = "error")
#'
#' are_time_ish(as.POSIXct("2024-01-01 13:20:00", tz = "UTC"))
#'
#' are_time_ish(list("13:20:00Z", 0, "a"))
#' is_time_ish(list("13:20:00Z", 0, "a"))
are_time_ish <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  depth = 1
) {
  check_dots_empty0(...)
  UseMethod("are_time_ish")
}

#' @export
#' @rdname are_time_ish
is_time_ish <- function(x, ...) {
  all(are_time_ish(x, ...))
}

#' @export
are_time_ish.POSIXct <- function(x, ...) {
  rep(TRUE, length(x))
}

#' @export
are_time_ish.POSIXlt <- function(x, ...) {
  rep(TRUE, length(x))
}

#' @export
are_time_ish.NULL <- function(x, ...) {
  logical(0)
}

#' @export
#' @rdname are_time_ish
are_time_ish.character <- function(x, ...) {
  .Call(stbl_chr_are_timeish, x)
}

#' @export
#' @rdname are_time_ish
are_time_ish.factor <- function(x, ...) {
  are_time_ish.character(as.character(x), ...)
}

#' @export
#' @rdname are_time_ish
are_time_ish.numeric <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error")
) {
  treat_number_as <- rlang::arg_match(treat_number_as)
  if (treat_number_as == "error") {
    return(rep(FALSE, length(x)))
  }
  seconds <- switch(
    treat_number_as,
    seconds = as.numeric(x),
    milliseconds = as.numeric(x) / 1000,
    days = as.numeric(x) * 86400
  )
  .are_seconds_time_ish(seconds)
}

#' @export
#' @rdname are_time_ish
are_time_ish.difftime <- function(x, ...) {
  .are_seconds_time_ish(as.numeric(x, units = "secs"))
}

#' @export
#' @rdname are_time_ish
are_time_ish.default <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  depth = 1
) {
  .are_datetime_ish_default(
    x,
    are_time_ish,
    are_cls_ish_args = list(
      treat_number_as = treat_number_as
    ),
    depth = depth
  )
}

#' Check whether seconds since midnight are a valid time-of-day
#'
#' @param seconds `(numeric)` Seconds since midnight.
#' @returns A logical vector the same length as `seconds`. `NA` values pass,
#'   as in [to_time()].
#' @keywords internal
.are_seconds_time_ish <- function(seconds) {
  failures <- c(
    .check_range_dbl(seconds, 0, "low"),
    .check_range_dbl(seconds, 86400, "high", exclusive = TRUE)
  )
  result <- rep(TRUE, length(seconds))
  result[failures] <- FALSE
  result
}
