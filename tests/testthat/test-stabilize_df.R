test_that("stabilize_df() returns NULL for NULL input by default (#142)", {
  expect_null(stabilize_df(NULL))
})

test_that("stabilize_df() respects .allow_null (#142)", {
  expect_pkg_error_snapshot(
    stabilize_df(NULL, .allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_df(NULL, .allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

test_that("stabilize_df() errors for non-convertible input (#142, #377)", {
  expect_pkg_error_snapshot(
    stabilize_df("not a data frame"),
    "stbl",
    "coerce",
    "data.frame"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_df(mean),
    "stbl",
    "coerce",
    "data.frame"
  )
})

test_that("stabilize_df() converts a named list to a data frame (#142)", {
  given_list <- list(name = c("Alice", "Bob"), age = c(30, 31))
  result <- stabilize_df(
    given_list,
    name = stabilize_chr,
    age = stabilize_int
  )
  expect_s3_class(result, "data.frame")
  expect_identical(result$name, c("Alice", "Bob"))
  expect_identical(result$age, 30:31)
})

test_that("stabilize_df() returns a valid data frame unchanged (#142)", {
  given <- data.frame(name = "Alice", age = 30L)
  result <- stabilize_df(
    given,
    name = stabilize_chr,
    age = stabilize_int
  )
  expect_identical(result, given)
  expect_s3_class(result, "data.frame")
})

test_that("stabilize_df() converts compatible column types (#142)", {
  given <- data.frame(age = "30")
  result <- stabilize_df(given, age = stabilize_int)
  expect_identical(result$age, 30L)
  expect_s3_class(result, "data.frame")
})

test_that("stabilize_df() errors when required column is missing (#142)", {
  expect_pkg_error_snapshot(
    stabilize_df(data.frame(foo = "a"), name = stabilize_chr),
    "stbl",
    "missing_element"
  )
})

test_that("stabilize_df() allows an absent optional column via .required (#279)", {
  given <- data.frame(name = "Alice")
  result <- stabilize_df(
    given,
    name = stabilize_chr,
    age = stabilize_int,
    .required = "name"
  )
  expect_identical(result, given)
})

test_that("stabilize_df() skips required-column check for zero-column .x by default (#344)", {
  result <- stabilize_df(data.frame(), name = stabilize_chr)
  expect_identical(result, data.frame())
})

test_that("stabilize_df() checks required columns for zero-column .x when .allow_zero_length = FALSE (#344)", {
  expect_pkg_error_snapshot(
    stabilize_df(
      data.frame(),
      name = stabilize_chr,
      .allow_zero_length = FALSE
    ),
    "stbl",
    "missing_element"
  )
})

test_that("stabilize_df() still validates an optional column when present (#279)", {
  expect_pkg_error_classes(
    stabilize_df(
      data.frame(name = "Alice", age = "not-int"),
      name = stabilize_chr,
      age = stabilize_int,
      .required = "name"
    ),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("stabilize_df() errors informatively when column fails validation (#142, #310, #335, #377)", {
  expect_pkg_error_snapshot(
    stabilize_df(
      data.frame(count = "not-an-int"),
      count = stabilize_int
    ),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("stabilize_df() errors on extra columns by default (#142, #461)", {
  expect_pkg_error_snapshot(
    stabilize_df(data.frame(a = 1L, b = 2L), a = stabilize_int),
    "stbl",
    "bad_extra_named"
  )
})

test_that("stabilize_df() allows extra columns with .extra_cols (#142)", {
  given <- data.frame(a = 1L, b = 2L)
  result <- stabilize_df(
    given,
    a = stabilize_int,
    .extra_cols = assert_present
  )
  expect_identical(result, given)
})

test_that("stabilize_df() validates extra columns with .extra_cols (#142, #310, #335, #377)", {
  expect_pkg_error_snapshot(
    stabilize_df(
      data.frame(a = 1L, b = "not-int"),
      a = stabilize_int,
      .extra_cols = stabilize_int
    ),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("stabilize_df() allows extra columns unchecked with .extra_cols = TRUE (#281)", {
  given <- data.frame(a = 1L, b = "anything")
  result <- stabilize_df(given, a = stabilize_int, .extra_cols = TRUE)
  expect_identical(result, given)
})

test_that("stabilize_df() enforces .min_rows (#142)", {
  expect_pkg_error_classes(
    stabilize_df(
      mtcars[0, ],
      .min_rows = 1,
      .extra_cols = assert_present
    ),
    "stbl",
    "too_few_rows"
  )
})

test_that("stabilize_df() enforces .min_rows (snapshot) (#142)", {
  expect_pkg_error_snapshot(
    stabilize_df(
      mtcars[0, ],
      .min_rows = 1,
      .extra_cols = assert_present
    ),
    "stbl",
    "too_few_rows"
  )
})

test_that("stabilize_df() enforces .max_rows (#142)", {
  expect_pkg_error_classes(
    stabilize_df(
      mtcars,
      .max_rows = 5,
      .extra_cols = assert_present
    ),
    "stbl",
    "too_many_rows"
  )
})

test_that("stabilize_df() enforces .max_rows (snapshot) (#142)", {
  expect_pkg_error_snapshot(
    stabilize_df(
      mtcars,
      .max_rows = 5,
      .extra_cols = assert_present
    ),
    "stbl",
    "too_many_rows"
  )
})

test_that("stabilize_df() passes with valid row counts (#142)", {
  expect_no_error(
    stabilize_df(
      mtcars,
      .min_rows = 32,
      .max_rows = 32,
      .extra_cols = assert_present
    )
  )
})

# LIFECYCLE-REMOVE(.col_names)
test_that("stabilize_df() enforces .col_names (#142)", {
  withr::local_options(lifecycle_verbosity = "quiet")
  expect_no_error(
    stabilize_df(
      data.frame(a = 1L, b = 2L),
      .col_names = c("a", "b"),
      .extra_cols = assert_present
    )
  )
  expect_pkg_error_classes(
    stabilize_df(
      data.frame(a = 1L),
      .col_names = c("a", "b"),
      .extra_cols = assert_present
    ),
    "stbl",
    "missing_cols"
  )
})

# LIFECYCLE-REMOVE(.col_names)
test_that("stabilize_df() enforces .col_names (snapshot) (#142)", {
  withr::local_options(lifecycle_verbosity = "quiet")
  expect_pkg_error_snapshot(
    stabilize_df(
      data.frame(a = 1L),
      .col_names = c("a", "b"),
      .extra_cols = assert_present
    ),
    "stbl",
    "missing_cols"
  )
})

# LIFECYCLE-REMOVE(.col_names)
test_that("stabilize_df() allows .col_names alongside ... specs (#142)", {
  withr::local_options(lifecycle_verbosity = "quiet")
  given <- data.frame(a = 1L, b = "hello", c = TRUE)
  result <- stabilize_df(
    given,
    a = stabilize_int,
    .col_names = c("b", "c"),
    .extra_cols = assert_present
  )
  expect_identical(result, given)
})

test_that("stabilize_df() preserves data frame class after column conversion (#142)", {
  df <- data.frame(x = c("1", "2", "3"), y = 1:3)
  result <- stabilize_df(
    df,
    x = stabilize_int,
    y = stabilize_int
  )
  expect_s3_class(result, "data.frame")
  expect_identical(result$x, 1L:3L)
  expect_identical(result$y, 1L:3L)
})

test_that("stabilize_df() works with no column specs and .extra_cols (#142)", {
  given <- data.frame(a = 1L, b = "hello")
  result <- stabilize_df(given, .extra_cols = assert_present)
  expect_identical(result, given)
})

test_that("stabilize_df() with unnamed specs errors informatively (#142)", {
  expect_pkg_error_snapshot(
    stabilize_df(data.frame(a = 1L), stabilize_int),
    "stbl",
    "unnamed_spec"
  )
})

test_that("stabilise_df() exists (#142)", {
  expect_no_error(stabilise_df(NULL))
})

test_that("stabilize_data_frame() exists (#142)", {
  expect_no_error(stabilize_data_frame(NULL))
})

test_that("stabilise_data_frame() exists (#142)", {
  expect_no_error(stabilise_data_frame(NULL))
})

# LIFECYCLE-REMOVE(.col_names)
test_that("stabilize_df() deprecates .col_names (#291)", {
  skip_on_covr()
  lifecycle::expect_deprecated(
    stabilize_df(data.frame(a = 1L), .col_names = "a", .extra_cols = TRUE),
    ".col_names"
  )
})

test_that("stabilize_df() supports conditional .required (#291)", {
  given <- data.frame(name = "A", card = 1L)
  expect_pkg_error_snapshot(
    stabilize_df(
      given,
      name = stabilize_chr,
      card = stabilize_int,
      address = stabilize_chr,
      .required = list("name", card = "address")
    ),
    "stbl",
    "missing_element"
  )
  expect_identical(
    stabilize_df(
      data.frame(name = "A"),
      name = stabilize_chr,
      card = stabilize_int,
      address = stabilize_chr,
      .required = list("name", card = "address")
    ),
    data.frame(name = "A")
  )
})

test_that("stabilize_df() requires names in .required without specs (#291)", {
  given <- data.frame(a = 1L)
  expect_pkg_error_classes(
    stabilize_df(given, .required = "b", .extra_cols = assert_present),
    "stbl",
    "missing_element"
  )
  expect_identical(
    stabilize_df(data.frame(b = 1L), .required = "b"),
    data.frame(b = 1L)
  )
  expect_pkg_error_classes(
    stabilize_df(given, .required = "b", .extra_cols = FALSE),
    "stbl",
    "bad_required"
  )
})

test_that("stabilize_df() applies .patterns to columns (#292)", {
  given <- data.frame(score_a = 1L, score_b = 2L, id = "x")
  expect_identical(
    stabilize_df(
      given,
      .patterns = list("^score_" = specify_dbl(min_value = 0)),
      id = stabilize_chr
    ),
    data.frame(score_a = 1, score_b = 2, id = "x")
  )
  expect_identical(
    stabilize_df(
      given[1:2],
      .patterns = list("^score_" = stabilize_dbl),
      .required = "score_a",
      .extra_cols = FALSE
    ),
    data.frame(score_a = 1, score_b = 2)
  )
  expect_pkg_error_classes(
    stabilize_df(
      given,
      .patterns = list("^score_" = specify_dbl(min_value = 5))
    ),
    "stbl",
    "cant_stabilize_patterns"
  )
  expect_pkg_error_classes(
    stabilize_df(given, .patterns = "a"),
    "stbl",
    "bad_patterns",
    "not_list"
  )
})

test_that("stabilize_df() accepts .to_arg (#459)", {
  expect_pkg_error_snapshot(
    stabilize_df(sum, .to_arg = "target"),
    "stbl",
    "coerce",
    "data.frame"
  )
})

test_that("stabilize_df() checks column names with .named (#448)", {
  df <- data.frame(a = 1)
  expect_identical(stabilize_df(df, .named = "a", .extra_cols = TRUE), df)
  expect_pkg_error_classes(
    stabilize_df(df, .named = "b", .extra_cols = TRUE),
    "stbl",
    "allowed_names"
  )
})

test_that("stabilize_df() checks for distinct rows with .unique (#448)", {
  df <- data.frame(a = c(1, 2), b = c(1, 2), c = c(1, 2))
  expect_identical(stabilize_df(df, .unique = TRUE, .extra_cols = TRUE), df)
  same_cols <- data.frame(a = 1:2, b = 1:2)
  expect_identical(
    stabilize_df(same_cols, .unique = TRUE, .extra_cols = TRUE),
    same_cols
  )
  expect_pkg_error_snapshot(
    stabilize_df(
      data.frame(a = c("1", "01")),
      a = stabilize_int,
      .unique = TRUE
    ),
    "stbl",
    "duplicate_elements"
  )
})

test_that("stabilize_df() converts named vectors, like to_df() (#462)", {
  chr <- c("a", "b")
  expect_identical(
    stabilize_df(chr, chr = stabilize_chr),
    data.frame(chr = chr)
  )
  expect_identical(
    specify_df(.extra_cols = TRUE)(chr),
    data.frame(chr = chr)
  )
  expect_pkg_error_classes(
    stabilize_df(c("a", "b"), .extra_cols = TRUE),
    "stbl",
    "coerce",
    "data.frame"
  )
})

test_that("stabilize_df() allows NA by default (#460)", {
  df <- data.frame(a = c(1, NA))
  expect_identical(stabilize_df(df, .extra_cols = TRUE), df)
})

test_that("stabilize_df() rejects NA with .allow_na = FALSE (#460)", {
  df <- data.frame(a = c(1, NA, NA), b = c("x", "y", NA))
  expect_pkg_error_classes(
    stabilize_df(df, .extra_cols = TRUE, .allow_na = FALSE),
    "stbl",
    "bad_na"
  )
  expect_identical(
    stabilize_df(data.frame(a = 1:2), .extra_cols = TRUE, .allow_na = FALSE),
    data.frame(a = 1:2)
  )
})
