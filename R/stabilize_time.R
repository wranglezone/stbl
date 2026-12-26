# target class: hms
#' Convert to time-of-day with additional checks
#'
#' Compared to [to_time()], `stabilize_time()` checks more details, but is
#' slower. `stabilise_time()` is a synonym of `stabilize_time()`.
#'
#' @inheritParams to_time
#' @inheritParams .shared-params
#'
#' @returns The input as an [hms::hms()] vector, or an error condition with
#'   classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_allowed_names(),
#'   .doc_err_allowed_values(),
#'   .doc_err_na(),
#'   .doc_err_named(),
#'   .doc_err_null(),
#'   .doc_err(c("coerce", "time"), r"---(when `x` cannot be converted to a time of day, including numbers when `treat_number_as = "error"`.)---"),
#'   .doc_err_unique(),
#'   .doc_err_incompatible("time", "a time of day"),
#'   .doc_err_range(),
#'   .doc_err_size(),
#'   .doc_err_named_fn()
#' )
#' ```
#' @family time functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' stabilize_time(hms::hms(0, 20, 13))
#' stabilize_time("13:20:00Z")
#' stabilize_time(NULL)
#' try(stabilize_time(NULL, allow_null = FALSE))
#' try(stabilize_time(c("13:20:00Z", NA), allow_na = FALSE))
#' try(stabilize_time("13:20:00"))
#' try(stabilize_time("13:20:00Z", min_value = "18:00:00Z"))
#' try(stabilize_time("13:20:00Z", max_value = "06:00:00Z"))
stabilize_time <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  min_value = NULL,
  max_value = NULL,
  allowed_values = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  .stabilize_cls(
    x,
    to_cls_fn = to_time,
    to_cls_args = list(treat_number_as = treat_number_as),
    check_cls_value_fn = .check_value_time,
    check_cls_value_fn_args = list(
      min_value = min_value,
      max_value = max_value,
      allowed_values = allowed_values
    ),
    allow_null = allow_null,
    allow_na = allow_na,
    named = named,
    min_size = min_size,
    max_size = max_size,
    unique = unique,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class,
    ...
  )
}

#' @export
#' @rdname stabilize_time
stabilise_time <- stabilize_time

#' Convert to length-1 time-of-day with additional checks
#'
#' Checks whether a vector can be converted to a length-1 [hms::hms()] vector.
#' `stabilize_time_scalar()` is optimized to check for length-1 time-of-day
#' vectors (compared to [stabilize_time()] with `max_size = 1`).
#' `stabilise_time_scalar` is a synonym of `stabilize_time_scalar()`.
#'
#' @inheritParams to_time
#' @inheritParams .shared-params
#'
#' @returns The input as a length-1 [hms::hms()] vector, or an error condition
#'   with classes
#'
#' ```{r child = "man/rmd/error-classes.md"}
#' ```
#'
#' ```{r, results = "asis", echo = FALSE}
#' .doc_errors(
#'   .doc_err_allowed_names(),
#'   .doc_err_allowed_values(scalar = TRUE),
#'   .doc_err_empty(),
#'   .doc_err_na(),
#'   .doc_err_named(),
#'   .doc_err_null(),
#'   .doc_err(c("coerce", "time"), r"---(when `x` cannot be converted to a time of day, including numbers when `treat_number_as = "error"`.)---"),
#'   .doc_err_incompatible("time", "a time of day"),
#'   .doc_err_scalar(),
#'   .doc_err_range(),
#'   .doc_err_named_fn()
#' )
#' ```
#' @family time functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' stabilize_time_scalar(hms::hms(0, 20, 13))
#' stabilize_time_scalar("13:20:00Z")
#' try(stabilize_time_scalar(c("13:20:00Z", "14:20:00Z")))
#' try(stabilize_time_scalar(NULL))
#' stabilize_time_scalar(NULL, allow_null = TRUE)
stabilize_time_scalar <- function(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  allow_null = FALSE,
  allow_zero_length = FALSE,
  allow_na = TRUE,
  named = NULL,
  min_value = NULL,
  max_value = NULL,
  allowed_values = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
) {
  .stabilize_cls_scalar(
    x,
    to_cls_scalar_fn = to_time_scalar,
    to_cls_scalar_args = list(treat_number_as = treat_number_as),
    check_cls_value_fn = .check_value_time,
    check_cls_value_fn_args = list(
      min_value = min_value,
      max_value = max_value,
      allowed_values = allowed_values
    ),
    allow_null = allow_null,
    allow_zero_length = allow_zero_length,
    allow_na = allow_na,
    named = named,
    to_arg = to_arg,
    x_arg = x_arg,
    call = call,
    x_class = x_class,
    ...
  )
}

#' @export
#' @rdname stabilize_time_scalar
stabilise_time_scalar <- stabilize_time_scalar

#' Check time-of-day values against min, max, and allowed values
#'
#' `min_value`, `max_value`, and `allowed_values` are converted to [hms::hms()]
#' first so that character or numeric bounds are accepted.
#'
#' @inheritParams .shared-params
#' @returns `NULL`, invisibly, if `x` passes all checks.
#' @keywords internal
.check_value_time <- function(
  x,
  min_value,
  max_value,
  allowed_values = NULL,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  min_value <- to_time_scalar(min_value, allow_null = TRUE, call = call)
  max_value <- to_time_scalar(max_value, allow_null = TRUE, call = call)

  .check_range(
    x,
    min_value = min_value,
    max_value = max_value,
    format_value = format,
    x_arg = x_arg,
    call = call
  )
  allowed_values <- to_time(
    allowed_values,
    allow_null = TRUE,
    call = call
  )
  .check_allowed_values(
    x,
    allowed_values = allowed_values,
    x_arg = x_arg,
    call = call
  )
  invisible(NULL)
}
