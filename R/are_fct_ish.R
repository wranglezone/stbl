#' Check if an object can be safely converted to a factor
#'
#' @description `are_fct_ish()` is a vectorized predicate function that checks
#'   whether each element of its input can be safely converted to a factor.
#'   `are_factor_ish()` is a synonym of `are_fct_ish()`.
#'
#'   `is_fct_ish()` is a scalar predicate function that checks if all elements
#'   of its input can be safely converted to a factor. `is_factor_ish()` is a
#'   synonym of `is_fct_ish()`.
#'
#' @inheritParams rlang::args_dots_empty
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#'
#' @returns `are_fct_ish()` returns a logical vector with the same length as the
#'   input. `is_fct_ish()` returns a `length-1 logical` (`TRUE` or `FALSE`) for
#'   the entire vector.
#' @family factor functions
#' @family check functions
#' @export
#'
#' @examples
#' # When `levels` is `NULL`, atomic vectors are fct_ish, but nested lists are
#' # not.
#' are_fct_ish(c("a", 1, NA))
#' is_fct_ish(c("a", 1, NA))
#' are_fct_ish(list("a", list("b", "c")))
#' is_fct_ish(list("a", list("b", "c")))
#'
#' # When `levels` is specified, values must be in `levels` or `to_na`.
#' are_fct_ish(c("a", "b", "c"), levels = c("a", "b"))
#' is_fct_ish(c("a", "b", "c"), levels = c("a", "b"))
#'
#' # The `to_na` argument allows some values to be treated as `NA`.
#' are_fct_ish(c("a", "b", "z"), levels = c("a", "b"), to_na = "z")
#' is_fct_ish(c("a", "b", "z"), levels = c("a", "b"), to_na = "z")
#'
#' # `max_levels` limits distinct non-`NA` values across the whole vector.
#' is_fct_ish(c("a", "b", "c"), max_levels = 2)
#'
#' # Factors are also checked against the specified levels.
#' are_fct_ish(factor(c("a", "b", "c")), levels = c("a", "b"))
#' is_fct_ish(factor(c("a", "b", "c")), levels = c("a", "b"))
are_fct_ish <- function(
  x,
  ...,
  levels = NULL,
  to_na = character(),
  depth = 1
) {
  check_dots_empty0(...)
  UseMethod("are_fct_ish")
}

#' @export
#' @rdname are_fct_ish
is_fct_ish <- function(
  x,
  ...,
  levels = NULL,
  to_na = character(),
  max_levels = Inf
) {
  all(are_fct_ish(x, ..., levels = levels, to_na = to_na)) &&
    (is.infinite(max_levels) ||
      length(unique(setdiff(to_chr(x), c(to_na, NA_character_)))) <= max_levels)
}

#' @export
#' @rdname are_fct_ish
are_factor_ish <- are_fct_ish

#' @export
#' @rdname are_fct_ish
is_factor_ish <- is_fct_ish

#' @export
are_fct_ish.factor <- function(x, ..., levels = NULL, to_na = character()) {
  are_fct_ish(as.character(x), ..., levels = levels, to_na = to_na)
}

#' @export
are_fct_ish.character <- function(x, ..., levels = NULL, to_na = character()) {
  !.are_not_fct_ish_chr(x, levels, to_na)
}

#' Check for values that would be lost during factor conversion
#'
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @returns A logical vector where `TRUE` indicates a failure.
#' @keywords internal
.are_not_fct_ish_chr <- function(x, levels, to_na = character()) {
  if (is.null(levels)) {
    return(rep(FALSE, length(x)))
  }
  if (length(to_na)) {
    x[x %in% to_na] <- NA
  }
  was_na <- is.na(x)
  converted <- factor(x, levels = levels)
  xor(is.na(converted), was_na)
}

#' @export
are_fct_ish.NULL <- function(x, ...) {
  logical(0)
}

#' @export
#' @rdname are_fct_ish
are_fct_ish.default <- function(
  x,
  ...,
  levels = NULL,
  to_na = character(),
  depth = 1
) {
  if (rlang::is_atomic(x)) {
    return(are_fct_ish(as.character(x), ..., levels = levels, to_na = to_na))
  }

  if (!rlang::is_vector(x) || depth != 1) {
    return(FALSE)
  }

  .elements_are_cls_ish(x, are_fct_ish, ..., levels = levels, to_na = to_na)
}
