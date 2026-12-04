#' Ignore a stbl error class
#'
#' Silences a `stbl` error with the specified `stbl_error_subclass`. Other
#' errors (including other `stbl` errors) are not caught and propagate normally.
#' See the documentation of each `stabilize_*()` or `to_*()` function for the
#' types of errors it throws.
#'
#' @param expr An expression to evaluate.
#' @param stbl_error_subclass (`character`) The subclass(es) of the `stbl` error
#'   to ignore or replace. Combined with `"stbl-error"` to form the class name
#'   to intercept. For example, `c("coerce", "character")` catches errors of
#'   class `stbl-error-coerce-character` ([stabilize_chr()]), `c("coerce")`
#'   catches any `stbl-error-coerce` error, and `character()` (the default)
#'   catches any `stbl` error.
#' @param subclass `r lifecycle::badge("deprecated")` Use
#'   `stbl_error_subclass`.
#'
#' @returns The result of `expr` if no matching error is thrown, or `NULL` if a
#'   matching `stbl` error is caught.
#' @export
#'
#' @examples
#' ignore_stbl_error(
#'   to_chr(data.frame()),
#'   stbl_error_subclass = c("coerce", "character")
#' )
#' ignore_stbl_error(
#'   to_chr("hello"),
#'   stbl_error_subclass = c("coerce", "character")
#' )
#'
#' # Omit stbl_error_subclass to catch any stbl error
#' ignore_stbl_error(to_chr(data.frame()))
ignore_stbl_error <- function(
  expr,
  stbl_error_subclass = character(),
  subclass = lifecycle::deprecated() # LIFECYCLE-REMOVE(subclass)
) {
  # LIFECYCLE-REMOVE(subclass)
  if (lifecycle::is_present(subclass)) {
    lifecycle::deprecate_soft(
      when = "0.7.0",
      what = "ignore_stbl_error(subclass)",
      with = "ignore_stbl_error(stbl_error_subclass)"
    )
    stbl_error_subclass <- subclass
  }
  class_to_catch <- .compile_dash(
    "stbl",
    "error",
    .collapse_dash(stbl_error_subclass)
  )
  rlang::try_fetch(
    expr,
    !!class_to_catch := function(cnd) NULL
  )
}
