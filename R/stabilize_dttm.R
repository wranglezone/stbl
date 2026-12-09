#' Convert to date-time with additional checks
#'
#' Compared to [to_dttm()], `stabilize_dttm()` checks more details, but is
#' slower. `stabilise_dttm()`, `stabilize_datetime()`, `stabilise_dttm()`,
#' `stabilize_datetime()`, and `stabilise_datetime()` are synonyms of
#' `stabilize_dttm()`.
#'
#' @inheritParams .shared-params
#'
#' @returns The input as a [base::POSIXct] vector, or an error condition with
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
#'   .doc_err_tz(),
#'   .doc_err_coerce("datetime", extra = r"---(, including numbers when `treat_number_as = "error"`)---"),
#'   .doc_err_unique(),
#'   .doc_err_incompatible("datetime"),
#'   .doc_err_range(),
#'   .doc_err_size(),
#'   .doc_err_named_fn()
#' )
#' ```
#' @family datetime functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' stabilize_dttm(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
#' stabilize_dttm("2024-01-01T12:00:00Z")
#' stabilize_dttm(NULL)
#' try(stabilize_dttm(NULL, allow_null = FALSE))
#' try(stabilize_dttm(
#'   c("2024-01-01T12:00:00Z", NA),
#'   allow_na = FALSE
#' ))
#' stabilize_dttm("2024-01-01 12:00:00")
#' try(stabilize_dttm(
#'   "2024-01-01T12:00:00Z",
#'   min_value = "2024-06-01T00:00:00Z"
#' ))
#' try(stabilize_dttm(
#'   "2024-12-01T00:00:00Z",
#'   max_value = "2024-06-01T00:00:00Z"
#' ))
stabilize_dttm <- function(
  x,
  ...,
  tz = "UTC",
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
  accepted_datetime_formats = locale_datetime_formats(),
  x_arg = caller_arg(x),
  call = caller_env(),
  x_class = object_type(x)
) {
  .stabilize_cls(
    x,
    to_cls_fn = to_dttm,
    to_cls_args = list(
      tz = tz,
      treat_number_as = treat_number_as,
      accepted_datetime_formats = accepted_datetime_formats
    ),
    check_cls_value_fn = .check_value_dttm,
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
    x_arg = x_arg,
    call = call,
    x_class = x_class,
    ...
  )
}

#' @export
#' @rdname stabilize_dttm
stabilise_dttm <- stabilize_dttm

#' @export
#' @rdname stabilize_dttm
stabilize_datetime <- stabilize_dttm

#' @export
#' @rdname stabilize_dttm
stabilise_datetime <- stabilize_dttm

#' Convert to length-1 date-time with additional checks
#'
#' Checks whether a vector can be converted to a length-1 [base::POSIXct]
#' vector. `stabilize_dttm_scalar()` is optimized to check for length-1
#' date-time vectors (compared to [stabilize_dttm()] with `max_size = 1`).
#' `stabilise_dttm_scalar` are synonyms of `stabilize_dttm_scalar()`.
#'
#' @inheritParams .shared-params
#' @inheritParams to_dttm
#'
#' @returns The input as a length-1 [base::POSIXct] vector, or an error
#'   condition with classes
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
#'   .doc_err_tz(),
#'   .doc_err_coerce("datetime", extra = r"---(, including numbers when `treat_number_as = "error"`)---"),
#'   .doc_err_incompatible("datetime"),
#'   .doc_err_scalar(),
#'   .doc_err_range(),
#'   .doc_err_named_fn()
#' )
#' ```
#' @family datetime functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' stabilize_dttm_scalar(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
#' stabilize_dttm_scalar("2024-01-01T12:00:00Z")
#' try(stabilize_dttm_scalar(c(
#'   "2024-01-01T12:00:00Z",
#'   "2024-01-02T12:00:00Z"
#' )))
#' try(stabilize_dttm_scalar(NULL))
#' stabilize_dttm_scalar(NULL, allow_null = TRUE)
stabilize_dttm_scalar <- function(
  x,
  ...,
  tz = "UTC",
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  allow_null = FALSE,
  allow_zero_length = FALSE,
  allow_na = TRUE,
  named = NULL,
  min_value = NULL,
  max_value = NULL,
  allowed_values = NULL,
  accepted_datetime_formats = locale_datetime_formats(),
  x_arg = caller_arg(x),
  call = caller_env(),
  x_class = object_type(x)
) {
  .stabilize_cls_scalar(
    x,
    to_cls_scalar_fn = to_dttm_scalar,
    to_cls_scalar_args = list(
      tz = tz,
      treat_number_as = treat_number_as,
      accepted_datetime_formats = accepted_datetime_formats
    ),
    check_cls_value_fn = .check_value_dttm,
    check_cls_value_fn_args = list(
      min_value = min_value,
      max_value = max_value,
      allowed_values = allowed_values
    ),
    allow_null = allow_null,
    allow_zero_length = allow_zero_length,
    allow_na = allow_na,
    named = named,
    x_arg = x_arg,
    call = call,
    x_class = x_class,
    ...
  )
}

#' @export
#' @rdname stabilize_dttm_scalar
stabilise_dttm_scalar <- stabilize_dttm_scalar

#' @export
#' @rdname stabilize_dttm_scalar
stabilize_datetime_scalar <- stabilize_dttm_scalar

#' @export
#' @rdname stabilize_dttm_scalar
stabilise_datetime_scalar <- stabilize_dttm_scalar

#' Check date-time values against min, max, and allowed values
#'
#' Base R has no C-level range routines for [base::POSIXct] as it does for
#' double, so the comparisons are performed in plain R. `min_value`,
#' `max_value`, and `allowed_values` are converted to [base::POSIXct] first so
#' that character or numeric bounds are accepted.
#'
#' @inheritParams .shared-params
#' @returns `NULL`, invisibly, if `x` passes all checks.
#' @keywords internal
.check_value_dttm <- function(
  x,
  min_value,
  max_value,
  allowed_values = NULL,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  min_value <- to_dttm_scalar(min_value, allow_null = TRUE, call = call)
  max_value <- to_dttm_scalar(max_value, allow_null = TRUE, call = call)

  not_na <- !is.na(x)
  min_failures <- if (!is.null(min_value)) not_na & x < min_value
  max_failures <- if (!is.null(max_value)) not_na & x > max_value

  if (!any(min_failures) && !any(max_failures)) {
    allowed_values <- to_dttm(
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
    return(invisible(NULL))
  }

  min_msg <- .describe_failure_dttm_value(
    x,
    failures = min_failures,
    direction = "low",
    target_value = min_value,
    x_arg = x_arg
  )
  max_msg <- .describe_failure_dttm_value(
    x,
    failures = max_failures,
    direction = "high",
    target_value = max_value,
    x_arg = x_arg
  )
  locations <- sort(unique(c(
    if (!is.null(min_failures)) which(min_failures),
    if (!is.null(max_failures)) which(max_failures)
  )))
  .stbl_abort(
    c(min_msg, max_msg),
    subclass = "outside_range",
    call = call,
    message_env = rlang::current_env(),
    locations = locations
  )
}

#' Describe a date-time value validation failure
#'
#' @param x `(POSIXct)` The vector being checked.
#' @param failures `(logical)` Which elements failed the check.
#' @param direction `(character)` One of `"low"` or `"high"`.
#' @param target_value `(POSIXct)` The value against which `x` is being
#'   compared.
#' @inheritParams .shared-params
#' @returns A named character vector for [.stbl_abort()], or `NULL`.
#' @keywords internal
.describe_failure_dttm_value <- function(
  x,
  failures,
  direction,
  target_value,
  x_arg
) {
  if (is.null(failures) || !any(failures)) {
    return(NULL)
  }
  direction_sign <- if (direction == "low") ">" else "<"
  msg_main <- format_inline(
    "{.arg {x_arg}} must be {direction_sign}= {format(target_value, usetz = TRUE)}."
  )
  failure_locations <- which(failures)
  # Format explicitly (with the time zone) so cli reports readable date-times
  # rather than their numeric (seconds-since-epoch) representation.
  failure_values <- format(x[failure_locations], usetz = TRUE)
  if (length(x) == 1) {
    return(c(
      msg_main,
      "x" = format_inline("{.val {failure_values}} is too {direction}.")
    ))
  }
  n_failures <- length(failure_locations)
  c(
    msg_main,
    "i" = glue("Some values are too {direction}."),
    "x" = format_inline("{qty(n_failures)}Location{?s}: {failure_locations}"),
    "x" = format_inline("{qty(n_failures)}Value{?s}: {failure_values}")
  )
}
