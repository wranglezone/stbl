# target class: character

#' Convert to character
#'
#' Checks whether a vector can be converted to character without losing
#' information, returning it silently if so. Otherwise an informative error
#' message is signaled. `to_character` is a synonym of `to_chr()`.
#'
#' @details This function has two important differences from
#'   [base::as.character()]:
#'
#' - `list`s and `data.frame`s are *not* converted to character. In base R, such
#'   objects are converted to character representations of their elements. For
#'   example, `as.character(list(1:3))` returns "1:3". In the unlikely event
#'   that this is the expected behavior, use `as.character()` instead.
#' - `NULL` values can be rejected as part of the call to this function (with
#'   `allow_null = FALSE`).
#' - When `coerce_function = TRUE`, named functions are converted to their
#'   string name. If the function comes from a package namespace, the result is
#'   a `"pkg::fn"` string. For example, `to_chr(mean)` returns `"base::mean"`.
#'   This also applies to function and quosure elements in lists.
#'   Anonymous functions produce an error. Quosures containing other values
#'   are evaluated and converted as those values.
#'
#' @inheritParams rlang::args_dots_empty
#' @inheritParams .shared-params
#'
#' @returns The input as a character vector, or an error condition with classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_function(),
#'   .doc_err_null(),
#'   .doc_err_coerce("character", extra = " (for example a `data.frame`, or an anonymous function)"),
#'   .doc_err_incompatible("character", what = "elements")
#' )
#' ```
#' @family character functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' to_chr("a")
#' to_chr(letters)
#' to_chr(1:10)
#' to_chr(1 + 0i)
#' to_chr(NULL)
#' try(to_chr(NULL, allow_null = FALSE))
#'
#' # Functions are rejected by default.
#' try(to_chr(mean))
#'
#' # Named functions can be converted to their string name.
#' to_chr(mean, coerce_function = TRUE)
#' to_chr(base::mean, coerce_function = TRUE)
#' try(to_chr(function(x) x, coerce_function = TRUE))
#'
#' # Use the embrace operator {{ }} to preserve the original call-site symbol
#' # when `to_chr()` is called inside a wrapper function.
#' my_wrapper <- function(fn) {
#'   to_chr({{ fn }}, coerce_function = TRUE)
#' }
#' my_wrapper(mean) # Returns "base::mean"
to_chr <- function(
  x,
  ...,
  allow_null = TRUE,
  coerce_function = FALSE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  # The check lives here, not in the `.to_chr_impl()` generic, because
  # `to_chr()` is the user-facing entry point.
  check_dots_empty0(..., call = call)
  x_quo <- rlang::enquo(x)
  .to_chr_impl(
    x,
    allow_null = allow_null,
    coerce_function = coerce_function,
    x_quo = x_quo,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname to_chr
to_character <- to_chr

#' Internal S3 implementation of to_chr
#'
#' @inheritParams .shared-params
#' @returns The object converted to character.
#' @keywords internal
.to_chr_impl <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  UseMethod(".to_chr_impl")
}

#' @export
.to_chr_impl.character <- function(x, ...) {
  return(x)
}

#' @export
.to_chr_impl.integer <- function(x, ...) {
  .Call(stbl_int_to_chr, x)[["result"]]
}

#' @export
.to_chr_impl.double <- function(x, ...) {
  .Call(stbl_dbl_to_chr, x)[["result"]]
}

#' @export
.to_chr_impl.logical <- function(x, ...) {
  .Call(stbl_lgl_to_chr, x)[["result"]]
}

#' @export
.to_chr_impl.factor <- function(x, ...) {
  .Call(stbl_fct_to_chr, x)[["result"]]
}

#' @export
.to_chr_impl.NULL <- function(
  x,
  ...,
  allow_null = TRUE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env()
) {
  .to_null(x, allow_null = allow_null, x_arg = x_arg, call = call)
}

#' Get element expressions from a list call
#'
#' @param x (`list`) The evaluated list.
#' @param x_expr The expression used to create `x`.
#' @returns A list of element expressions, or `NULL`.
#' @keywords internal
.chr_list_exprs <- function(x, x_expr) {
  if (!rlang::is_call(x_expr, "list") || length(x_expr) != length(x) + 1L) {
    return(NULL)
  }
  as.list(x_expr)[-1L]
}

#' Check whether a function matches an environment binding
#'
#' @param fn_name (`character(1)`) The binding name.
#' @param fn_env (`environment`) The function environment.
#' @param fn (`function`) The function to match.
#' @returns `TRUE` if the binding refers to `fn`.
#' @keywords internal
.fn_binding_matches <- function(fn_name, fn_env, fn) {
  identical(rlang::env_get(fn_env, fn_name, inherit = FALSE), fn)
}

#' Find the name of a function in its environment
#'
#' @param fn (`function`) The evaluated function.
#' @inheritParams .shared-params
#' @returns A string name for `fn`, or an error if it is anonymous.
#' @keywords internal
.find_fn_name <- function(
  fn,
  x_arg = caller_arg(fn),
  to_arg = NULL,
  call = caller_env()
) {
  fn_env <- rlang::fn_env(fn)
  fn_names <- rlang::env_names(fn_env)
  fn_names <- fn_names[!startsWith(fn_names, ".")]
  fn_names <- fn_names[
    !vapply(fn_names, bindingIsActive, logical(1), env = fn_env)
  ]
  fn_matches <- vapply(
    fn_names,
    .fn_binding_matches,
    logical(1),
    fn_env = fn_env,
    fn = fn
  )
  if (any(fn_matches)) {
    return(fn_names[which(fn_matches)[[1]]])
  }
  .stop_if_anon_fn(
    fn,
    x_class = object_type(fn),
    x_arg = x_arg,
    to_arg = to_arg,
    call = call
  )
}

#' Coerce a function or quosure element in a list
#'
#' @param elem The list element.
#' @param elem_expr The expression used to create `elem`.
#' @param expr_env (`environment`) The environment for `elem_expr`.
#' @inheritParams .shared-params
#' @returns The element, with functions or quosures converted to character.
#' @keywords internal
.coerce_chr_list_elem <- function(
  elem,
  elem_expr = NULL,
  expr_env = rlang::empty_env(),
  x_arg = caller_arg(elem),
  to_arg = NULL,
  call = caller_env()
) {
  if (is.function(elem)) {
    if (
      !rlang::is_symbol(elem_expr) &&
        !rlang::is_call(elem_expr, c("::", ":::", "function"))
    ) {
      elem_expr <- rlang::sym(
        .find_fn_name(
          elem,
          x_arg = x_arg,
          to_arg = to_arg,
          call = call
        )
      )
    }
    return(
      .to_chr_impl.quosure(
        rlang::new_quosure(elem_expr, expr_env),
        x_value = elem,
        coerce_function = TRUE,
        qualify_function = FALSE,
        x_class = object_type(elem),
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    )
  }
  if (rlang::is_quosure(elem)) {
    return(
      .to_chr_impl.quosure(
        elem,
        coerce_function = TRUE,
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    )
  }
  if (!is.list(elem) || length(elem) != 1L) {
    return(elem)
  }
  elem_exprs <- .chr_list_exprs(elem, elem_expr)
  elem[1L] <- list(
    .coerce_chr_list_elem(
      elem[[1L]],
      if (is.null(elem_exprs)) NULL else elem_exprs[[1L]],
      expr_env = expr_env,
      x_arg = x_arg,
      to_arg = to_arg,
      call = call
    )
  )
  elem
}

#' Coerce function and quosure elements in a list
#'
#' @param x (`list`) The list to convert.
#' @param x_quo (`quosure` or `NULL`) The quosure captured from the original
#'   call.
#' @inheritParams .shared-params
#' @returns The list with function and quosure elements converted to character.
#' @keywords internal
.coerce_chr_list_functions <- function(
  x,
  x_quo,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env()
) {
  x_expr <- if (rlang::is_quosure(x_quo)) rlang::quo_get_expr(x_quo) else NULL
  expr_env <- if (rlang::is_quosure(x_quo)) {
    rlang::quo_get_env(x_quo)
  } else {
    rlang::empty_env()
  }
  x_exprs <- .chr_list_exprs(x, x_expr)
  for (i in seq_along(x)) {
    elem_expr <- if (is.null(x_exprs)) NULL else x_exprs[[i]]
    x[i] <- list(
      .coerce_chr_list_elem(
        x[[i]],
        elem_expr,
        expr_env = expr_env,
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    )
  }
  x
}

#' @export
.to_chr_impl.list <- function(
  x,
  ...,
  coerce_function = FALSE,
  x_quo = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  if (coerce_function) {
    x <- .coerce_chr_list_functions(
      x,
      x_quo,
      x_arg = x_arg,
      to_arg = to_arg,
      call = call
    )
  }

  res <- .Call(stbl_lst_to_chr, x)
  .check_lst_failures(
    x,
    res[["valid"]],
    character(),
    x_class,
    x_arg,
    call,
    to_arg
  )
  res[["result"]]
}

#' @export
.to_chr_impl.data.frame <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  .stop_cant_convert(
    from_class = x_class,
    to_class = "character",
    x_arg = x_arg,
    to_arg = to_arg,
    call = call
  )
}

#' @export
.to_chr_impl.function <- function(
  x,
  ...,
  x_quo,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  .to_chr_impl.quosure(
    x_quo,
    ...,
    x_value = x,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
.to_chr_impl.quosure <- function(
  x,
  ...,
  coerce_function = FALSE,
  x_quo = NULL,
  x_value = rlang::eval_tidy(x),
  qualify_function = TRUE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  if (!is.function(x_value)) {
    return(
      .to_chr_impl(
        x_value,
        ...,
        coerce_function = coerce_function,
        x_quo = x,
        x_arg = x_arg,
        to_arg = to_arg,
        call = call,
        x_class = object_type(x_value)
      )
    )
  }
  .check_function_allowed(
    x_value,
    coerce_function,
    x_arg = x_arg,
    call = call
  )
  x_expr <- rlang::quo_get_expr(x)
  if (rlang::is_call(x_expr, c("::", ":::"))) {
    return(.chr_from_op_call(x_expr))
  }
  .stop_if_anon_fn(
    x_expr,
    x_class = x_class,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call
  )
  x_name <- rlang::as_string(x_expr)
  if (!qualify_function) {
    return(x_name)
  }
  .chr_from_fn_sym(x_value, x_name = x_name)
}

#' @export
.to_chr_impl.formula <- function(x, ...) {
  x_chr <- as.character(x)
  if (length(x_chr) == 2L) {
    return(paste(x_chr[[1]], x_chr[[2]]))
  }
  paste(x_chr[[2]], x_chr[[1]], x_chr[[3]])
}

#' @export
.to_chr_impl.condition <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  paste0(
    "<",
    paste(class(x), collapse = "/"),
    ">\n",
    conditionMessage(x)
  )
}

#' Build a string from a `::` or `:::` call expression
#'
#' @param x_expr A `::` or `:::` call expression.
#' @returns A length-1 character string, e.g. `"base::mean"`.
#' @keywords internal
.chr_from_op_call <- function(x_expr) {
  op <- rlang::as_string(x_expr[[1]])
  paste0(rlang::as_string(x_expr[[2]]), op, rlang::as_string(x_expr[[3]]))
}

#' Error if a function expression is anonymous (not a symbol)
#'
#' @param x_expr The expression from the quosure.
#' @inheritParams .shared-params
#' @keywords internal
.stop_if_anon_fn <- function(x_expr, x_class, x_arg, call, to_arg = NULL) {
  if (!rlang::is_symbol(x_expr)) {
    .stop_cant_convert(
      from_class = x_class,
      to_class = "character",
      x_arg = x_arg,
      to_arg = to_arg,
      call = call,
      additional_msg = c(
        i = "Anonymous functions can't be converted to a string name."
      )
    )
  }
}

#' Return the name of a function
#'
#' @param x The function.
#' @param x_name The name used to refer to the function at the call site.
#' @returns A length-1 character string.
#' @keywords internal
.chr_from_fn_sym <- function(x, x_name) {
  fn_env <- rlang::fn_env(x)
  if (!rlang::is_namespace(fn_env)) {
    return(x_name)
  }
  .maybe_qualify_fn_name(x, fn_env, x_name)
}

#' Return a package-qualified name if the name resolves to the same function
#'
#' @param fn The function.
#' @param fn_env The namespace environment of `fn`.
#' @param x_name The name used to refer to `fn` at the call site.
#' @returns `"pkg::x_name"` if `x_name` resolves to `fn` in `fn_env`, otherwise
#'   `x_name`.
#' @keywords internal
.maybe_qualify_fn_name <- function(fn, fn_env, x_name) {
  # Guard against corner-case aliased functions (e.g.,
  # `abs <- mean; to_chr(abs)`).
  if (
    rlang::env_has(fn_env, x_name, inherit = FALSE) &&
      .same_fn(fn, rlang::env_get(fn_env, x_name, inherit = FALSE))
  ) {
    pkg_name <- sub("^namespace:", "", rlang::env_name(fn_env))
    return(paste0(pkg_name, "::", x_name))
  }
  x_name
}

#' Check if two functions have the same definition
#'
#' @param x,y Functions to compare.
#' @returns `TRUE` if the functions are the same, `FALSE` otherwise.
#' @keywords internal
.same_fn <- function(x, y) {
  if (rlang::is_primitive(x) || rlang::is_primitive(y)) {
    return(identical(x, y))
  }
  identical(rlang::fn_body(x), rlang::fn_body(y)) &&
    identical(rlang::fn_fmls(x), rlang::fn_fmls(y))
}

#' @keywords internal
.to_chr_impl.default <- function(
  x,
  ...,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  try_fetch(
    .copy_names(as.character(x), x),
    error = function(cnd) {
      .stop_cant_convert(
        from_class = x_class,
        to_class = "character",
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    }
  )
}

#' Convert to length-1 character
#'
#' Checks whether a vector can be converted to a length-1 character vector.
#' `to_character_scalar()` is a synonym of `to_chr_scalar()`.
#'
#' @inheritParams .shared-params
#'
#' @returns The input as a length-1 character vector, or an error condition with
#'   classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_empty(),
#'   .doc_err_function(),
#'   .doc_err_null(),
#'   .doc_err_coerce("character", extra = " (for example a `data.frame`, or an anonymous function)"),
#'   .doc_err_incompatible("character", what = "elements"),
#'   .doc_err_scalar()
#' )
#' ```
#' @family character functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' to_chr_scalar("a")
#' try(to_chr_scalar(letters))
to_chr_scalar <- function(
  x,
  ...,
  allow_null = FALSE,
  allow_zero_length = FALSE,
  coerce_function = FALSE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  x_quo <- rlang::enquo(x)
  if (is.function(x)) {
    force(x_class)
    x <- x_quo
  }
  .to_cls_scalar(
    x,
    is_rlang_cls_scalar = is_scalar_character,
    to_cls_fn = to_chr,
    to_cls_args = list(..., coerce_function = coerce_function),
    allow_null = allow_null,
    allow_zero_length = allow_zero_length,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname to_chr_scalar
to_character_scalar <- to_chr_scalar

#' Error because a function's name isn't available from the C API
#'
#' Called by `stbl_to()` when a bare function is converted with
#' `coerce_function = TRUE`. The C code has no call-site symbol to deparse, so
#' the caller must wrap the function in a quosure.
#'
#' @param x The function.
#' @param .to The target prototype.
#' @param ... Ignored.
#' @inheritParams .shared-params
#' @keywords internal
.stop_c_fn_name <- function(
  x,
  .to,
  ...,
  x_arg = "x",
  to_arg = NULL,
  call = rlang::caller_env()
) {
  .stop_cant_convert(
    from_class = object_type(x),
    to_class = "character",
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    additional_msg = c(
      i = "The C API can't determine the name of a function.",
      i = "Pass a quosure wrapping the function instead."
    )
  )
}
