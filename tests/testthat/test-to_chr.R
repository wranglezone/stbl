test_that("to_chr() works for chrs (#22)", {
  expect_identical(to_chr("a"), "a")

  given <- letters
  expect_identical(
    to_chr(given),
    given
  )

  given[[4]] <- NA
  expect_identical(
    to_chr(given),
    given
  )
})

test_that("to_chr() works for NULL (#22)", {
  given <- NULL
  expect_identical(
    to_chr(given),
    given
  )
})

test_that("to_chr() respects allow_null (#22)", {
  given <- NULL
  expect_pkg_error_snapshot(
    to_chr(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_to_chr(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

test_that("to_chr() works for other things (#22)", {
  given <- 1:10
  expect_identical(
    to_chr(given),
    as.character(given)
  )
  given <- given + 0.1
  expect_identical(
    to_chr(given),
    as.character(given)
  )
  given <- c(TRUE, FALSE, TRUE)
  expect_identical(
    to_chr(given),
    as.character(given)
  )
})

test_that("to_chr() tries to flatten lists (#22)", {
  expect_identical(
    to_chr(list("a", "b")),
    c("a", "b")
  )
  expect_identical(
    to_chr(list(1, 2)),
    c("1", "2")
  )
  expect_identical(
    to_chr(list("a")),
    "a"
  )
  expect_identical(
    to_chr(list(list("a"))),
    "a"
  )
  expect_identical(
    to_chr(list(list("a"), "b")),
    c("a", "b")
  )
})

test_that("to_chr() evaluates non-function quosures before conversion (#451)", {
  value <- "hello"
  expect_identical(to_chr(rlang::quo(value)), "hello")
  expect_identical(to_chr(rlang::quo(1L)), "1")
  expect_identical(to_chr(rlang::quo(list("a", 1L))), c("a", "1"))
  expect_null(to_chr(rlang::quo(NULL)))
  expect_pkg_error_snapshot(
    to_chr(rlang::quo(NULL), allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_identical(
    to_chr(list(rlang::quo(value)), coerce_function = TRUE),
    "hello"
  )
  expect_identical(
    to_chr(rlang::quo(list(mean)), coerce_function = TRUE),
    "mean"
  )
})

test_that("to_chr() evaluates list elements only once (#451)", {
  calls <- 0L
  make_fn <- function() {
    calls <<- calls + 1L
    rlang::quo(mean)
  }
  expect_identical(
    to_chr(list(make_fn()), coerce_function = TRUE),
    "base::mean"
  )
  expect_identical(calls, 1L)
})

test_that("to_chr() preserves computed function values in lists (#451)", {
  expect_identical(to_chr(list(identity(mean)), coerce_function = TRUE), "mean")
})

test_that("to_chr() rejects NULL list elements without dropping them (#451)", {
  expect_pkg_error_snapshot(
    to_chr(list(NULL, "a"), coerce_function = TRUE),
    "stbl",
    "incompatible_values",
    "character"
  )
  expect_pkg_error_snapshot(
    to_chr(list(rlang::quo(NULL), "a"), coerce_function = TRUE),
    "stbl",
    "incompatible_values",
    "character"
  )
})

test_that("to_chr() rejects functions by default (#393)", {
  expect_pkg_error_snapshot(
    to_chr(mean),
    "stbl",
    "bad_function"
  )
  expect_pkg_error_snapshot(
    to_chr_scalar(mean),
    "stbl",
    "bad_function"
  )
  expect_pkg_error_snapshot(
    stabilize_chr(mean),
    "stbl",
    "bad_function"
  )
  expect_pkg_error_snapshot(
    stabilize_chr_scalar(mean),
    "stbl",
    "bad_function"
  )
  expect_pkg_error_snapshot(
    wrapped_to_chr(mean),
    "stbl",
    "bad_function"
  )
  expect_pkg_error_snapshot(
    to_chr(function(x) x),
    "stbl",
    "bad_function"
  )
})

test_that("to_chr() converts named functions with coerce_function = TRUE (#251, #393)", {
  expect_identical(to_chr(mean, coerce_function = TRUE), "base::mean")
  expect_identical(to_chr(abs, coerce_function = TRUE), "base::abs") # primitive
  expect_identical(
    to_chr(base::mean, coerce_function = TRUE),
    "base::mean"
  ) # qualified call

  # User-defined function: returns its name
  my_fn <- function(x) x + 1
  expect_identical(to_chr(my_fn, coerce_function = TRUE), "my_fn")

  # Aliased: function held under a name not in its namespace, returns the name
  given <- mean
  expect_identical(to_chr(given, coerce_function = TRUE), "given")

  # Aliased: name exists in namespace but body differs
  local({
    abs <- mean
    expect_identical(to_chr(abs, coerce_function = TRUE), "abs")
  })

  # Works through the full chr family
  expect_identical(
    to_chr_scalar(mean, coerce_function = TRUE),
    "base::mean"
  )
  expect_identical(
    stabilize_chr(mean, coerce_function = TRUE),
    "base::mean"
  )
  expect_identical(
    stabilize_chr_scalar(mean, coerce_function = TRUE),
    "base::mean"
  )

  # Without {{ }}, the wrapper's parameter name is returned
  expect_identical(wrapped_to_chr(mean, coerce_function = TRUE), "val")

  # With {{ }}, the original call-site symbol is preserved
  wrapper_embrace <- function(fn) to_chr({{ fn }}, coerce_function = TRUE)
  expect_identical(wrapper_embrace(mean), "base::mean")
  expect_identical(wrapper_embrace(abs), "base::abs")
})

test_that("to_chr() converts functions inside lists when allowed (#451)", {
  expect_identical(to_chr(list(mean), coerce_function = TRUE), "mean")
  my_fn <- function(x) x
  expect_identical(to_chr(list(my_fn), coerce_function = TRUE), "my_fn")
  expect_identical(
    to_chr(list(named = mean), coerce_function = TRUE),
    c(named = "mean")
  )
  expect_identical(
    to_chr(list(base::mean), coerce_function = TRUE),
    "base::mean"
  )
  expect_identical(
    to_chr(list(rlang::quo(mean)), coerce_function = TRUE),
    "base::mean"
  )
  expect_identical(to_chr(list(list(mean)), coerce_function = TRUE), "mean")

  given <- list(my_fn)
  expect_identical(to_chr(given, coerce_function = TRUE), "my_fn")
  given <- list(list(my_fn))
  expect_identical(to_chr(given, coerce_function = TRUE), "my_fn")
  expect_identical(
    stbl:::.to_chr_impl.list(list(mean), coerce_function = TRUE, x_quo = NULL),
    "mean"
  )

  expect_pkg_error_snapshot(
    to_chr(list(function(x) x), coerce_function = TRUE),
    "stbl",
    "coerce",
    "character"
  )
  expect_pkg_error_classes(
    stbl:::.to_chr_impl.list(
      list(function(x) x + 100),
      coerce_function = TRUE,
      x_quo = NULL
    ),
    "stbl",
    "coerce",
    "character"
  )
})

test_that("list conversion helpers preserve function names (#451)", {
  expect_identical(
    stbl:::.chr_list_exprs(list(mean), rlang::expr(list(mean))),
    list(rlang::expr(mean))
  )
  expect_null(stbl:::.chr_list_exprs(list(mean), rlang::expr(given)))
  expect_identical(
    to_chr(list("a", mean), coerce_function = TRUE),
    c("a", "mean")
  )
  expect_pkg_error_classes(
    .stbl_to(mean, "", args = list(coerce_function = TRUE)),
    "stbl",
    "coerce",
    "character"
  )
})

test_that("to_chr() errors for anonymous functions (#251, #377, #393)", {
  expect_pkg_error_snapshot(
    to_chr(function(x) x, coerce_function = TRUE),
    "stbl",
    "coerce",
    "character"
  )

  # Without {{ }}, the wrapper's parameter name is used, so no error
  expect_identical(
    wrapped_to_chr(function(x) x, coerce_function = TRUE),
    "val"
  )
})

test_that("to_chr() fails gracefully for weird cases (#22, #273, #310, #377)", {
  given <- list(mean)
  expect_pkg_error_snapshot(
    to_chr(given),
    "stbl",
    "incompatible_values",
    "character"
  )
  expect_pkg_error_snapshot(
    wrapped_to_chr(given),
    "stbl",
    "incompatible_values",
    "character"
  )

  given <- list("x", mean)
  expect_pkg_error_snapshot(
    to_chr(given),
    "stbl",
    "incompatible_values",
    "character"
  )
  expect_pkg_error_snapshot(
    wrapped_to_chr(given),
    "stbl",
    "incompatible_values",
    "character"
  )

  given <- mtcars
  expect_pkg_error_snapshot(
    to_chr(given),
    "stbl",
    "coerce",
    "character"
  )
  expect_pkg_error_snapshot(
    wrapped_to_chr(given),
    "stbl",
    "coerce",
    "character"
  )

  given <- list(a = 1, b = 1:5)
  expect_pkg_error_snapshot(
    to_chr(given),
    "stbl",
    "incompatible_values",
    "character"
  )
  expect_pkg_error_snapshot(
    wrapped_to_chr(given),
    "stbl",
    "incompatible_values",
    "character"
  )
})

test_that("to_chr_scalar() allows length-1 chrs through (#22, #189)", {
  expect_identical(
    to_chr_scalar("a"),
    "a"
  )
  expect_null(to_chr_scalar(NULL, allow_null = TRUE))
})

test_that("to_chr_scalar() errors for non-scalars (#22)", {
  given <- letters
  expect_pkg_error_snapshot(
    to_chr_scalar(given),
    "stbl",
    "non_scalar"
  )
  expect_pkg_error_snapshot(
    wrapped_to_chr_scalar(given),
    "stbl",
    "non_scalar"
  )
})

test_that("to_chr_scalar() errors for unconvertible types (#22, #273, #310, #377)", {
  given <- list(a = 1:10)
  expect_pkg_error_snapshot(
    to_chr_scalar(given),
    "stbl",
    "incompatible_values",
    "character"
  )
  expect_pkg_error_snapshot(
    wrapped_to_chr_scalar(given),
    "stbl",
    "incompatible_values",
    "character"
  )
})

test_that("to_chr_scalar() respects allow_null (#22, #189)", {
  given <- NULL
  expect_pkg_error_snapshot(
    to_chr_scalar(given),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_to_chr_scalar(given),
    "stbl",
    "bad_null"
  )
})

test_that("to_chr_scalar respects allow_zero_length (#22, #43, #45, #189)", {
  given <- character()
  expect_pkg_error_snapshot(
    to_chr_scalar(given),
    "stbl",
    "bad_empty"
  )
})

test_that("to_character() exists (#164)", {
  expect_no_error(to_character(TRUE))
})

test_that("to_character_scalar() exists (#164)", {
  expect_no_error(to_character_scalar(TRUE))
})

test_that("to_chr() works for ints via C (#241)", {
  expect_identical(to_chr(1L), "1")
  expect_identical(to_chr(1:5), as.character(1:5))
  expect_identical(to_chr(NA_integer_), NA_character_)
})

test_that("to_chr() works for lgls via C (#241)", {
  expect_identical(to_chr(TRUE), "TRUE")
  expect_identical(to_chr(FALSE), "FALSE")
  expect_identical(to_chr(NA), NA_character_)
  expect_identical(
    to_chr(c(TRUE, FALSE, NA)),
    c("TRUE", "FALSE", NA_character_)
  )
})

test_that("to_chr() works for dbls via C (#241)", {
  expect_identical(to_chr(1.5), "1.5")
  expect_identical(to_chr(NA_real_), NA_character_)
  expect_identical(to_chr(Inf), "Inf")
  expect_identical(to_chr(-Inf), "-Inf")
  expect_identical(to_chr(NaN), "NaN")
})

test_that("to_chr() works for fcts via C (#241)", {
  given <- factor(c("a", "b", NA, "a"))
  expect_identical(to_chr(given), c("a", "b", NA_character_, "a"))

  given <- factor(c("x", "y"), levels = c("x", "y", "z"))
  expect_identical(to_chr(given), c("x", "y"))
})

test_that("to_chr() converts formulas to readable strings (#259)", {
  expect_identical(to_chr(y ~ x), "y ~ x")
  expect_identical(to_chr(~ y + x), "~ y + x")
})

test_that("to_chr() formats conditions with full class hierarchy (#258, #377)", {
  stbl_abort_cnd <- rlang::catch_cnd(
    .stbl_abort("A message.", "a_subclass"),
    classes = "error"
  )
  expect_identical(
    to_chr(stbl_abort_cnd),
    paste0(
      "<",
      paste(class(stbl_abort_cnd), collapse = "/"),
      ">\n",
      conditionMessage(stbl_abort_cnd)
    )
  )
  expect_false(endsWith(to_chr(stbl_abort_cnd), "\n"))

  cant_convert_cnd <- rlang::catch_cnd(
    .stop_cant_convert("character", "integer", "x", rlang::current_env()),
    classes = "error"
  )
  expect_identical(
    to_chr(cant_convert_cnd),
    paste0(
      "<",
      paste(class(cant_convert_cnd), collapse = "/"),
      ">\n",
      conditionMessage(cant_convert_cnd)
    )
  )
  expect_false(endsWith(to_chr(cant_convert_cnd), "\n"))

  warning_cnd <- rlang::catch_cnd(
    warning("heads up"),
    classes = "warning"
  )
  expect_identical(
    to_chr(warning_cnd),
    paste0(
      "<",
      paste(class(warning_cnd), collapse = "/"),
      ">\n",
      conditionMessage(warning_cnd)
    )
  )
  expect_false(endsWith(to_chr(warning_cnd), "\n"))

  expect_snapshot({
    cat(to_chr(stbl_abort_cnd), "\n", sep = "")
    cat(to_chr(cant_convert_cnd), "\n", sep = "")
    cat(to_chr(warning_cnd), "\n", sep = "")
  })
})

test_that("to_chr() falls back to as.character() for other types (#noissue)", {
  # complex
  expect_identical(to_chr(1 + 2i), "1+2i")
  expect_identical(to_chr(1 + 0i), "1+0i")

  # Date — ISO 8601 format
  expect_identical(to_chr(as.Date("2026-01-15")), "2026-01-15")

  # POSIXct — format is timezone-dependent, just verify the type
  expect_type(
    to_chr(as.POSIXct("2026-01-15 12:00:00", tz = "UTC")),
    "character"
  )

  # raw — lowercase hex
  expect_identical(to_chr(as.raw(c(0x0a, 0xff))), c("0a", "ff"))
})

test_that("to_chr() errors for types that can't be converted (#377)", {
  given <- new.env()
  expect_pkg_error_snapshot(
    to_chr(given),
    "stbl",
    "coerce",
    "character"
  )
  expect_pkg_error_snapshot(
    wrapped_to_chr(given),
    "stbl",
    "coerce",
    "character"
  )
})

test_that("to_chr() errors for unused dots (#444)", {
  expect_dots_not_empty_errors(
    to_chr,
    list("a", 1L, 1.5, list("a"), NULL, factor("a"))
  )
  expect_dots_not_empty_errors(to_chr_scalar, list("a", 1L))
})
