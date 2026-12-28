test_that(".check_na() works (#95)", {
  expect_null(.check_na(1))
  expect_null(.check_na(NA))
  expect_null(.check_na(c(1, 2), allow_na = FALSE))
  expect_pkg_error_snapshot(
    .check_na(c(1, NA), allow_na = FALSE),
    "stbl",
    "bad_na"
  )
})

test_that(".check_na() attaches failing locations (#274)", {
  cnd <- rlang::catch_cnd(.check_na(c(1, NA, 3, NA), allow_na = FALSE))
  expect_identical(cnd$locations, c(2L, 4L))
})

test_that(".check_size() works (#95)", {
  expect_null(.check_size(1:5, NULL, NULL))
  expect_null(.check_size(1:5, 1, 10))
  expect_pkg_error_snapshot(.check_size(1:5, 6, 10), "stbl", "size_too_small")
  expect_pkg_error_snapshot(.check_size(1:5, 1, 4), "stbl", "size_too_large")
})

test_that(".check_unique() works for atomic and list inputs (#280)", {
  expect_null(.check_unique(c(1, 2), unique = FALSE))
  expect_null(.check_unique(c(1, 2), unique = TRUE))
  expect_pkg_error_classes(
    .check_unique(c(1, 2, 1), unique = TRUE),
    "stbl",
    "duplicate_elements"
  )
  expect_pkg_error_classes(
    .check_unique(list(1, 2, 1), unique = TRUE),
    "stbl",
    "duplicate_elements"
  )
})

test_that(".check_allowed_values() works (#282)", {
  expect_null(.check_allowed_values(c("a", "b"), NULL))
  expect_null(.check_allowed_values(c("a", "b"), character()))
  expect_null(.check_allowed_values(c("a", "b"), c("a", "b", "c")))
  expect_pkg_error_snapshot(
    .check_allowed_values(c("a", "b", "z"), c("a", "b", "c")),
    "stbl",
    "allowed_values"
  )
})

test_that(".check_allowed_values() permits NA independently of allowed_values (#282)", {
  expect_null(.check_allowed_values(c("a", NA), c("a")))
})

test_that(".check_allowed_values() attaches failing locations (#282)", {
  cnd <- rlang::catch_cnd(
    .check_allowed_values(c("a", "b", "z", "y"), c("a", "b"))
  )
  expect_identical(cnd$locations, c(3L, 4L))
})

test_that(".check_scalar() works (#95, #422)", {
  expect_null(.check_scalar(1))
  expect_null(.check_scalar(NULL))
  expect_null(.check_scalar(character()))
  expect_pkg_error_snapshot(.check_scalar(1:2), "stbl", "non_scalar")
  expect_pkg_error_snapshot(
    .check_scalar(NULL, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    .check_scalar(character(), allow_zero_length = FALSE),
    "stbl",
    "bad_empty"
  )
})

test_that(".check_x_no_more_than_y() works (#95)", {
  expect_null(.check_x_no_more_than_y(1, 2))
  expect_null(.check_x_no_more_than_y(2, 2))
  expect_null(.check_x_no_more_than_y(NULL, 2))
  expect_null(.check_x_no_more_than_y(1, NULL))
  expect_pkg_error_snapshot(
    .check_x_no_more_than_y(2, 1),
    "stbl",
    "size_x_vs_y"
  )
})

test_that(".check_conversion_failures() works (#310, #332, #377)", {
  # Happy path
  expect_null(
    .check_conversion_failures(
      x = c("a", "b"),
      failures = c(FALSE, FALSE),
      x_class = "character",
      to = logical(),
      due_to = "incompatible values",
      x_arg = "test_arg",
      call = rlang::current_env()
    )
  )

  # Failure path
  failures <- c(FALSE, TRUE, FALSE, TRUE)
  expect_pkg_error_snapshot(
    .check_conversion_failures(
      x = c("a", "b", "c", "d"),
      failures = failures,
      x_class = "character",
      to = logical(),
      due_to = "incompatible values",
      x_arg = "test_arg",
      call = rlang::current_env()
    ),
    "stbl",
    "incompatible_values",
    "logical"
  )
})

test_that(".check_conversion_failures() attaches failing locations and values (#274, #332)", {
  cnd <- rlang::catch_cnd(
    .check_conversion_failures(
      x = c("a", "b", "c", "d"),
      failures = c(FALSE, TRUE, FALSE, TRUE),
      x_class = "character",
      to = logical(),
      due_to = "incompatible values",
      x_arg = "test_arg",
      call = rlang::current_env()
    )
  )
  expect_identical(cnd$locations, c(2L, 4L))
  expect_identical(cnd$values, c("b", "d"))
})

test_that(".check_all_named() works (#203)", {
  expect_null(.check_all_named(list(a = 1, b = 2)))
  expect_pkg_error_snapshot(.check_all_named(list(1, 2)), "stbl", "bad_named")
})

test_that(".check_not_jagged() works (#203, #377)", {
  expect_null(.check_not_jagged(list()))
  expect_null(.check_not_jagged(list(a = 1, b = 2)))
  expect_null(.check_not_jagged(list(a = 1:3, b = 1:3)))
  expect_pkg_error_snapshot(
    .check_not_jagged(list(a = 1:3, b = 1:2)),
    "stbl",
    "jagged"
  )
})

test_that(".check_not_jagged() attaches failing locations (#274)", {
  cnd <- rlang::catch_cnd(
    .check_not_jagged(list(a = 1:3, b = 1:3, c = 1:2))
  )
  expect_identical(cnd$locations, 3L)
})

test_that(".check_multiple_of() works (#283)", {
  expect_null(.check_multiple_of(c(2, 4, 6), NULL))
  expect_null(.check_multiple_of(c(2, 4, 6), 2))
  expect_pkg_error_snapshot(
    .check_multiple_of(c(2, 3, 6), 2),
    "stbl",
    "not_multiple"
  )
})

test_that(".check_multiple_of() permits NA independently of multiple_of (#283)", {
  expect_null(.check_multiple_of(c(2, NA, 6), 2))
})

test_that(".check_multiple_of() rejects a non-positive multiple_of (#283)", {
  expect_pkg_error_snapshot(
    .check_multiple_of(c(2, 4), 0),
    "stbl",
    "bad_multiple_of"
  )
  expect_pkg_error_snapshot(
    .check_multiple_of(c(2, 4), -2),
    "stbl",
    "bad_multiple_of"
  )
})

test_that(".check_multiple_of() tolerates floating-point rounding error (#283)", {
  expect_null(.check_multiple_of(c(0.3, 0.6, 0.9), 0.3))
  expect_null(.check_multiple_of(seq(0, 1, by = 0.1), 0.1))
})

test_that(".check_multiple_of() attaches failing locations (#283)", {
  cnd <- rlang::catch_cnd(.check_multiple_of(c(2, 3, 6, 7), 2))
  expect_identical(cnd$locations, c(2L, 4L))
})

test_that("object-level checks do not attach locations (#274)", {
  expect_null(rlang::catch_cnd(.check_size(1:5, 6, 10))$locations)
  expect_null(rlang::catch_cnd(.check_scalar(1:2))$locations)
  expect_null(rlang::catch_cnd(.check_all_named(list(1, 2)))$locations)
  expect_null(rlang::catch_cnd(.check_x_no_more_than_y(2, 1))$locations)
})

test_that(".check_named() skips the check for NULL, NA, and empty input (#8)", {
  given <- c(a = 1, 2)
  expect_null(.check_named(given))
  expect_null(.check_named(given, NULL))
  expect_null(.check_named(given, NA))
  expect_null(.check_named(given, NA_character_))
  expect_null(.check_named(given, character()))
})

test_that(".check_named() handles TRUE and FALSE (#8)", {
  expect_null(.check_named(c(a = 1, b = 2), TRUE))
  expect_null(.check_named(integer(), TRUE))
  expect_null(.check_named(1:2, FALSE))
  expect_null(.check_named(setNames(1:2, c("", "")), FALSE))
  expect_pkg_error_snapshot(
    .check_named(1:2, TRUE),
    "stbl",
    "bad_named"
  )
  expect_pkg_error_snapshot(
    .check_named(c(a = 1, 2), TRUE),
    "stbl",
    "bad_named"
  )
  expect_pkg_error_snapshot(
    .check_named(c(a = 1, 2), FALSE),
    "stbl",
    "bad_named"
  )
})

test_that(".check_named() checks names against a character vector (#8)", {
  expect_null(.check_named(c(a = 1), c("a", "b")))
  expect_null(.check_named(c(a = 1), factor(c("a", "b"))))
  expect_pkg_error_snapshot(
    .check_named(c(a = 1, c = 2), c("a", "b")),
    "stbl",
    "allowed_names"
  )
  expect_pkg_error_snapshot(
    .check_named(1:2, c("a", "b")),
    "stbl",
    "bad_named"
  )
  cnd <- rlang::catch_cnd(.check_named(c(a = 1, c = 2), c("a", "b")))
  expect_identical(cnd$locations, 2L)
})

test_that(".check_named() applies a spec to the names (#8)", {
  spec <- specify_chr(regex = "^[a-z]+$")
  expect_null(.check_named(c(a = 1, b = 2), spec))
  expect_null(.check_named(integer(), spec))
  expect_null(.check_named(c(a = 1), to_chr))
  expect_pkg_error_snapshot(
    .check_named(c(a = 1, B = 2), spec),
    "stbl",
    "regex_mismatch"
  )
  expect_pkg_error_snapshot(
    .check_named(1:2, spec),
    "stbl",
    "bad_named"
  )
})

test_that(".check_named() errors for invalid `named` (#8)", {
  expect_pkg_error_classes(
    .check_named(c(a = 1), c(TRUE, FALSE)),
    "stbl",
    "non_scalar"
  )
})

test_that(".check_required_names() checks for required names (#26)", {
  given <- c(a = 1, b = 2)
  expect_null(.check_required_names(given))
  expect_null(.check_required_names(given, character()))
  expect_null(.check_required_names(given, c("a", "a")))
  expect_pkg_error_classes(
    .check_required_names(given, c("a", NA)),
    "stbl",
    "bad_required"
  )
  expect_pkg_error_snapshot(
    .check_required_names(given, c("a", "c")),
    "stbl",
    "missing_element"
  )
  expect_pkg_error_classes(
    .check_required_names(1:2, "a"),
    "stbl",
    "missing_element"
  )
})

test_that(".stabilize_names_spec() converts names (#26)", {
  expect_identical(
    .stabilize_names_spec(
      c(a = 1),
      toupper,
      x_arg = "x",
      call = rlang::current_env()
    ),
    c(A = 1)
  )
  expect_identical(
    .stabilize_names_spec(
      integer(),
      toupper,
      x_arg = "x",
      call = rlang::current_env()
    ),
    integer()
  )
  expect_pkg_error_classes(
    .stabilize_names_spec(1, toupper, x_arg = "x", call = rlang::current_env()),
    "stbl",
    "bad_named"
  )
})

test_that(".check_unique() compares data frame rows (#448)", {
  expect_null(.check_unique(data.frame(a = 1:3), unique = TRUE))
  expect_pkg_error_classes(
    .check_unique(data.frame(a = c(1, 1), b = c(2, 2)), unique = TRUE),
    "stbl",
    "duplicate_elements"
  )
})

test_that(".check_na() skips functions (#noissue)", {
  expect_null(.check_na(mean, allow_na = FALSE))
})

test_that(".check_na() reports data frame NA locations by column and row (#460)", {
  df <- data.frame(a = c(1, NA, NA), b = c("x", "y", NA))
  expect_pkg_error_snapshot(
    .check_na(df, allow_na = FALSE),
    "stbl",
    "bad_na"
  )
  cnd <- rlang::catch_cnd(.check_na(df, allow_na = FALSE))
  expect_identical(cnd$locations, list(a = 2:3, b = 3L))
  expect_null(.check_na(data.frame(a = 1:2), allow_na = FALSE))
})
