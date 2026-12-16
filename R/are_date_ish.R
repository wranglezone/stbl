#' Check if an object can be safely converted to date
#'
#' @description `are_date_ish()` is a vectorized predicate function that checks
#'   whether each element of its input can be safely converted to a
#'   [base::Date] vector.
#'
#'   `is_date_ish()` is a scalar predicate function that checks if all elements
#'   of its input can be safely converted to a [base::Date] vector.
#'
#' @inheritParams rlang::args_dots_empty
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inheritParams to_date
#'
#' @returns `are_date_ish()` returns a logical vector with the same length as
#'   the input. `is_date_ish()` returns a `length-1 logical` (`TRUE` or `FALSE`)
#'   for the entire vector.
#' @family date functions
#' @family check functions
#' @export
#'
#' @examples
#' are_date_ish(as.Date("2024-01-01"))
#' is_date_ish(as.Date("2024-01-01"))
#'
#' are_date_ish(c("2024-01-01", "11/13/2018", NA))
#' is_date_ish(c("2024-01-01", "11/13/2018", NA))
#'
#' are_date_ish("11/13/2018", accepted_datetime_formats = "%m/%d/%Y")
#'
#' are_date_ish(c(0, 19000))
#' are_date_ish(0, treat_number_as = "error")
#'
#' are_date_ish(list("2024-01-01", 0, "a"))
#' is_date_ish(list("2024-01-01", 0, "a"))
are_date_ish <- function(
  x,
  ...,
  treat_number_as = c("days", "seconds", "milliseconds", "error"),
  accepted_datetime_formats = "%Y-%m-%d",
  depth = 1
) {
  check_dots_empty0(...)
  UseMethod("are_date_ish")
}

#' @export
#' @rdname are_date_ish
is_date_ish <- function(x, ...) {
  all(are_date_ish(x, ...))
}

#' @export
are_date_ish.Date <- function(x, ...) {
  rep(TRUE, length(x))
}

#' @export
are_date_ish.POSIXct <- function(x, ...) {
  rep(TRUE, length(x))
}

#' @export
are_date_ish.POSIXlt <- function(x, ...) {
  rep(TRUE, length(x))
}

#' @export
are_date_ish.NULL <- function(x, ...) {
  logical(0)
}

#' @export
#' @rdname are_date_ish
are_date_ish.numeric <- function(
  x,
  ...,
  treat_number_as = c("days", "seconds", "milliseconds", "error")
) {
  .are_number_datetime_ish(x, treat_number_as)
}

#' @export
#' @rdname are_date_ish
are_date_ish.character <- function(
  x,
  ...,
  accepted_datetime_formats = "%Y-%m-%d"
) {
  res <- .Call(stbl_chr_are_dateish, x, accepted_datetime_formats)
  if (is.null(res)) {
    # Formats the C parser doesn't handle (for example %b).
    return(!.try_date_formats_r(x, accepted_datetime_formats)$failures)
  }
  res
}

#' @export
#' @rdname are_date_ish
are_date_ish.factor <- function(x, ...) {
  are_date_ish.character(as.character(x), ...)
}

#' @export
#' @rdname are_date_ish
are_date_ish.default <- function(
  x,
  ...,
  treat_number_as = c("days", "seconds", "milliseconds", "error"),
  accepted_datetime_formats = "%Y-%m-%d",
  depth = 1
) {
  .are_datetime_ish_default(
    x,
    are_date_ish,
    are_cls_ish_args = list(
      treat_number_as = treat_number_as,
      accepted_datetime_formats = accepted_datetime_formats
    ),
    depth = depth
  )
}

#' Check numbers for the date/time `are_*_ish()` family
#'
#' Numbers convert to dates, date-times, and durations unless
#' `treat_number_as = "error"`.
#'
#' @inheritParams .shared-params
#' @inheritParams .shared-params-check
#' @returns A logical vector the same length as `x`.
#' @keywords internal
.are_number_datetime_ish <- function(x, treat_number_as, call = caller_env()) {
  treat_number_as <- rlang::arg_match(
    treat_number_as,
    c("days", "seconds", "milliseconds", "error"),
    error_call = call
  )
  rep(treat_number_as != "error", length(x))
}
