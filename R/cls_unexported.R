#' Convert an object to a specific scalar class
#'
#' @inheritParams .shared-params
#' @returns `x` as a scalar of the target class.
#' @keywords internal
.to_cls_scalar <- function(
  x,
  is_rlang_cls_scalar,
  to_cls_fn,
  to_cls_args = list(),
  allow_null = TRUE,
  allow_zero_length = TRUE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  # Extra arguments must reach to_cls_fn() so unused ones are reported.
  if (is_rlang_cls_scalar(x) && !length(to_cls_args)) {
    return(x)
  }

  force(x_arg)
  force(call)
  x <- inject(
    to_cls_fn(
      x,
      allow_null = allow_null,
      !!!to_cls_args,
      x_arg = x_arg,
      to_arg = to_arg,
      call = call,
      x_class = x_class
    )
  )
  .check_scalar(
    x,
    allow_null = allow_null,
    allow_zero_length = allow_zero_length,
    x_arg = x_arg,
    call = call,
    x_class = class(x)
  )
  return(x)
}

#' Stabilize an object of a specific class
#'
#' @inheritParams .shared-params
#' @returns `x` as a vector of the target class with all checks passed.
#' @keywords internal
.stabilize_cls <- function(
  x,
  to_cls_fn,
  ...,
  to_cls_args = list(),
  check_cls_value_fn = NULL,
  check_cls_value_fn_args = list(),
  allow_null = TRUE,
  allow_na = TRUE,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  named = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  force(x_arg)
  force(call)
  x_orig <- x
  x <- inject(
    to_cls_fn(
      x,
      allow_null = allow_null,
      !!!to_cls_args,
      to_arg = to_arg,
      x_arg = x_arg,
      call = call,
      x_class = x_class
    )
  )
  if (is.null(x)) {
    return(x)
  }
  .check_named(x_orig, named = named, x_arg = x_arg, call = call)
  if (!is.null(check_cls_value_fn)) {
    inject(
      check_cls_value_fn(
        x,
        !!!check_cls_value_fn_args,
        x_arg = x_arg,
        call = call
      )
    )
  }
  stabilize_arg(
    x = x,
    ...,
    allow_null = allow_null,
    allow_na = allow_na,
    min_size = min_size,
    max_size = max_size,
    unique = unique,
    x_arg = x_arg,
    call = call,
    x_class = x_class
  )
}

#' Stabilize a scalar object of a specific class
#'
#' @inheritParams .shared-params
#' @returns `x` as a scalar of the target class with all checks passed.
#' @keywords internal
.stabilize_cls_scalar <- function(
  x,
  to_cls_scalar_fn,
  ...,
  to_cls_scalar_args = list(),
  check_cls_value_fn = NULL,
  check_cls_value_fn_args = list(),
  allow_null = FALSE,
  allow_zero_length = FALSE,
  allow_na = TRUE,
  named = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  check_dots_empty0(..., call = call)
  force(x_arg)
  force(call)

  x_orig <- x
  x <- inject(
    to_cls_scalar_fn(
      x,
      allow_null = allow_null,
      allow_zero_length = allow_zero_length,
      !!!to_cls_scalar_args,
      to_arg = to_arg,
      x_arg = x_arg,
      call = call,
      x_class = x_class
    )
  )
  .check_named(x_orig, named = named, x_arg = x_arg, call = call)
  if (!is.null(check_cls_value_fn)) {
    inject(
      check_cls_value_fn(
        x,
        !!!check_cls_value_fn_args,
        x_arg = x_arg,
        call = call
      )
    )
  }
  .check_na(x, allow_na = allow_na, x_arg = x_arg, call = call)
  return(x)
}


#' Check if all elements of a list-like object are ish
#'
#' @inheritParams .shared-params-check
#' @keywords internal
.elements_are_cls_ish <- function(x, are_cls_ish_fn, ...) {
  vapply(
    unname(x),
    function(elem) {
      elem <- unlist(elem)
      rlang::is_scalar_atomic(elem) && are_cls_ish_fn(elem, ..., depth = 2)
    },
    logical(1)
  )
}

#' Convert an object from a factor to a specific class
#'
#' @inheritParams .shared-params
#' @returns `x` converted to the target class.
#' @keywords internal
.to_cls_from_fct <- function(
  x,
  to_cls_fn,
  to_cls_args,
  to_class,
  coerce_factor = TRUE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  coerce_factor <- to_lgl_scalar(coerce_factor, call = call)
  if (coerce_factor) {
    return(
      rlang::inject(
        to_cls_fn(
          as.character(x),
          !!!to_cls_args,
          x_arg = x_arg,
          to_arg = to_arg,
          call = call,
          x_class = x_class
        )
      )
    )
  }
  .stop_cant_convert(
    from_class = x_class,
    to_class = to_class,
    x_arg = x_arg,
    to_arg = to_arg,
    call = call
  )
}

#' Convert an object from a complex to a numeric class
#'
#' @inheritParams .shared-params
#' @returns `x` converted to the target class.
#' @keywords internal
.to_num_from_complex <- function(
  x,
  convert_fn,
  to_type_obj,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  converted <- suppressWarnings(convert_fn(x))
  x_na <- is.na(x)
  failures <- (converted != x & !x_na) | xor(x_na, is.na(converted))
  .check_conversion_failures(
    x = x,
    failures = failures,
    x_class = x_class,
    to = to_type_obj,
    due_to = "non-zero complex components",
    x_arg = x_arg,
    call = call,
    to_arg = to_arg
  )
  return(converted)
}


#' Check list conversion failures and error if any element could not be
#' converted
#'
#' @param valid `(logical)` The `valid` vector returned by a `stbl_lst_to_*` C
#'   routine.
#' @inheritParams .stop_incompatible
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_lst_failures <- function(
  x,
  valid,
  to,
  x_class,
  x_arg,
  call,
  to_arg = NULL
) {
  .check_conversion_failures(
    x = x,
    failures = !valid,
    x_class = x_class,
    to = to,
    due_to = "incompatible element types",
    x_arg = x_arg,
    call = call,
    to_arg = to_arg
  )
}

#' Test for an empty, unclassed list
#'
#' @param x The object to test.
#' @returns `TRUE` if `x` is a zero-length list without a class attribute, else
#'   `FALSE`.
#' @keywords internal
.is_empty_list <- function(x) {
  is.list(x) && !is.object(x) && length(x) == 0L
}

#' Check non-character, non-numeric input for the date/time `are_*_ish()` family
#'
#' The date/time classes accept lists of scalars (checked element-wise, by the
#' type-specific method) and logical `NA`s (which `vctrs::vec_cast()` converts
#' to any type). Anything else is not convertible.
#'
#' @param are_cls_ish_fn `(function)` The `are_*_ish()` function to apply to the
#'   elements of a list.
#' @param are_cls_ish_args `(list)` Named arguments to pass to
#'   `are_cls_ish_fn()` for each element.
#' @inheritParams .shared-params-check
#' @returns A logical vector the same length as `x`, or `FALSE` for input that
#'   isn't a vector (or a nested list).
#' @keywords internal
.are_datetime_ish_default <- function(
  x,
  are_cls_ish_fn,
  are_cls_ish_args = list(),
  depth = 1
) {
  if (!rlang::is_vector(x)) {
    return(FALSE)
  }
  if (is.list(x)) {
    if (depth != 1) {
      return(FALSE)
    }
    return(inject(
      .elements_are_cls_ish(x, are_cls_ish_fn, !!!are_cls_ish_args)
    ))
  }
  is.na(x)
}
