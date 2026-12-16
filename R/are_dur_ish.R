#' Check if an object can be safely converted to duration
#'
#' @description `are_dur_ish()` is a vectorized predicate function that checks
#'   whether each element of its input can be safely converted to a
#'   [lubridate::Period-class] vector. `are_duration_ish()` is a synonym of
#'   `are_dur_ish()`.
#'
#'   `is_dur_ish()` is a scalar predicate function that checks if all elements
#'   of its input can be safely converted to a [lubridate::Period-class]
#'   vector. `is_duration_ish()` is a synonym of `is_dur_ish()`.
#'
#' These functions don't require the \pkg{lubridate} package, because they
#' don't construct the result.
#'
#' @inheritParams rlang::args_dots_empty
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inheritParams to_dur
#'
#' @returns `are_dur_ish()` returns a logical vector with the same length as the
#'   input. `is_dur_ish()` returns a `length-1 logical` (`TRUE` or `FALSE`) for
#'   the entire vector.
#' @family duration functions
#' @family check functions
#' @export
#'
#' @examples
#' are_dur_ish(c("P1Y2M3DT4H5M6S", "P2W", "1 day", NA))
#' is_dur_ish(c("P1Y2M3DT4H5M6S", "P2W", "1 day", NA))
#'
#' are_dur_ish(c(3600, 90))
#' are_dur_ish(3600, treat_number_as = "error")
#'
#' are_dur_ish(as.difftime(5, units = "mins"))
#'
#' are_dur_ish(list("P1D", 60, "a"))
#' is_dur_ish(list("P1D", 60, "a"))
are_dur_ish <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  depth = 1
) {
  check_dots_empty0(...)
  UseMethod("are_dur_ish")
}

#' @export
#' @rdname are_dur_ish
is_dur_ish <- function(x, ...) {
  all(are_dur_ish(x, ...))
}

#' @export
#' @rdname are_dur_ish
are_duration_ish <- are_dur_ish

#' @export
#' @rdname are_dur_ish
is_duration_ish <- is_dur_ish

#' @export
are_dur_ish.Period <- function(x, ...) {
  rep(TRUE, length(x))
}

#' @export
are_dur_ish.difftime <- function(x, ...) {
  rep(TRUE, length(x))
}

#' @export
are_dur_ish.NULL <- function(x, ...) {
  logical(0)
}

#' @export
#' @rdname are_dur_ish
are_dur_ish.numeric <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error")
) {
  .are_number_datetime_ish(x, treat_number_as)
}

#' @export
#' @rdname are_dur_ish
are_dur_ish.character <- function(x, ...) {
  .Call(stbl_chr_are_durish, x)
}

#' @export
#' @rdname are_dur_ish
are_dur_ish.factor <- function(x, ...) {
  are_dur_ish.character(as.character(x), ...)
}

#' @export
#' @rdname are_dur_ish
are_dur_ish.default <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  depth = 1
) {
  .are_datetime_ish_default(
    x,
    are_dur_ish,
    are_cls_ish_args = list(
      treat_number_as = treat_number_as
    ),
    depth = depth
  )
}
