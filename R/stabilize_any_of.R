# target class: NA
#' Try to convert or validate x as one of several types
#'
#' @description `stabilize_any_of()` attempts to validate and convert `x` using
#'   each function in `...` in order. It returns the result of the first
#'   function that succeeds. If all functions fail, an informative error that
#'   combines the individual failure messages is thrown. `stabilise_any_of()` is
#'   a synonym.
#'
#'   `to_any_of()` is analogous to [to()]: it tries to convert `x` to each type
#'   given in `...` (as a prototype such as `integer()` or `character()`) and
#'   returns the first successful result.
#'
#' @param ... For `stabilize_any_of()`: unnamed stabilizer or conversion
#'   functions, such as `stabilize_*` functions ([stabilize_chr()], etc.),
#'   `to_*` functions ([to_chr()], etc.), functions produced by `specify_*()`
#'   calls ([specify_chr()], etc.), or `assert_*()` functions (such as
#'   [assert_not()]) that return their input unchanged. For `to_any_of()`:
#'   prototype objects (e.g. `integer()`, `character()`) that determine the
#'   target types to try, passed as the `.to` argument of [to()].
#' @inheritParams .shared-params
#'
#' @returns `x` converted or validated by the first successful function or
#'   prototype in `...`, or an error condition with classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err("cant_stabilize_any_of", "when all provided functions or prototypes fail."),
#'   .doc_err("empty_specs", "when nothing is supplied in `...`."),
#'   .doc_err("named_spec", "when any element of `...` is named (`stabilize_any_of()` only).")
#' )
#' ```
#' @family multiple type functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' # Returns x unchanged when the first function succeeds
#' stabilize_any_of(1L, stabilize_int, stabilize_chr)
#'
#' # Falls through to stabilize_chr when stabilize_int fails
#' stabilize_any_of("a", stabilize_int, stabilize_chr)
#'
#' # Converts via the first matching function ("1" -> 1L)
#' stabilize_any_of("1", stabilize_int, stabilize_chr)
#'
#' # A mixed list falls through to stabilize_chr because "a" can't be integer
#' stabilize_any_of(list(1L, "a"), stabilize_int, stabilize_chr)
#'
#' # Errors with a combined message when all functions fail
#' try(stabilize_any_of(list(1, TRUE, "23", "maybe"), stabilize_lgl, stabilize_int))
stabilize_any_of <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  call = caller_env(),
  x_class = object_type(x)
) {
  force(x_arg)
  force(call)

  fns <- list(...)
  .check_specs_not_empty(fns, .call = call)
  .check_specs_unnamed(fns, .call = call)

  .try_fns(x, fns = fns, x_arg = x_arg, call = call)
}

#' @export
#' @rdname stabilize_any_of
stabilise_any_of <- stabilize_any_of

# helpers ----

#' Check that a specs list is non-empty
#'
#' @param fns `(list)` The list of functions or prototypes passed via `...`.
#' @inheritParams stabilize_lst
#' @returns `NULL`, invisibly, if the list is non-empty.
#' @keywords internal
.check_specs_not_empty <- function(fns, .call = caller_env()) {
  if (length(fns)) {
    return(invisible(NULL))
  }
  .stbl_abort(
    c(
      "At least one function must be provided via `...`.",
      i = "Supply stabilizer functions, or prototypes for `to_any_of()`."
    ),
    subclass = "empty_specs",
    call = .call
  )
}

#' Check that all specs passed via ... are unnamed
#'
#' @param fns `(list)` The list of functions passed via `...`.
#' @inheritParams stabilize_lst
#' @returns `NULL`, invisibly, if all elements are unnamed.
#' @keywords internal
.check_specs_unnamed <- function(fns, .call = caller_env()) {
  if (!length(fns)) {
    return(invisible(NULL)) # nocov
  }
  nms <- names(fns) %||% character(length(fns))
  if (any(nms != "")) {
    .stbl_abort(
      "All elements passed via `...` must be unnamed.",
      subclass = "named_spec",
      call = .call
    )
  }
  invisible(NULL)
}

#' Try each function in sequence, returning the first success
#'
#' @param x The value to test.
#' @param fns `(list)` The list of stabilizer or conversion functions to try.
#' @inheritParams stabilize_lst
#' @returns The result of the first function that does not throw an error.
#' @keywords internal
.try_fns <- function(x, fns, x_arg, call) {
  errors <- list()
  for (fn in fns) {
    result <- rlang::try_fetch(
      .call_specified_fn(fn, x, .x_arg = x_arg, .call = call),
      error = function(cnd) cnd
    )
    if (!inherits(result, "error")) {
      return(result)
    }
    errors <- c(errors, list(result))
  }
  .stop_cant_stabilize_any_of(errors = errors, x_arg = x_arg, call = call)
}

#' Extract a summary line from a stabilizer error condition
#'
#' Returns the first line of the condition message. If the condition carries a
#' `"Locations:"` bullet in its `body` (as set by [.stop_incompatible()]), that
#' text is appended in parentheses so callers can see which elements failed.
#'
#' @param e An error condition.
#' @returns A single character string.
#' @keywords internal
.extract_stabilizer_msg <- function(e) {
  first_line <- strsplit(conditionMessage(e), "\n")[[1L]][[1L]]
  body <- e$body
  if (!is.null(body)) {
    # body is a named character vector; "*" bullets from .stop_incompatible()
    # carry the "Locations: ..." text.
    loc_idx <- which(names(body) == "*" & startsWith(body, "Locations:"))
    if (length(loc_idx) > 0L) {
      first_line <- paste0(first_line, " (", body[[loc_idx[[1L]]]], ")")
    }
  }
  first_line
}

#' Signal a combined error when no function succeeds
#'
#' @param errors `(list)` List of error conditions from failed attempts.
#' @inheritParams stabilize_lst
#' @returns Does not return; throws an error.
#' @keywords internal
.stop_cant_stabilize_any_of <- function(errors, x_arg, call) {
  msgs <- unique(vapply(errors, .extract_stabilizer_msg, character(1L)))
  additional_msg <- stats::setNames(msgs, rep("x", length(msgs)))
  .stop_must(
    "must match at least one of the provided stabilizers.",
    x_arg = x_arg,
    additional_msg = additional_msg,
    call = call,
    subclass = "cant_stabilize_any_of"
  )
}
