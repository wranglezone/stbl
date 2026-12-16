#' Check if an object can be safely converted to date-time
#'
#' @description `are_dttm_ish()` is a vectorized predicate function that checks
#'   whether each element of its input can be safely converted to a
#'   [base::POSIXct] vector. `are_datetime_ish()` is a synonym of
#'   `are_dttm_ish()`.
#'
#'   `is_dttm_ish()` is a scalar predicate function that checks if all elements
#'   of its input can be safely converted to a [base::POSIXct] vector.
#'   `is_datetime_ish()` is a synonym of `is_dttm_ish()`.
#'
#' @inheritParams rlang::args_dots_empty
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inheritParams to_dttm
#'
#' @returns `are_dttm_ish()` returns a logical vector with the same length as
#'   the input. `is_dttm_ish()` returns a `length-1 logical` (`TRUE` or `FALSE`)
#'   for the entire vector.
#' @family datetime functions
#' @family check functions
#' @export
#'
#' @examples
#' are_dttm_ish(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
#' is_dttm_ish(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
#'
#' are_dttm_ish(c("2024-01-01T12:00:00Z", "2024-01-01 12:00:00", NA))
#' is_dttm_ish(c("2024-01-01T12:00:00Z", "2024-01-01 12:00:00", NA))
#'
#' are_dttm_ish(
#'   "11/13/2018 12:00:00",
#'   accepted_datetime_formats = "%m/%d/%Y %H:%M:%S"
#' )
#'
#' are_dttm_ish(c(0, 1704110400))
#' are_dttm_ish(0, treat_number_as = "error")
#'
#' are_dttm_ish(list("2024-01-01T12:00:00Z", 0, "a"))
#' is_dttm_ish(list("2024-01-01T12:00:00Z", 0, "a"))
are_dttm_ish <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  tz = "UTC",
  accepted_datetime_formats = NULL,
  depth = 1
) {
  check_dots_empty0(...)
  UseMethod("are_dttm_ish")
}

#' @export
#' @rdname are_dttm_ish
is_dttm_ish <- function(x, ...) {
  all(are_dttm_ish(x, ...))
}

#' @export
#' @rdname are_dttm_ish
are_datetime_ish <- are_dttm_ish

#' @export
#' @rdname are_dttm_ish
is_datetime_ish <- is_dttm_ish

#' @export
are_dttm_ish.POSIXct <- function(x, ...) {
  rep(TRUE, length(x))
}

#' @export
are_dttm_ish.POSIXlt <- function(x, ...) {
  rep(TRUE, length(x))
}

#' @export
are_dttm_ish.Date <- function(x, ...) {
  rep(TRUE, length(x))
}

#' @export
are_dttm_ish.NULL <- function(x, ...) {
  logical(0)
}

#' @export
#' @rdname are_dttm_ish
are_dttm_ish.numeric <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error")
) {
  .are_number_datetime_ish(x, treat_number_as)
}

#' @export
#' @rdname are_dttm_ish
are_dttm_ish.character <- function(
  x,
  ...,
  tz = "UTC",
  accepted_datetime_formats = NULL
) {
  if (is.null(accepted_datetime_formats)) {
    return(.Call(stbl_chr_are_dttmish, x, NULL))
  }
  tz <- .check_tz(tz)
  !.try_dttm_formats(x, accepted_datetime_formats, tz = tz)$failures
}

#' @export
#' @rdname are_dttm_ish
are_dttm_ish.factor <- function(x, ...) {
  are_dttm_ish.character(as.character(x), ...)
}

#' @export
#' @rdname are_dttm_ish
are_dttm_ish.default <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  tz = "UTC",
  accepted_datetime_formats = NULL,
  depth = 1
) {
  .are_datetime_ish_default(
    x,
    are_dttm_ish,
    are_cls_ish_args = list(
      treat_number_as = treat_number_as,
      tz = tz,
      accepted_datetime_formats = accepted_datetime_formats
    ),
    depth = depth
  )
}
