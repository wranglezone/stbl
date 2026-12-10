#' A wrapper for `glue::glue` with bracket delimiters
#'
#' @param ... Arguments passed on to [glue::glue()]. Usually expects unnamed
#'   arguments but named arguments other than `.envir`, `.open`, and `.close`
#'   are acceptable.
#' @param env The environment in which to evaluate the expressions.
#' @returns A character string with evaluated expressions.
#' @keywords internal
.glue2 <- function(..., env = caller_env()) {
  glue(..., .envir = env, .open = "[", .close = "]")
}

#' Escape curly braces for safe printing with cli
#'
#' @param msg `(character)` The messages to escape.
#' @returns The messages with curly braces escaped.
#' @keywords internal
.cli_escape <- function(msg) {
  msg <- gsub("{", "{{", msg, fixed = TRUE)
  gsub("}", "}}", msg, fixed = TRUE)
}

#' Wrap text in cli markup
#'
#' @param x `(character)` The string to wrap.
#' @param tag `(character)` The cli class to apply (e.g., "val", "var").
#' @returns A character vector the same length as `x` with cli markup.
#' @keywords internal
.cli_mark <- function(x, tag) {
  paste0("{.", tag, " ", x, "}")
}

#' NULL-coalescing-like operator
#'
#' If the left-hand side is not `NULL`, returns the right-hand side. Otherwise,
#' returns `NULL`. This is useful for guarding expressions that should only be
#' executed if a value is not `NULL`. Meant to be similar to the `%||%` operator
#' (which returns `y` if `x` is `NULL`).
#'
#' @param x The object to check for `NULL`.
#' @param y The value to return if `x` is not `NULL`.
#'
#' @returns `NULL` or the value of `y`.
#' @keywords internal
`%&&%` <- function(x, y) {
  if (is.null(x)) {
    NULL
  } else {
    y
  }
}

#' Safely find failure locations in a vector
#'
#' @param x The vector to check.
#' @param check_value The value to check against (e.g., a regex pattern). If
#'   `NULL`, the check is skipped.
#' @param check_fn The function to use for checking.
#' @returns An integer vector of failure locations, or `NULL` if there are no
#'   failures or the check is skipped.
#' @keywords internal
.find_failures <- function(x, check_value, check_fn) {
  failures <- check_value %&&% check_fn(x, check_value)

  if (any(failures)) {
    return(which(failures))
  }

  return(NULL)
}

#' Find out-of-range elements of a numeric-like vector
#'
#' Date, POSIXct, and hms vectors are doubles (or integers) underneath, so the
#' C range checks used for doubles can be reused. This avoids S3 `Ops` dispatch
#' on every comparison. As in [.check_value_dbl()], `NA` values and an `NA`
#' bound never fail.
#'
#' @param x A numeric, [base::Date], [base::POSIXct], or [hms::hms()] vector.
#' @param bound A length-1 vector of the same class as `x`, or `NULL`. If
#'   `NULL`, the check is skipped.
#' @param direction `(character(1))` Either `"low"` (fail when `x < bound`) or
#'   `"high"` (fail when `x > bound`).
#' @param exclusive `(logical(1))` Does `bound` itself also fail?
#' @inheritParams .shared-params
#' @returns An integer vector of failure locations, or `NULL` if there are no
#'   failures or the check is skipped.
#' @keywords internal
.find_range_failures <- function(
  x,
  bound,
  direction = c("low", "high"),
  exclusive = FALSE,
  call = caller_env()
) {
  bound %&&%
    .Call(
      stbl_check_range_dbl,
      unclass(x),
      as.double(unclass(bound)),
      rlang::arg_match0(direction, c("low", "high"), error_call = call),
      exclusive
    )
}

#' Check that values are within numeric-like bounds
#'
#' Finds the elements of `x` that fall outside any of the supplied bounds and,
#' if there are any, aborts with an `outside_range` error that describes every
#' failing bound. Date, POSIXct, and hms vectors are compared as doubles through
#' [.find_range_failures()]. Callers are responsible for converting the bounds
#' to the class of `x` first.
#'
#' @param x A numeric, [base::Date], [base::POSIXct], or [hms::hms()] vector.
#' @param min_value,max_value Length-1 inclusive bounds of the same class as
#'   `x`, or `NULL` to skip that bound.
#' @param exclusive_min_value,exclusive_max_value Length-1 exclusive bounds of
#'   the same class as `x`, or `NULL` to skip that bound.
#' @param format_value `(function)` Converts a vector of the class of `x` to
#'   the representation shown in error messages (for example,
#'   [base::as.character()]). The default shows values as they are.
#' @inheritParams .shared-params
#' @returns `NULL`, invisibly, if `x` is within every bound.
#' @keywords internal
.check_range <- function(
  x,
  min_value = NULL,
  max_value = NULL,
  exclusive_min_value = NULL,
  exclusive_max_value = NULL,
  format_value = identity,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  min_locations <- .find_range_failures(x, min_value, "low", call = call)
  max_locations <- .find_range_failures(x, max_value, "high", call = call)
  exclusive_min_locations <- .find_range_failures(
    x,
    exclusive_min_value,
    "low",
    exclusive = TRUE,
    call = call
  )
  exclusive_max_locations <- .find_range_failures(
    x,
    exclusive_max_value,
    "high",
    exclusive = TRUE,
    call = call
  )
  locations <- c(
    min_locations,
    max_locations,
    exclusive_min_locations,
    exclusive_max_locations
  )
  if (is.null(locations)) {
    return(invisible(NULL))
  }
  msgs <- c(
    .describe_failure_range(
      x,
      min_locations,
      "low",
      min_value,
      x_arg,
      format_value = format_value
    ),
    .describe_failure_range(
      x,
      max_locations,
      "high",
      max_value,
      x_arg,
      format_value = format_value
    ),
    .describe_failure_range(
      x,
      exclusive_min_locations,
      "low",
      exclusive_min_value,
      x_arg,
      exclusive = TRUE,
      format_value = format_value
    ),
    .describe_failure_range(
      x,
      exclusive_max_locations,
      "high",
      exclusive_max_value,
      x_arg,
      exclusive = TRUE,
      format_value = format_value
    )
  )
  .stbl_abort(
    msgs,
    subclass = "outside_range",
    call = call,
    message_env = rlang::current_env(),
    locations = sort(unique(locations))
  )
}

#' Describe a range check failure
#'
#' @param x The vector being checked.
#' @param failure_locations `(integer)` Indices where the check failed, or
#'   `NULL` if it didn't fail.
#' @param direction `(character(1))` One of `"low"` or `"high"`.
#' @param target_value The bound against which `x` is being compared.
#' @param exclusive `(logical(1))` Is this an exclusive (strict) bound? When
#'   `TRUE`, values equal to `target_value` fail the check, and the comparison
#'   operator in the error message omits `=`.
#' @param format_value `(function)` Converts a vector of the class of `x` to
#'   the representation shown in the message. Use it so cli reports readable
#'   values rather than the underlying numbers of date-like classes.
#' @inheritParams .shared-params
#' @returns A named character vector for [.stbl_abort()], or `NULL`.
#' @keywords internal
.describe_failure_range <- function(
  x,
  failure_locations,
  direction,
  target_value,
  x_arg,
  exclusive = FALSE,
  format_value = identity
) {
  if (is.null(failure_locations)) {
    return(NULL)
  }
  direction_sign <- if (direction == "low") ">" else "<"
  equality_sign <- if (exclusive) "" else "="
  target_text <- format_value(target_value)
  msg_main <- format_inline(
    "{.arg {x_arg}} must be {direction_sign}{equality_sign} {target_text}."
  )
  failure_values <- format_value(x[failure_locations])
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

#' Copy names onto a converted object
#'
#' Many base conversions drop names. Names are copied from `from` only when `x`
#' has none and the lengths match.
#'
#' @param x The converted object.
#' @param from The object as supplied by the user.
#' @returns `x`, with the names of `from` if they apply.
#' @keywords internal
.copy_names <- function(x, from) {
  nms <- names(from)
  if (is.null(nms) || !is.null(names(x)) || length(x) != length(from)) {
    return(x)
  }
  names(x) <- nms
  x
}

#' Convert to character, keeping names
#'
#' @param x The object (usually a factor) to convert.
#' @returns `as.character(x)`, with the names of `x`.
#' @keywords internal
.as_chr_named <- function(x) {
  .copy_names(as.character(x), x)
}
