# target class: function

#' Convert to a function
#'
#' `to_fn()` converts `x` to a function. `to_function()` is a synonym of
#' `to_fn()`.
#'
#' @details Unlike [rlang::as_function()], `to_fn()` supports namespaced
#' function names such as `"pkg::fn"` in the character method. When the input is
#' a length-0 character vector, `to_fn()` returns `NULL` (subject to
#' `allow_null`). An input of length > 1 is always an error.
#'
#' @param definition_env `(environment)` The environment in which to look up
#'   function name. Defaults to [rlang::global_env()]. This argument is ignored
#'   when the input is a namespaced string of the form `"pkg::fn"`, in which
#'   case the package namespace is used instead.
#' @inheritParams rlang::args_dots_empty
#' @inheritParams .shared-params
#' @returns A function, or an error condition with classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err("bad_null", "for `NULL` values (or length-0 character vectors) when `allow_null = FALSE`."),
#'   .doc_err(c("coerce", "function"), "when `x` cannot be converted to a function."),
#'   .doc_err("invalid_function_name", r"---(when `x` uses colons other than a single `::` between a package name and a function name, or is `""` or `NA`.)---"),
#'   .doc_err("non_scalar", "when `x` has more than one element."),
#'   .doc_err("unknown_function", "when `x` doesn't resolve to a known function.")
#' )
#' ```
#' @family function functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' to_fn("mean")
#' to_fn(~ . + 1)
#' to_fn(mean)
#' to_fn("stats::median")
#' to_fn(NULL)
to_fn <- function(
  x,
  ...,
  allow_null = TRUE,
  definition_env = rlang::global_env(),
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  check_dots_empty0(..., call = call)
  UseMethod("to_fn")
}

#' @export
#' @rdname to_fn
to_function <- to_fn

#' @export
to_fn.function <- function(x, ...) {
  return(x)
}

#' @export
#' @rdname to_fn
to_fn.NULL <- function(
  x,
  ...,
  allow_null = TRUE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  .to_null(x, allow_null = allow_null, x_arg = x_arg, call = call)
}

#' @export
#' @rdname to_fn
to_fn.character <- function(
  x,
  ...,
  allow_null = TRUE,
  definition_env = rlang::global_env(),
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  if (!length(x)) {
    return(.to_null(NULL, allow_null = allow_null, x_arg = x_arg, call = call))
  }
  if (length(x) > 1L) {
    x_size <- length(x)
    .stop_must(
      "must be a single function name.",
      x_arg = x_arg,
      call = call,
      additional_msg = c(x = "{.arg {x_arg}} has {no(x_size)} values."),
      subclass = "non_scalar",
      message_env = rlang::current_env()
    )
  }
  try_fetch(
    .Call(stbl_chr_to_fn, x, definition_env),
    stbl_invalid_function_name = function(cnd) {
      .stop_must(
        "must be a valid function name.",
        x_arg = x_arg,
        call = call,
        subclass = "invalid_function_name",
        message_env = rlang::current_env()
      )
    },
    stbl_unknown_function = function(cnd) {
      .stop_must(
        "must be the name of a known function.",
        x_arg = x_arg,
        call = call,
        additional_msg = c(x = "Can't find function {.fn {x}}."),
        subclass = "unknown_function",
        message_env = rlang::current_env()
      )
    }
  )
}

#' @export
#' @rdname to_fn
to_fn.default <- function(
  x,
  ...,
  definition_env = rlang::global_env(),
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  try_fetch(
    rlang::as_function(x, env = definition_env, arg = x_arg, call = call),
    error = function(cnd) {
      .stop_cant_convert(
        from_class = x_class,
        to_class = "function",
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    }
  )
}
