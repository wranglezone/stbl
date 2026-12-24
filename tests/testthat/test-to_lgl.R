test_that("to_lgl() works for lgls (#21)", {
  expect_true(to_lgl(TRUE))
  expect_false(to_lgl(FALSE))

  given <- sample(c(TRUE, FALSE), size = 10, replace = TRUE)
  expect_identical(
    to_lgl(given),
    given
  )

  given[[4]] <- NA
  expect_identical(
    to_lgl(given),
    given
  )
})

test_that("to_lgl() works for NULL (#21)", {
  given <- NULL
  expect_identical(
    to_lgl(given),
    given
  )
})

test_that("to_lgl() respects allow_null (#21)", {
  given <- NULL
  expect_pkg_error_snapshot(
    to_lgl(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_to_lgl(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

test_that("to_lgl() works for integers (#21)", {
  given <- 1L
  expect_true(to_lgl(given))
  given <- 0L
  expect_false(to_lgl(given))

  # By default, behave the same as as.logical for ints. I don't have the
  # specific use case for anything else yet, so leave this!
  given <- 1:10
  expect_identical(
    to_lgl(given),
    as.logical(given)
  )
})

test_that("to_lgl() works for doubles (#21)", {
  given <- 1
  expect_true(to_lgl(given))
  given <- 0
  expect_false(to_lgl(given))

  # By default, behave the same as as.logical for dbls. I don't have the
  # specific use case for anything else yet, so leave this!
  given <- c(1, 2, 3.1, 4.4, 5)
  expect_identical(
    to_lgl(given),
    as.logical(given)
  )
})

test_that("to_lgl works for characters (#21)", {
  given <- "TRUE"
  expect_true(to_lgl(given))
  given <- "FALSE"
  expect_false(to_lgl(given))

  given <- c(
    "TRUE",
    "T",
    "true",
    "FALSE",
    "F",
    "false"
  )
  expect_identical(
    to_lgl(given),
    as.logical(given)
  )
  given <- c(
    "TRUE",
    "T",
    "true",
    "t",
    "TrUe",
    "FALSE",
    "F",
    "false",
    "f",
    "fAlSe"
  )
  expect_identical(
    to_lgl(given),
    c(TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE)
  )

  expect_identical(to_lgl(c("0", "1", "-1", "10")), c(FALSE, TRUE, TRUE, TRUE))
  expect_identical(to_lgl(c("1.0", "0.0")), c(TRUE, FALSE))
  expect_identical(to_lgl(c("1.1", "0.1", "-1.1")), c(TRUE, TRUE, TRUE))
})

test_that("to_lgl() errors for bad characters (#21, #310, #335, #377)", {
  expect_pkg_error_snapshot(
    to_lgl(letters),
    "stbl",
    "incompatible_values",
    "logical"
  )
  expect_pkg_error_snapshot(
    wrapped_to_lgl(letters),
    "stbl",
    "incompatible_values",
    "logical"
  )
})

test_that("to_lgl works for factors (#21)", {
  given <- factor("TRUE")
  expect_true(to_lgl(given))
  given <- factor("FALSE")
  expect_false(to_lgl(given))

  given <- factor(c(
    "TRUE",
    "T",
    "true",
    "FALSE",
    "F",
    "false"
  ))
  expect_identical(
    to_lgl(given),
    as.logical(given)
  )
  given <- factor(c(
    "TRUE",
    "T",
    "true",
    "t",
    "TrUe",
    "FALSE",
    "F",
    "false",
    "f",
    "fAlSe"
  ))
  expect_identical(
    to_lgl(given),
    c(TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE)
  )
})

test_that("to_lgl errors for bad factors (#21, #310, #335, #377)", {
  given <- factor(letters)
  expect_pkg_error_snapshot(
    to_lgl(given),
    "stbl",
    "incompatible_values",
    "logical"
  )
  expect_pkg_error_snapshot(
    wrapped_to_lgl(given),
    "stbl",
    "incompatible_values",
    "logical"
  )
})

test_that("to_lgl() works for lists (#21, #273, #310, #377)", {
  expect_identical(
    to_lgl(list(TRUE, FALSE, 1, 0, "T", "F")),
    as.logical(c(1, 0, 1, 0, 1, 0))
  )
  expect_identical(to_lgl(list(list(TRUE), 0L)), c(TRUE, FALSE))
  expect_pkg_error_snapshot(
    to_lgl(list(TRUE, 1:5)),
    "stbl",
    "incompatible_values",
    "logical"
  )
})

test_that("to_lgl() errors for other types (#21, #273, #310, #377)", {
  given <- list(1, 1:10)
  expect_pkg_error_snapshot(
    to_lgl(given),
    "stbl",
    "incompatible_values",
    "logical"
  )
  expect_pkg_error_snapshot(
    wrapped_to_lgl(given),
    "stbl",
    "incompatible_values",
    "logical"
  )

  given <- mean
  expect_pkg_error_snapshot(to_lgl(given), "stbl", "coerce", "logical")
  expect_pkg_error_snapshot(wrapped_to_lgl(given), "stbl", "coerce", "logical")
})

test_that("to_lgl_scalar() allows length-1 lgls through (#32, #189)", {
  given <- TRUE
  expect_true(to_lgl_scalar(given))
  given <- FALSE
  expect_false(to_lgl_scalar(given))
  expect_null(to_lgl_scalar(NULL, allow_null = TRUE))
})

test_that("to_lgl_scalar() errors for non-scalars (#32)", {
  given <- c(TRUE, FALSE, TRUE)
  expect_pkg_error_snapshot(to_lgl_scalar(given), "stbl", "non_scalar")
  expect_pkg_error_snapshot(wrapped_to_lgl_scalar(given), "stbl", "non_scalar")
})

test_that("to_lgl_scalar() errors for bad characters (#32, #310, #335, #377)", {
  given <- "a"
  expect_pkg_error_snapshot(
    to_lgl_scalar(given),
    "stbl",
    "incompatible_values",
    "logical"
  )
  expect_pkg_error_snapshot(
    wrapped_to_lgl_scalar(given),
    "stbl",
    "incompatible_values",
    "logical"
  )
})

test_that("to_lgl_scalar() respects allow_null (#32, #189)", {
  given <- NULL
  expect_pkg_error_snapshot(to_lgl_scalar(given), "stbl", "bad_null")
  expect_pkg_error_snapshot(wrapped_to_lgl_scalar(given), "stbl", "bad_null")
})

test_that("to_logical() exists (#164)", {
  expect_no_error(to_logical(TRUE))
})

test_that("to_logical_scalar() exists (#164)", {
  expect_no_error(to_logical_scalar(TRUE))
})

test_that("to_lgl() errors for unused dots (#444)", {
  expect_dots_not_empty_errors(
    to_lgl,
    list(TRUE, 1L, 1, "TRUE", factor("TRUE"), list(TRUE), NULL)
  )
  expect_dots_not_empty_errors(to_lgl_scalar, list(TRUE, "TRUE"))
})

test_that("to_lgl() converts complex with zero imaginary part (#450)", {
  expect_identical(to_lgl(c(0 + 0i, 2 + 0i, NA)), c(FALSE, TRUE, NA))
  expect_identical(to_lgl(list(1 + 0i)), TRUE)
  given <- 1 + 1i
  expect_pkg_error_snapshot(
    to_lgl(given),
    "stbl",
    "incompatible_values",
    "logical"
  )
})
