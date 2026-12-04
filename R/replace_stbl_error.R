#' Replace a stbl error with a custom message
#'
#' Catches a `stbl` error with the specified `stbl_error_subclass` and replaces
#' its message with a new one. Use this to provide more context-specific error
#' messages when calling `stbl` functions inside your own functions. See the
#' documentation of each `stabilize_*()` or `to_*()` function for the types of
#' errors it throws.
#'
#' @param message (`character`) The replacement error message. Formatted with
#'   [cli::cli_bullets()].
#' @param new_error_class (`character`) Class(es) for the replacement error,
#'   from most to least specific. When using this in a package, we recommend
#'   building these classes with [compile_pkg_error_classes()]. The replacement
#'   error also keeps the `stbl` classes of the original error, so calls to
#'   `replace_stbl_error()` can be chained.
#' @param additional_class `r lifecycle::badge("deprecated")` Use
#'   `new_error_class`.
#' @inheritParams ignore_stbl_error
#' @inheritParams .shared-params
#'
#' @returns The result of `expr`, or an error with the replacement message if a
#'   matching `{stbl}` error is thrown. The replacement error has the classes in
#'   `new_error_class`, followed by any remaining `stbl` classes of the original
#'   error, `<rlang_error>`, `<error>`, and `<condition>`.
#' @export
#'
#' @examples
#' my_fn <- function(x) {
#'   x <- to_chr(x) |>
#'     replace_stbl_error(
#'       message = "{.arg x} must be a character vector of widgets",
#'       stbl_error_subclass = c("coerce", "character")
#'     )
#' }
#' try(my_fn(data.frame()))
#'
#' # Specify a class to check for expected errors with
#' # expect_pkg_error_classes().
#' my_fn2 <- function(x) {
#'   x <- to_chr(x) |>
#'     replace_stbl_error(
#'       message = "{.arg x} must be a character vector of widgets",
#'       stbl_error_subclass = c("coerce", "character"),
#'       new_error_class = compile_pkg_error_classes("mypkg", "bad_widget")
#'     )
#' }
#' try(my_fn2(data.frame()))
#'
#' # Omit stbl_error_subclass to catch any stbl error
#' my_fn3 <- function(x) {
#'   x <- to_chr(x) |>
#'     replace_stbl_error(message = "{.arg x} must be a character vector of widgets")
#' }
#' try(my_fn3(data.frame()))
replace_stbl_error <- function(
  expr,
  message,
  stbl_error_subclass = character(),
  new_error_class = character(),
  message_env = caller_env(),
  subclass = lifecycle::deprecated(), # LIFECYCLE-REMOVE(subclass)
  additional_class = lifecycle::deprecated() # LIFECYCLE-REMOVE(additional_class)
) {
  force(message_env)
  # LIFECYCLE-REMOVE(subclass)
  if (lifecycle::is_present(subclass)) {
    lifecycle::deprecate_soft(
      when = "0.7.0",
      what = "replace_stbl_error(subclass)",
      with = "replace_stbl_error(stbl_error_subclass)"
    )
    stbl_error_subclass <- subclass
  }
  # LIFECYCLE-REMOVE(additional_class)
  if (lifecycle::is_present(additional_class)) {
    lifecycle::deprecate_soft(
      when = "0.7.0",
      what = "replace_stbl_error(additional_class)",
      with = "replace_stbl_error(new_error_class)"
    )
    new_error_class <- additional_class
  }

  class_to_catch <- compile_pkg_error_classes("stbl", stbl_error_subclass)[[1]]
  rlang::try_fetch(
    expr,
    !!class_to_catch := function(cnd) {
      # Don't re-attach cli/rlang classes
      stbl_classes <- class(cnd)[startsWith(class(cnd), "stbl-")]
      cli::cli_abort(
        message = message,
        class = c(new_error_class, stbl_classes),
        call = cnd$call,
        .envir = message_env
      )
    }
  )
}
