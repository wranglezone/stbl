test_that("to_df() returns a data frame unchanged (#201)", {
  expect_identical(to_df(mtcars), mtcars)
})

test_that("to_df() returns NULL for NULL input by default (#201)", {
  expect_null(to_df(NULL))
})

test_that("to_df() respects allow_null (#201)", {
  expect_pkg_error_snapshot(
    to_df(NULL, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_to_df(NULL, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

test_that("to_df() rejects unused dots for methods that ignore them (#200, #444)", {
  expect_unused_dots_errors(
    to_df,
    list(
      list(a = "x"),
      list(),
      "a",
      1L,
      1,
      TRUE,
      factor("a"),
      1i,
      as.raw(1),
      data.frame(a = 1),
      NULL
    )
  )
})

test_that("to_df() converts a named list to a data frame (#201)", {
  given <- list(name = "Alice", age = 30L)
  result <- to_df(given)
  expect_s3_class(result, "data.frame")
  expect_identical(result$name, "Alice")
  expect_identical(result$age, 30L)
})

test_that("to_df() converts a list of equal-length vectors to a data frame (#201)", {
  given <- list(x = 1:3, y = letters[1:3])
  result <- to_df(given)
  expect_s3_class(result, "data.frame")
  expect_equal(nrow(result), 3L)
  expect_identical(result$x, 1:3)
  expect_identical(result$y, letters[1:3])
})

test_that("to_df() errors for a list with incompatible column lengths (#201, #377)", {
  expect_pkg_error_snapshot(to_df(list(a = 1:3, b = 1:2)), "stbl", "jagged")
  expect_pkg_error_snapshot(
    wrapped_to_df(list(a = 1:3, b = 1:2)),
    "stbl",
    "jagged"
  )
})

test_that("to_df() errors for an unnamed list (#203)", {
  expect_pkg_error_snapshot(to_df(list(1, 2)), "stbl", "bad_named")
})

test_that("to_df() errors for non-convertible types (#201, #377)", {
  expect_pkg_error_snapshot(
    to_df("not a data frame"),
    "stbl",
    "coerce",
    "data.frame"
  )
})

test_that("to_df() converts named vector types to a data frame (#203)", {
  expect_identical(to_df(letters), data.frame(letters = letters))

  my_int <- 1:5
  expect_identical(to_df(my_int), data.frame(my_int = my_int))

  my_dbl <- c(1.5, 2.5)
  expect_identical(to_df(my_dbl), data.frame(my_dbl = my_dbl))

  my_lgl <- c(TRUE, FALSE)
  expect_identical(to_df(my_lgl), data.frame(my_lgl = my_lgl))

  my_cplx <- complex(real = 1:2, imaginary = 3:4)
  expect_identical(to_df(my_cplx), data.frame(my_cplx = my_cplx))

  my_raw <- as.raw(c(1L, 2L))
  expect_identical(to_df(my_raw), data.frame(my_raw = my_raw))

  my_fct <- factor(c("a", "b"))
  expect_identical(to_df(my_fct), data.frame(my_fct = my_fct))
})

test_that("to_df() errors for inline vector expressions (#203)", {
  expect_pkg_error_classes(
    to_df(c("a", "b", "c")),
    "stbl",
    "coerce",
    "data.frame"
  )
  expect_pkg_error_classes(to_df(c(1.5, 2.5)), "stbl", "coerce", "data.frame")
})

test_that("to_df.default() errors for non-convertible types (#201, #377)", {
  expect_pkg_error_snapshot(
    to_df(as.Date("2024-01-01")),
    "stbl",
    "coerce",
    "data.frame"
  )
})

test_that("to_data_frame() exists (#201)", {
  expect_identical(to_data_frame(mtcars), mtcars)
})

test_that("to_df() converts an empty list to an empty data frame (#392)", {
  expect_identical(to_df(list()), data.frame())
})

test_that("to_df() still rejects unnamed non-empty lists (#392)", {
  expect_pkg_error_classes(to_df(list(1)), "stbl", "bad_named")
})

test_that("to_df() accepts x_class for every method (#419)", {
  expect_identical(to_df(data.frame(a = 1), x_class = "a"), data.frame(a = 1))
  expect_null(to_df(NULL, x_class = "a"))
})

test_that("to_df() passes used dots to as.data.frame() (#444)", {
  expect_identical(
    to_df(list(a = "x"), stringsAsFactors = TRUE),
    data.frame(a = factor("x"))
  )
  expect_identical(to_df(list(), stringsAsFactors = TRUE), data.frame())
})

test_that("to() names a data frame column after the variable (#462)", {
  chr <- c("a", "b")
  expect_identical(to(chr, data.frame()), data.frame(chr = chr))
  expect_pkg_error_classes(
    to(c("a", "b"), data.frame()),
    "stbl",
    "coerce",
    "data.frame"
  )
  expect_identical(
    to_df(c("a", "b"), x_arg = "given"),
    data.frame(given = c("a", "b"))
  )
})
