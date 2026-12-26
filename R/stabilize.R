#' Convert a value to a target type with additional checks
#'
#' `stabilize()` converts `x` to the type of `.to` and checks the result,
#' dispatching on the class of `.to` to the appropriate `stabilize_*()`
#' function. Compared to [to()], it checks more details, but is slower.
#' `stabilise()` is a synonym of `stabilize()`.
#'
#' @param ... Arguments for converting and checking `x`, which depend on `.to`.
#'   See Details.
#' @param allow_na (`logical(1)`) Are NA values ok? Ignored when `.to` is
#'   `NULL`.
#' @param named Controls the names of `x`, as in [stabilize_arg()]. For data
#'   frame targets, these are the column names. For list targets, it is instead
#'   passed to the `.named` argument of [stabilize_lst()], which controls which
#'   elements without their own specification are allowed (for example, `TRUE`
#'   allows any, rather than requiring names).
#' @param min_size (`integer(1)`) The minimum size of `x`, as measured by
#'   [vctrs::vec_size()].
#' @param max_size (`integer(1)`) The maximum size of `x`, as measured by
#'   [vctrs::vec_size()].
#' @param unique (`logical(1)`) Should all elements in `x` be distinct? For data
#'   frame targets, rows must be distinct.
#' @inheritParams to
#' @inheritParams .shared-params
#'
#' @returns `x` converted to the type of `.to`, or an error condition with
#'   classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_allowed_names(),
#'   .doc_err_named(),
#'   .doc_err_named_fn(),
#'   .doc_err_size(),
#'   .doc_err("duplicate_elements", "when `unique = TRUE` and duplicates are present."),
#'   .doc_err("too_few_rows", "when `.to` is a data frame and `x` has fewer than `min_size` rows."),
#'   .doc_err("too_many_rows", "when `.to` is a data frame and `x` has more than `max_size` rows."),
#'   .doc_err_tz("`.to` is a [base::Date] or [base::POSIXct]"),
#'   .doc_err("bad_na", "when `allow_na = FALSE` and `.to` is a list or data frame."),
#'   .doc_err("bad_null", "when `x` is `NULL` and `allow_null = FALSE`."),
#'   .doc_err("cant_check_na", "when `allow_na = FALSE` and `x` can't be checked for `NA` values."),
#'   .doc_err("cant_check_size", "when `min_size` or `max_size` is supplied and `x` has no size (for example, a function)."),
#'   .doc_err("cant_check_unique", "when `unique = TRUE` and `x` can't be checked for duplicates (for example, a function)."),
#'   .doc_err(c("coerce", "*"), "(where `*` is the class of `.to`) when the class of `.to` has no corresponding `to_*()` function and [vctrs::vec_cast()] cannot convert `x` to `.to`."),
#'   .doc_err_other("The failure classes documented for the `stabilize_*()` function corresponding to the class of `.to` (for example [stabilize_int()] for `.to = integer()`), or for [to_fn()] when `.to` is a function and [stabilize_arg()] when the class of `.to` has no corresponding `stabilize_*()` function.")
#' )
#' ```
#'
#' @details
#' The arguments you can supply in `...` depend on the class of `.to`. For most
#' targets, they are the other arguments of the corresponding `stabilize_*()`
#' function (for example, [stabilize_int()] for `.to = integer()`). For any
#' other target (including functions, matrices, and tibbles), you can use the
#' arguments that [to()] accepts for that target (for example, `definition_env`
#' from [to_fn()] when `.to` is a function).
#'
#' For list and data frame targets, named arguments that aren't otherwise
#' recognized are treated as element or column specifications. To specify an
#' element or column that shares its name with an argument of `stabilize()`
#' (such as `unique`), use [stabilize_lst()] or [stabilize_df()] directly. For
#' other targets, arguments that can't be used are an error. When `.to` is
#' `NULL`, `...` must be empty.
#'
#' @family character functions
#' @family double functions
#' @family integer functions
#' @family logical functions
#' @family factor functions
#' @family function functions
#' @family list functions
#' @family data frame functions
#' @family date functions
#' @family datetime functions
#' @family time functions
#' @family duration functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' stabilize("1", integer(), min_value = 0)
#' stabilize(c("a", "b"), factor(levels = c("a", "b", "c")))
#' stabilize("2024-01-01", as.Date("2024-01-01"))
#' try(stabilize("abc", character(), max_characters = 2))
#' try(stabilize(c(1, NA), double(), allow_na = FALSE))
stabilize <- function(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  UseMethod("stabilize", .to)
}

#' @export
#' @rdname stabilize
stabilise <- stabilize

#' @export
#' @rdname stabilize
stabilize.character <- function(
  x,
  .to,
  ...,
  coerce_function = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  x_quo <- rlang::enquo(x)
  # Both defaults describe `x`, so evaluate them before replacing it.
  force(x_arg)
  force(x_class)
  x <- .prepare_chr_input(
    x,
    x_quo,
    coerce_function = coerce_function,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call
  )
  stabilize_chr(
    x,
    ...,
    coerce_function = coerce_function,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname stabilize
stabilize.double <- function(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  stabilize_dbl(
    x,
    ...,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname stabilize
stabilize.integer <- function(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  stabilize_int(
    x,
    ...,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname stabilize
stabilize.logical <- function(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  stabilize_lgl(
    x,
    ...,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname stabilize
stabilize.factor <- function(
  x,
  .to,
  ...,
  levels = NULL,
  ordered = is.ordered(x) || is.ordered(.to),
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  levels <- levels %||% levels(.to)
  stabilize_fct(
    x,
    ...,
    levels = levels,
    ordered = ordered,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname stabilize
stabilize.Date <- function(
  x,
  .to,
  ...,
  tz = resolve_tz(.to),
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  stabilize_date(
    x,
    ...,
    tz = tz,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname stabilize
stabilize.POSIXct <- function(
  x,
  .to,
  ...,
  tz = resolve_tz(.to),
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  stabilize_dttm(
    x,
    ...,
    tz = tz,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname stabilize
stabilize.hms <- function(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  stabilize_time(
    x,
    ...,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname stabilize
stabilize.Period <- function(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  stabilize_dur(
    x,
    ...,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname stabilize
stabilize.list <- function(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  # Subclasses of list (e.g. vctrs_list_of) are not stbl targets.
  if (!identical(class(.to), "list")) {
    return(stabilize.default(
      x,
      .to,
      ...,
      allow_null = allow_null,
      allow_na = allow_na,
      named = named,
      min_size = min_size,
      max_size = max_size,
      unique = unique,
      x_arg = x_arg,
      to_arg = to_arg,
      call = call,
      x_class = x_class
    ))
  }
  force(x_arg)
  force(x_class)
  result <- .inject_supplied(
    stabilize_lst,
    .x = x,
    ...,
    .allow_null = allow_null,
    .x_arg = x_arg,
    .to_arg = to_arg,
    .call = call,
    .x_class = x_class,
    .supplied = list(
      .named = named,
      .min_size = min_size,
      .max_size = max_size,
      .unique = if (!isFALSE(unique)) unique
    )
  )
  # stabilize_lst() has no NA check of its own.
  .check_na(result, allow_na = allow_na, x_arg = x_arg, call = call)
  result
}

#' @export
#' @rdname stabilize
stabilize.data.frame <- function(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  # Subclasses of data.frame (e.g. tibble) are not stbl targets.
  if (!identical(class(.to), "data.frame")) {
    return(stabilize.default(
      x,
      .to,
      ...,
      allow_null = allow_null,
      allow_na = allow_na,
      named = named,
      min_size = min_size,
      max_size = max_size,
      unique = unique,
      x_arg = x_arg,
      to_arg = to_arg,
      call = call,
      x_class = x_class
    ))
  }
  force(x_arg)
  force(x_class)
  result <- .inject_supplied(
    stabilize_df,
    .x = x,
    ...,
    .allow_null = allow_null,
    .x_arg = x_arg,
    .to_arg = to_arg,
    .call = call,
    .x_class = x_class,
    .supplied = list(
      .named = named,
      .min_rows = min_size,
      .max_rows = max_size,
      .unique = if (!isFALSE(unique)) unique
    )
  )
  # stabilize_df() has no NA check of its own.
  .check_na(result, allow_na = allow_na, x_arg = x_arg, call = call)
  result
}

#' @export
#' @rdname stabilize
stabilize.array <- function(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  # Matrices and arrays are not stbl targets.
  stabilize.default(
    x,
    .to,
    ...,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
}

#' @export
#' @rdname stabilize
stabilize.NULL <- function(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  check_dots_empty0(..., call = call)
  .to_null(x, allow_null = allow_null, x_arg = x_arg, call = call)
}

#' @export
#' @rdname stabilize
stabilize.default <- function(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
) {
  force(x_arg)
  force(x_class)
  # Also catches any to() method without a hand-off here.
  x <- to(
    x,
    .to,
    ...,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call,
    x_class = x_class
  )
  stabilize_arg(
    x,
    allow_null = allow_null,
    allow_na = allow_na,
    named = named,
    min_size = min_size,
    max_size = max_size,
    unique = unique,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' Call a function, adding only the arguments that were supplied
#'
#' Omitting `NULL` values lets the same argument still arrive through `...`
#' under its dot-prefixed name.
#'
#' @param fn `(function)` The function to call.
#' @param ... Arguments that are always passed to `fn`.
#' @param .supplied `(list)` Named arguments to pass to `fn` if not `NULL`.
#' @returns The result of `fn`.
#' @keywords internal
.inject_supplied <- function(fn, ..., .supplied) {
  rlang::inject(fn(..., !!!Filter(Negate(is.null), .supplied)))
}
