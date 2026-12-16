test_that("to_int() works for ints (#2, #6)", {
  given <- 1:10
  expect_identical(to_int(given), given)
})

test_that("to_int() works for NULL (#2)", {
  given <- NULL
  expect_identical(to_int(given), given)
})

test_that("to_int() respects allow_null (#2)", {
  given <- NULL
  expect_pkg_error_snapshot(
    to_int(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

test_that("to_int() works for lgls (#2)", {
  given <- c(TRUE, FALSE)
  expected <- as.integer(given)
  expect_identical(to_int(given), expected)
})

test_that("to_int() works for dbls (#2)", {
  expected <- 1:10
  given <- as.double(expected)
  expect_identical(to_int(given), expected)
})

test_that("to_int() errors for dbls that would lose precision (#2, #217, #310, #377)", {
  given <- as.double(1:10)
  given[[4]] <- 1.1
  expect_pkg_error_snapshot(
    to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )

  given[[4]] <- Inf
  expect_pkg_error_snapshot(
    to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("to_int() works for chrs (#2)", {
  expected <- 1:10
  given <- as.character(expected)
  expect_identical(to_int(given), expected)
})

test_that("to_int() respects coerce_character (#14, #377)", {
  expected <- 1:10
  given <- as.character(expected)
  expect_pkg_error_snapshot(
    to_int(given, coerce_character = FALSE),
    "stbl",
    "coerce",
    "integer"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given, coerce_character = FALSE),
    "stbl",
    "coerce",
    "integer"
  )
})

test_that("to_int() errors informatively for bad chrs (#2, #310, #335, #377)", {
  given <- as.character(1:10)
  given[[4]] <- "1.1"
  expect_pkg_error_snapshot(
    to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )

  given[[4]] <- "a"
  expect_pkg_error_snapshot(
    to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("to_int() works for complexes (#2)", {
  expected <- 1:10
  given <- as.complex(expected)
  expect_identical(to_int(given), expected)
})

test_that("to_int() errors informatively for bad complexes (#2, #310, #377)", {
  given <- as.complex(1:10)
  given[[4]] <- 1 + 1i
  expect_pkg_error_snapshot(
    to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("to_int() errors for complexes that would lose precision (#noissue, #310, #377)", {
  given <- as.complex(1:10)
  given[[4]] <- 1.5 + 0i
  expect_pkg_error_snapshot(
    to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )

  given[[4]] <- Inf + 0i
  expect_pkg_error_snapshot(
    to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("to_int() works for factors (#4)", {
  expected <- c(1L, 3L, 5L, 7L)
  given <- factor(expected)
  expect_identical(to_int(given), expected)
})

test_that("to_int() respects coerce_factor (#14, #377)", {
  expected <- c(1L, 3L, 5L, 7L)
  given <- factor(expected)
  expect_pkg_error_snapshot(
    to_int(given, coerce_factor = FALSE),
    "stbl",
    "coerce",
    "integer"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given, coerce_factor = FALSE),
    "stbl",
    "coerce",
    "integer"
  )
})

test_that("to_int() errors informatively for bad factors (#4, #310, #335, #377)", {
  given <- factor(letters)
  expect_pkg_error_snapshot(
    to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
  expect_pkg_error_snapshot(
    wrapped_to_int(given),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("to_int() works for lists (#2, #273, #310, #377)", {
  expect_identical(to_int(list(1L, 2.0, "3")), c(1L, 2L, 3L))
  expect_identical(to_int(list(list(1L), 2L)), c(1L, 2L))
  expect_pkg_error_snapshot(
    to_int(list(1L, 1:5)),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("to_int() errors properly for other types (#2, #369)", {
  given <- as.raw(1:10)
  expect_pkg_error_classes(to_int(given), "stbl", "coerce", "integer")
  expect_pkg_error_classes(to_int(mean), "stbl", "coerce", "integer")
})

test_that("to_int_scalar() allows length-1 ints through (#12)", {
  given <- 1L
  expect_identical(to_int_scalar(given), given)
})

test_that("to_int_scalar() provides informative error messages (#12)", {
  given <- 1:10
  expect_pkg_error_snapshot(to_int_scalar(given), "stbl", "non_scalar")
  expect_pkg_error_snapshot(wrapped_to_int_scalar(given), "stbl", "non_scalar")
})

test_that("to_int_scalar() respects allow_null (#12, #189)", {
  given <- NULL
  expect_pkg_error_snapshot(to_int_scalar(given), "stbl", "bad_null")
  expect_pkg_error_snapshot(wrapped_to_int_scalar(given), "stbl", "bad_null")
})

test_that("to_int_scalar respects allow_zero_length (#12, #43, #45, #189)", {
  given <- integer()
  expect_pkg_error_snapshot(to_int_scalar(given), "stbl", "bad_empty")
})

test_that("to_integer() exists (#164)", {
  expect_no_error(to_integer(1))
})

test_that("to_integer_scalar() exists (#164)", {
  expect_no_error(to_integer_scalar(1))
})

test_that("to_*() functions name both sides when to_arg is supplied (#371, #377)", {
  to_int("a", x_arg = "x", to_arg = "y") |>
    expect_pkg_error_snapshot("stbl", "incompatible_values", "integer")
})

test_that("to_*() messages are unchanged when to_arg is NULL (#371, #377)", {
  to_int("a", x_arg = "x") |>
    expect_pkg_error_snapshot("stbl", "incompatible_values", "integer")
})

test_that("to_int() errors for unused dots (#444)", {
  expect_dots_not_empty_errors(to_int, list(1L, "1"))
  expect_dots_not_empty_errors(to_int_scalar, list(1L, "1"))
})
