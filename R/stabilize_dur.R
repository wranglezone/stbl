# target class: Period
#' Convert to duration with additional checks
#'
#' Compared to [to_dur()], `stabilize_dur()` checks more details, but is slower.
#' `stabilise_dur()`, `stabilize_duration()`, and `stabilise_duration()` are
#' synonyms of `stabilize_dur()`.
#'
#' `min_value`, `max_value`, and `allowed_values` comparisons rely on
#' lubridate's approximate, nominal lengths for years and months (see
#' [to_dur()]); treat range checks on calendar-aware durations as approximate.
#'
#' @inheritParams to_dur
#' @inheritParams .shared-params
#'
#' @returns The input as a [lubridate::Period-class] vector, or an error
#'   condition with classes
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
#'   .doc_err(c("coerce", "duration"), r"---(when `x` cannot be converted to a duration, including numbers when `treat_number_as = "error"`.)---"),
#'   .doc_err_unique(),
#'   .doc_err_incompatible("duration", "a duration"),
#'   .doc_err_range(),
#'   .doc_err_size(),
#'   .doc_err_named_fn()
#' )
#' ```
#' @family duration functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' stabilize_dur(lubridate::period(day = 1))
#' stabilize_dur("P3Y6M4DT12H30M5S")
#' stabilize_dur(NULL)
#' try(stabilize_dur(NULL, allow_null = FALSE))
#' try(stabilize_dur(c("P1D", NA), allow_na = FALSE))
#' try(stabilize_dur("P"))
#' try(stabilize_dur("P1D", min_value = "P2D"))
#' try(stabilize_dur("P2D", max_value = "P1D"))
stabilize_dur <- function(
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
    to_cls_fn = to_dur,
    to_cls_args = list(treat_number_as = treat_number_as),
    check_cls_value_fn = .check_value_dur,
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
#' @rdname stabilize_dur
stabilise_dur <- stabilize_dur

#' @export
#' @rdname stabilize_dur
stabilize_duration <- stabilize_dur

#' @export
#' @rdname stabilize_dur
stabilise_duration <- stabilize_dur

#' Convert to length-1 duration with additional checks
#'
#' Checks whether a vector can be converted to a length-1
#' [lubridate::Period-class] vector. `stabilize_dur_scalar()` is optimized to
#' check for length-1 duration vectors (compared to [stabilize_dur()] with
#' `max_size = 1`). `stabilise_dur_scalar`, `stabilize_duration_scalar`, and
#' `stabilise_duration_scalar` are synonyms of `stabilize_dur_scalar()`.
#'
#' @inheritParams to_dur
#' @inheritParams .shared-params
#'
#' @returns The input as a length-1 [lubridate::Period-class] vector, or an
#'   error condition with classes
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
#'   .doc_err(c("coerce", "duration"), r"---(when `x` cannot be converted to a duration, including numbers when `treat_number_as = "error"`.)---"),
#'   .doc_err_incompatible("duration", "a duration"),
#'   .doc_err_scalar(),
#'   .doc_err_range(),
#'   .doc_err_named_fn()
#' )
#' ```
#' @family duration functions
#' @family stabilization functions
#' @export
#'
#' @examples
#' stabilize_dur_scalar(lubridate::period(day = 1))
#' stabilize_dur_scalar("P1D")
#' try(stabilize_dur_scalar(c("P1D", "P2D")))
#' try(stabilize_dur_scalar(NULL))
#' stabilize_dur_scalar(NULL, allow_null = TRUE)
stabilize_dur_scalar <- function(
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
    to_cls_scalar_fn = to_dur_scalar,
    to_cls_scalar_args = list(treat_number_as = treat_number_as),
    check_cls_value_fn = .check_value_dur,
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
#' @rdname stabilize_dur_scalar
stabilise_dur_scalar <- stabilize_dur_scalar

#' @export
#' @rdname stabilize_dur_scalar
stabilize_duration_scalar <- stabilize_dur_scalar

#' @export
#' @rdname stabilize_dur_scalar
stabilise_duration_scalar <- stabilize_dur_scalar

#' Check duration values against min, max, and allowed values
#'
#' `min_value`, `max_value`, and `allowed_values` are converted to
#' [lubridate::Period-class] first so that character or numeric bounds are
#' accepted.
#'
#' @inheritParams .shared-params
#' @returns `NULL`, invisibly, if `x` passes all checks.
#' @keywords internal
.check_value_dur <- function(
  x,
  min_value,
  max_value,
  allowed_values = NULL,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  min_value <- to_dur_scalar(min_value, allow_null = TRUE, call = call)
  max_value <- to_dur_scalar(max_value, allow_null = TRUE, call = call)

  # Period comparisons go through lubridate, so they can't use the C range
  # checks in .find_range_failures().
  min_locations <- .find_failures(
    x,
    min_value,
    \(x, bound) !is.na(x) & x < bound
  )
  max_locations <- .find_failures(
    x,
    max_value,
    \(x, bound) !is.na(x) & x > bound
  )

  if (is.null(min_locations) && is.null(max_locations)) {
    allowed_values <- to_dur(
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

  .stbl_abort(
    c(
      .describe_failure_range(
        x,
        min_locations,
        "low",
        min_value,
        x_arg,
        format_value = format
      ),
      .describe_failure_range(
        x,
        max_locations,
        "high",
        max_value,
        x_arg,
        format_value = format
      )
    ),
    subclass = "outside_range",
    call = call,
    message_env = rlang::current_env(),
    locations = sort(unique(c(min_locations, max_locations)))
  )
}
