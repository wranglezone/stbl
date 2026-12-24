# Helpers to convert functions (bare or in lists) to their names

#' Prepare `x` for conversion to character
#'
#' Functions that wrap [to_chr()] must call this before they pass `x` along,
#' because the expression used to create `x` is lost after that.
#'
#' @param x (`any`) The object to convert.
#' @param x_quo (`quosure`) The quosure captured from the user's call.
#' @inheritParams .shared-params
#' @returns `x_quo` if `x` is a function. If `x` is a list and
#'   `coerce_function` is `TRUE`, `x` with its function and quosure elements
#'   converted. Otherwise `x`, unchanged.
#' @keywords internal
.prepare_chr_input <- function(
  x,
  x_quo,
  coerce_function,
  x_arg,
  to_arg = NULL,
  call = caller_env()
) {
  if (is.function(x)) {
    return(x_quo)
  }
  if (rlang::is_bare_list(x) && coerce_function) {
    return(
      .coerce_chr_list_elems(
        x,
        rlang::quo_get_expr(x_quo),
        coerce_function = coerce_function,
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    )
  }
  x
}

#' Coerce function and quosure elements in a list
#'
#' @param x (`list`) The list to convert.
#' @param x_expr (`any`) The expression used to create `x`, or `NULL` if
#'   unknown.
#' @inheritParams .shared-params
#' @returns (`list`) `x` with function and quosure elements converted when
#'   possible.
#' @keywords internal
.coerce_chr_list_elems <- function(
  x,
  x_expr,
  coerce_function,
  x_arg,
  to_arg = NULL,
  call = caller_env()
) {
  x_exprs <- .chr_list_exprs(x, x_expr)
  for (i in seq_along(x)) {
    # `x[i] <- list()` keeps `NULL` elements, which `x[[i]] <-` would drop.
    x[i] <- list(
      .coerce_chr_list_elem(
        x[[i]],
        x_exprs[[i]],
        coerce_function = coerce_function,
        x_arg = paste0(x_arg, "[[", i, "]]"),
        to_arg = to_arg,
        call = call
      )
    )
  }
  x
}

#' Get element expressions from a list call
#'
#' @inheritParams .coerce_chr_list_elems
#' @returns (`list` or `NULL`) One expression per element of `x`, or `NULL` if
#'   `x_expr` isn't a matching call to `list()`.
#' @keywords internal
.chr_list_exprs <- function(x, x_expr) {
  if (!rlang::is_call(x_expr, "list") || length(x_expr) != length(x) + 1L) {
    return(NULL)
  }
  as.list(x_expr)[-1L]
}

#' Coerce one element of a list
#'
#' Singly nested lists are searched too, since they can be flattened.
#'
#' @param elem (`any`) The list element.
#' @param elem_expr (`any`) The expression used to create `elem`, or `NULL` if
#'   unknown.
#' @inheritParams .shared-params
#' @returns The element, with functions or quosures converted when possible.
#' @keywords internal
.coerce_chr_list_elem <- function(
  elem,
  elem_expr,
  coerce_function,
  x_arg,
  to_arg = NULL,
  call = caller_env()
) {
  if (is.function(elem) && coerce_function) {
    return(
      .chr_from_list_fn(
        elem,
        elem_expr,
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    )
  }
  if (rlang::is_quosure(elem)) {
    return(
      .coerce_chr_list_quo(
        elem,
        coerce_function = coerce_function,
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    )
  }
  if (is.list(elem) && length(elem) == 1L) {
    return(
      .coerce_chr_list_elems(
        elem,
        elem_expr,
        coerce_function = coerce_function,
        x_arg = x_arg,
        to_arg = to_arg,
        call = call
      )
    )
  }
  elem
}

#' Coerce a quosure element of a list
#'
#' @inheritParams .coerce_chr_list_elem
#' @inheritParams .shared-params
#' @returns The converted value of the quosure, or `elem` unchanged if it wraps
#'   a function and `coerce_function` is `FALSE`.
#' @keywords internal
.coerce_chr_list_quo <- function(
  elem,
  coerce_function,
  x_arg,
  to_arg = NULL,
  call = caller_env()
) {
  value <- rlang::eval_tidy(elem)
  # Leave it in place so it's reported with the other incompatible elements.
  if (is.function(value) && !coerce_function) {
    return(elem)
  }
  .to_chr_impl.quosure(
    elem,
    x_value = value,
    coerce_function = coerce_function,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call
  )
}

#' Convert a function in a list to its name
#'
#' The expression used to create the function is preferred. The function's
#' value is only used when that expression doesn't name it.
#'
#' @param fn (`function`) The list element.
#' @param fn_expr (`any`) The expression used to create `fn`, or `NULL` if
#'   unknown.
#' @inheritParams .shared-params
#' @returns (`character(1)`) The function name.
#' @keywords internal
.chr_from_list_fn <- function(
  fn,
  fn_expr,
  x_arg,
  to_arg = NULL,
  call = caller_env()
) {
  if (rlang::is_call(fn_expr, c("::", ":::"))) {
    return(.chr_from_op_call(fn_expr))
  }
  if (rlang::is_symbol(fn_expr)) {
    return(.chr_from_fn_sym(fn, rlang::as_string(fn_expr)))
  }
  if (rlang::is_call(fn_expr, "function")) {
    # Always errors, even if an identical function has a name somewhere.
    .stop_if_anon_fn(
      fn_expr,
      x_class = object_type(fn),
      x_arg = x_arg,
      to_arg = to_arg,
      call = call
    )
  }
  .chr_from_fn_value(fn, x_arg = x_arg, to_arg = to_arg, call = call)
}

#' Convert a function to its name based on its value
#'
#' @param fn (`function`) The function to convert.
#' @inheritParams .shared-params
#' @returns (`character(1)`) The name of `fn`, or an error if there isn't exactly
#'   one.
#' @keywords internal
.chr_from_fn_value <- function(fn, x_arg, to_arg = NULL, call = caller_env()) {
  fn_names <- .find_fn_names(fn)
  if (length(fn_names) == 1L) {
    return(.chr_from_fn_sym(fn, fn_names))
  }
  if (length(fn_names)) {
    .stop_ambiguous_fn(fn, fn_names, x_arg, to_arg = to_arg, call = call)
  }
  .stop_cant_convert(
    from_class = object_type(fn),
    to_class = "character",
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    additional_msg = c(
      i = "Anonymous functions can't be converted to a string name.",
      i = "No name is bound to this function where it was defined."
    )
  )
}

#' Find the names bound to a function where it was defined
#'
#' Only the function's own environment is searched.
#'
#' @param fn (`function`) The function to look up.
#' @returns (`character`) The matching names. In a namespace, exported names take
#'   priority over internal ones.
#' @keywords internal
.find_fn_names <- function(fn) {
  fn_env <- rlang::fn_env(fn)
  nms <- .safe_binding_names(fn_env)
  matches <- nms[
    vapply(nms, .binding_holds_fn, logical(1), env = fn_env, fn = fn)
  ]
  if (rlang::is_namespace(fn_env)) {
    exported <- intersect(matches, getNamespaceExports(fn_env))
    if (length(exported)) {
      matches <- exported
    }
  }
  sort(matches)
}

#' List the bindings that can be read without running user code
#'
#' Active bindings are never called. Lazy bindings are only forced in package
#' namespaces, where they are how installed functions are loaded.
#'
#' @param env (`environment`) The environment to search.
#' @returns (`character`) The binding names.
#' @keywords internal
.safe_binding_names <- function(env) {
  nms <- rlang::env_names(env)
  nms <- nms[!vapply(nms, bindingIsActive, logical(1), env = env)]
  if (!rlang::is_namespace(env) && length(nms)) {
    nms <- nms[!rlang::env_binding_are_lazy(env, nms)]
  }
  nms
}

#' Check whether a binding holds a specific function
#'
#' @param name (`character(1)`) The binding name.
#' @param env (`environment`) The environment that holds the binding.
#' @param fn (`function`) The function to match.
#' @returns (`logical(1)`) `TRUE` if the binding refers to `fn`. Bindings that
#'   can't be read return `FALSE`.
#' @keywords internal
.binding_holds_fn <- function(name, env, fn) {
  tryCatch(
    identical(rlang::env_get(env, name, inherit = FALSE), fn),
    error = \(cnd) FALSE
  )
}

#' Error because a function has more than one name
#'
#' @param fn (`function`) The function.
#' @param fn_names (`character`) The names bound to `fn`.
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.stop_ambiguous_fn <- function(fn, fn_names, x_arg, to_arg = NULL, call) {
  candidates <- vapply(
    fn_names,
    \(fn_name) .chr_from_fn_sym(fn, fn_name),
    character(1),
    USE.NAMES = FALSE
  )
  .stop_cant_convert(
    from_class = object_type(fn),
    to_class = "character",
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    additional_msg = c(
      x = "The function has more than one name: {.val {candidates}}.",
      i = "Supply a quosure to choose one, such as {.code rlang::quo({candidates[[1]]})}."
    ),
    message_env = rlang::current_env()
  )
}
