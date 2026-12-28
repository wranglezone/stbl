#' Check for NA values
#'
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_na <- function(
  x,
  allow_na = TRUE,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  allow_na <- to_lgl_scalar(allow_na, call = call)
  if (allow_na) {
    return(invisible(NULL))
  }

  # A function can't be NA, and is.na() warns on one.
  if (is.function(x)) {
    return(invisible(NULL))
  }

  failures <- .replace_non_stbl_error(
    is.na(x),
    .stop_must,
    msg = "must support checking for {.code NA} values.",
    x_arg = x_arg,
    call = call,
    subclass = "cant_check_na"
  )
  if (any(failures)) {
    if (is.data.frame(x)) {
      .abort_na_df(failures, x_arg = x_arg, call = call)
    }
    locations <- which(failures)
    .stop_must(
      msg = "must not contain NA values.",
      x_arg = x_arg,
      additional_msg = c("*" = "NA locations: {locations}"),
      call = call,
      subclass = "bad_na",
      message_env = rlang::current_env(),
      locations = locations
    )
  }
  return(invisible(NULL))
}

#' Abort because a data frame contains NA values
#'
#' Matrix indices are confusing for data frames, so locations are reported by
#' column and row.
#'
#' @param failures `(logical matrix)` The result of `is.na()` on a data frame.
#' @inheritParams .shared-params
#' @returns Does not return; always signals an error.
#' @keywords internal
.abort_na_df <- function(failures, x_arg, call) {
  cols <- which(colSums(failures) > 0L)
  col_names <- names(cols)
  locations <- lapply(cols, function(col) which(failures[, col]))
  names(locations) <- col_names
  na_msgs <- vapply(
    seq_along(cols),
    function(i) {
      col_name <- col_names[[i]]
      rows <- as.character(locations[[i]])
      format_inline("Column {.val {col_name}}: row{?s} {rows}")
    },
    character(1)
  )
  names(na_msgs) <- rep("*", length(na_msgs))
  .stop_must(
    msg = "must not contain NA values.",
    x_arg = x_arg,
    additional_msg = na_msgs,
    call = call,
    subclass = "bad_na",
    message_env = rlang::current_env(),
    locations = locations
  )
}

#' Check the size of an object
#'
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_size <- function(
  x,
  min_size,
  max_size,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  if (is.null(min_size) && is.null(max_size)) {
    return(invisible(NULL))
  }

  min_size <- to_int_scalar(min_size, allow_null = TRUE, call = call)
  max_size <- to_int_scalar(max_size, allow_null = TRUE, call = call)
  .check_x_no_more_than_y(min_size, max_size, call = call)

  x_size <- .replace_non_stbl_error(
    vctrs::vec_size(x),
    .stop_must,
    msg = "must have a size to check against {.arg min_size} or {.arg max_size}.",
    x_arg = x_arg,
    call = call,
    subclass = "cant_check_size"
  )

  min_ok <- is.null(min_size) || x_size >= min_size
  max_ok <- is.null(max_size) || x_size <= max_size

  if (min_ok && max_ok) {
    return(invisible(NULL))
  }

  if (max_ok) {
    .stop_must(
      msg = "must have size >= {min_size}.",
      x_arg = x_arg,
      additional_msg = c(x = "{x_size} is too small."),
      call = call,
      subclass = "size_too_small",
      message_env = rlang::current_env()
    )
  }

  .stop_must(
    msg = "must have size <= {max_size}.",
    x_arg = x_arg,
    additional_msg = c(x = "{x_size} is too big."),
    call = call,
    subclass = "size_too_large",
    message_env = rlang::current_env()
  )
}

#' Check that all elements are unique
#'
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_unique <- function(
  x,
  unique = FALSE,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  unique <- to_lgl_scalar(unique, call = call)
  if (!unique || !length(x)) {
    return(invisible(NULL))
  }

  # base::duplicated() silently mishandles some S4 vector classes (e.g.
  # lubridate's Period): is.atomic() reports TRUE for them, which sends
  # duplicated() down a primitive fast path that only looks at the object's
  # `.Data` slot, ignoring its other slots. vec_duplicate_id() compares full
  # vctrs identity instead, so this gives the same result as duplicated()
  # (only later occurrences are flagged) but works for every vector type. In
  # contrast, vctrs::vec_duplicate_detect() reports all duplicated values, not
  # just the second and subsequent repetitions.
  duplicate_ids <- .replace_non_stbl_error(
    vctrs::vec_duplicate_id(x),
    .stop_must,
    msg = "must support checking for duplicate elements.",
    x_arg = x_arg,
    call = call,
    subclass = "cant_check_unique"
  )
  locations <- which(duplicate_ids != seq_along(duplicate_ids))
  if (!length(locations)) {
    return(invisible(NULL))
  }

  # Convert to character so cli treats the substitution's *length* (not its
  # numeric value) as the pluralization quantity; a numeric substitution used
  # for pluralization must have length 1.
  location_chrs <- as.character(locations)
  additional_msg <- c(
    x = "Duplicate location{?s}: {location_chrs}"
  )
  if (is.atomic(x)) {
    duplicate_value_chrs <- as.character(x[locations])
    additional_msg <- c(
      additional_msg,
      x = "Duplicate value{?s}: {duplicate_value_chrs}"
    )
  }
  .stop_must(
    "must contain unique elements.",
    x_arg = x_arg,
    additional_msg = additional_msg,
    call = call,
    subclass = "duplicate_elements",
    message_env = rlang::current_env(),
    locations = locations
  )
}

#' Check if an object is a scalar
#'
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_scalar <- function(
  x,
  allow_null = TRUE,
  allow_zero_length = TRUE,
  x_arg = caller_arg(x),
  call = caller_env(),
  x_class = object_type(x)
) {
  subclass <- "non_scalar"
  if (!length(x)) {
    if (is.null(x)) {
      return(invisible(
        .to_null(x, allow_null = allow_null, x_arg = x_arg, call = call)
      ))
    } else {
      allow_zero_length <- to_lgl_scalar(
        allow_zero_length,
        call = call
      )
      if (allow_zero_length) {
        return(invisible(NULL)) # nocov (may not be possible to get here)
      }
      x_class <- paste(x_class, "(non-empty)")
      subclass <- "bad_empty"
    }
  }

  if (is_scalar_vector(x)) {
    return(invisible(NULL))
  }

  x_size <- vctrs::vec_size(x)

  .stop_must(
    "must be a single {.cls {x_class}}.",
    x_arg = x_arg,
    call = call,
    additional_msg = c(x = "{.arg {x_arg}} has {no(x_size)} values."),
    subclass = subclass,
    message_env = rlang::current_env()
  )
}

#' Check that one value is not greater than another
#'
#' @param y The value to compare against.
#' @param y_arg (`character(1)`) The name of the `y` value to use in error
#'   messages.
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_x_no_more_than_y <- function(
  x,
  y,
  x_arg = caller_arg(x),
  y_arg = caller_arg(y),
  call = caller_env()
) {
  if (!is.null(x) && !is.null(y) && x > y) {
    .stbl_abort(
      message = c(
        "{.arg {x_arg}} can't be larger than {.arg {y_arg}}.",
        "*" = "{.arg {x_arg}} = {x}",
        "*" = "{.arg {y_arg}} = {y}"
      ),
      call = call,
      subclass = "size_x_vs_y",
      message_env = rlang::current_env()
    )
  }
}

#' Check for conversion failures and stop if any are found
#'
#' @param failures `(logical)` A logical vector where `TRUE` indicates a
#'   conversion failure.
#' @inheritParams .stop_incompatible
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_conversion_failures <- function(
  x,
  failures,
  x_class,
  to,
  due_to,
  x_arg,
  call,
  to_arg = NULL
) {
  if (any(failures)) {
    .stop_incompatible(
      x = x,
      x_class = x_class,
      to = to,
      failures = failures,
      due_to = due_to,
      x_arg = x_arg,
      call = call,
      to_arg = to_arg
    )
  }
}

#' Check that all elements are members of an allowed set of values
#'
#' @param allowed_values A vector of permitted values, already converted to the
#'   same type as `x`. `NULL` or zero-length skips the check.
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_allowed_values <- function(
  x,
  allowed_values,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  if (is.null(allowed_values) || !length(allowed_values)) {
    return(invisible(NULL))
  }

  failures <- !is.na(x) & !(x %in% allowed_values)
  if (!any(failures)) {
    return(invisible(NULL))
  }

  locations <- which(failures)
  location_chrs <- as.character(locations)
  # Some S4 vector classes (e.g. lubridate's Period) report is.atomic() ==
  # TRUE, which sends base::unique() down a primitive fast path that ignores
  # their attributes and silently returns the wrong result; vec_unique()
  # compares full vctrs identity instead, so this works for every type.
  bad_value_chrs <- as.character(vctrs::vec_unique(x[failures]))
  allowed_value_chrs <- as.character(allowed_values)
  .stop_must(
    "must be one of the allowed values.",
    x_arg = x_arg,
    additional_msg = c(
      "i" = "Allowed value{?s}: {.val {allowed_value_chrs}}.",
      "x" = "Unexpected location{?s}: {location_chrs}",
      "x" = "Unexpected value{?s}: {.val {bad_value_chrs}}."
    ),
    call = call,
    subclass = "allowed_values",
    message_env = rlang::current_env(),
    locations = locations
  )
}

#' Check that all elements are integer multiples of a value
#'
#' Doubles are compared with a small relative tolerance
#' (`sqrt(.Machine$double.eps)`, the same default used by
#' [base::all.equal()]) so that representable rounding error (e.g.
#' `0.3 / 0.1`) doesn't produce spurious failures.
#'
#' @param multiple_of (`numeric(1)`, positive) The value `x` must be a multiple
#'   of. `NULL` skips the check.
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_multiple_of <- function(
  x,
  multiple_of,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  if (is.null(multiple_of)) {
    return(invisible(NULL))
  }
  if (multiple_of <= 0) {
    .stbl_abort(
      message = c(
        "{.arg multiple_of} must be positive.",
        "x" = "{.arg multiple_of} = {multiple_of}."
      ),
      subclass = "bad_multiple_of",
      call = call,
      message_env = rlang::current_env()
    )
  }

  ratio <- x / multiple_of
  tolerance <- sqrt(.Machine$double.eps)
  failures <- !is.na(x) & abs(ratio - round(ratio)) > tolerance
  if (!any(failures)) {
    return(invisible(NULL))
  }

  locations <- which(failures)
  location_chrs <- as.character(locations)
  bad_value_chrs <- as.character(x[failures])
  .stop_must(
    "must be a multiple of {multiple_of}.",
    x_arg = x_arg,
    additional_msg = c(
      "x" = "Unexpected location{?s}: {location_chrs}",
      "x" = "Unexpected value{?s}: {.val {bad_value_chrs}}."
    ),
    call = call,
    subclass = "not_multiple",
    message_env = rlang::current_env(),
    locations = locations
  )
}

#' Check the names of an object
#'
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_named <- function(
  x,
  named = NULL,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  if (is.null(named)) {
    return(invisible(NULL))
  }
  if (is.function(named)) {
    return(.check_names_spec(x, named, x_arg = x_arg, call = call))
  }
  if (is.logical(named)) {
    named <- to_lgl_scalar(
      named,
      allow_null = TRUE,
      x_arg = "named",
      call = call
    )
    if (is.na(named)) {
      return(invisible(NULL))
    }
    return(.check_named_presence(x, named, x_arg = x_arg, call = call))
  }
  allowed_names <- to_chr(named, x_arg = "named", call = call)
  allowed_names <- allowed_names[!is.na(allowed_names)]
  if (!length(allowed_names)) {
    return(invisible(NULL))
  }
  .check_named_presence(x, TRUE, x_arg = x_arg, call = call)
  .check_allowed_names(x, allowed_names, x_arg = x_arg, call = call)
}

#' Check that an object is (or is not) named
#'
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @param named `(logical(1))` Should `x` be named?
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_named_presence <- function(x, named, x_arg, call) {
  if (named) {
    if (rlang::is_named2(x)) {
      return(invisible(NULL))
    }
    .stop_must(
      "must be named.",
      x_arg = x_arg,
      additional_msg = c(x = "Every element must have a non-empty name."),
      call = call,
      subclass = "bad_named"
    )
  }
  if (!any(nzchar(rlang::names2(x)))) {
    return(invisible(NULL))
  }
  .stop_must(
    "must not be named.",
    x_arg = x_arg,
    call = call,
    subclass = "bad_named"
  )
}

#' Check that all names are in a set of allowed names
#'
#' @inheritParams .shared-params-check
#' @param allowed_names `(character)` The permitted names.
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_allowed_names <- function(x, allowed_names, x_arg, call) {
  x_names <- names(x)
  failures <- !(x_names %in% allowed_names)
  if (!any(failures)) {
    return(invisible(NULL))
  }
  locations <- which(failures)
  location_chrs <- as.character(locations)
  bad_name_chrs <- unique(x_names[failures])
  .stop_must(
    "must have names from the allowed set.",
    x_arg = x_arg,
    additional_msg = c(
      "i" = "Allowed name{?s}: {.val {allowed_names}}.",
      "x" = "Unexpected location{?s}: {location_chrs}",
      "x" = "Unexpected name{?s}: {.val {bad_name_chrs}}."
    ),
    call = call,
    subclass = "allowed_names",
    message_env = rlang::current_env(),
    locations = locations
  )
}

#' Check that an object is named and every name satisfies a spec
#'
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @param spec `(function)` A stabilizer or conversion function to apply to
#'   `names(x)`.
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_names_spec <- function(x, spec, x_arg, call) {
  .stabilize_names_spec(x, spec, x_arg = x_arg, call = call)
  invisible(NULL)
}

#' Apply a spec to the names of a fully named object
#'
#' @inheritParams .check_names_spec
#' @returns `x`, with its names replaced by the result of `spec`.
#' @keywords internal
.stabilize_names_spec <- function(x, spec, x_arg, call) {
  .check_named_presence(x, TRUE, x_arg = x_arg, call = call)
  if (!length(x)) {
    return(x)
  }
  names(x) <- .call_specified_fn(
    spec,
    names(x),
    .x_arg = paste0("names(", x_arg, ")"),
    .call = call
  )
  x
}

#' Check that required names are present
#'
#' @inheritParams .shared-params-check
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_required_names <- function(
  x,
  required = NULL,
  x_arg = caller_arg(x),
  call = caller_env()
) {
  required <- .normalize_required(required, "required", call)
  .check_required_present(
    required,
    present = rlang::names2(x),
    noun = "name",
    x_arg = x_arg,
    call = call
  )
}

#' Check that all list elements are named
#'
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_all_named <- function(x, x_arg = caller_arg(x), call = caller_env()) {
  if (rlang::is_named(x)) {
    return(invisible(NULL))
  }
  .stop_must(
    "must have all elements named.",
    x_arg = x_arg,
    call = call,
    subclass = "bad_named"
  )
}

#' Check that list elements do not have jagged (unequal non-1) lengths
#'
#' @inheritParams .shared-params
#' @inherit .shared-return-conditions return
#' @keywords internal
.check_not_jagged <- function(
  x,
  x_arg = caller_arg(x),
  call = caller_env(),
  x_class = object_type(x)
) {
  if (!length(x)) {
    return(invisible(NULL))
  }
  lens <- lengths(x)
  non_one <- lens[lens != 1L]
  if (length(unique(non_one)) <= 1L) {
    return(invisible(NULL))
  }
  max_len <- max(non_one)
  short_mask <- lens < max_len & lens > 1L
  locations <- unname(which(short_mask))
  short_nms <- names(x)[short_mask]
  short_lens <- lens[short_mask]
  short_pairs <- paste(paste0(short_nms, " = ", short_lens), collapse = ", ")
  main_msg <- .glue2(
    "Can't convert {.arg [x_arg]} {.cls [x_class]} to {.cls data.frame}."
  )
  .stbl_abort(
    message = c(
      main_msg,
      i = "All list elements must have length {max_len} or 1.",
      x = "Short elements: {short_pairs}."
    ),
    subclass = "jagged",
    call = call,
    message_env = rlang::current_env(),
    locations = locations
  )
}
