test_that("to_chr() works for chrs (#22)", {
  expect_identical(to_chr("a"), "a")
  given <- c("a", NA)
  expect_identical(to_chr(given), given)
})

test_that("to_chr() works for NULL (#22)", {
  expect_null(to_chr(NULL))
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

test_that("to_chr() converts ints, lgls, and dbls via C (#22, #241)", {
  expect_identical(to_chr(c(1L, NA)), c("1", NA))
  expect_identical(to_chr(c(TRUE, FALSE, NA)), c("TRUE", "FALSE", NA))
  expect_identical(
    to_chr(c(1.5, NA, Inf, -Inf, NaN)),
    c("1.5", NA, "Inf", "-Inf", "NaN")
  )
})

test_that("to_chr() works for fcts via C (#241)", {
  given <- factor(c("a", "b", NA, "a"), levels = c("a", "b", "z"))
  expect_identical(to_chr(given), c("a", "b", NA, "a"))
})

test_that("to_chr() tries to flatten lists (#22)", {
  expect_identical(to_chr(list("a", 2)), c("a", "2"))
  expect_identical(to_chr(list(list("a"), "b")), c("a", "b"))
})

test_that("to_chr() evaluates non-function quosures before conversion (#451)", {
  value <- "hello"
  expect_identical(to_chr(rlang::quo(value)), "hello")
  expect_identical(
    to_chr(list(rlang::quo(value)), coerce_function = TRUE),
    "hello"
  )
  expect_identical(
    to_chr(rlang::quo(list(mean)), coerce_function = TRUE),
    "base::mean"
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

test_that("to_chr() rejects NULL list elements without dropping them (#451)", {
  expect_pkg_error_snapshot(
    to_chr(list(NULL, "a"), coerce_function = TRUE),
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
    wrapped_to_chr(mean),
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
  expect_identical(to_chr_scalar(mean, coerce_function = TRUE), "base::mean")
  expect_identical(stabilize_chr(mean, coerce_function = TRUE), "base::mean")
  expect_identical(
    stabilize_chr_scalar(mean, coerce_function = TRUE),
    "base::mean"
  )

  # Without {{ }}, the wrapper's parameter name is returned
  expect_identical(wrapped_to_chr(mean, coerce_function = TRUE), "val")

  # With {{ }}, the original call-site symbol is preserved
  wrapper_embrace <- function(fn) to_chr({{ fn }}, coerce_function = TRUE)
  expect_identical(wrapper_embrace(mean), "base::mean")
})

test_that("to_chr() converts functions written inside list() (#451)", {
  my_fn <- function(x) x
  expect_identical(
    to_chr(
      list(named = mean, my_fn, base::as.numeric, rlang::quo(mean), list(mean)),
      coerce_function = TRUE
    ),
    c(named = "base::mean", "my_fn", "base::as.numeric", rep("base::mean", 2))
  )
})

test_that("to_chr() looks up functions in stored lists (#451)", {
  given <- list(cli::cli_abort)
  expect_identical(
    given |> to_chr(coerce_function = TRUE),
    "cli::cli_abort"
  )
  expect_identical(
    to_chr_scalar(given, coerce_function = TRUE),
    "cli::cli_abort"
  )
  given <- list(list(cli::cli_abort))
  expect_identical(to_chr(given, coerce_function = TRUE), "cli::cli_abort")
})

test_that("to_chr() doesn't evaluate unrelated bindings (#451)", {
  delayedAssign("lazy", stop("lazy binding was forced"))
  makeActiveBinding(
    "active",
    function() stop("active binding was called"),
    environment()
  )
  my_fn <- function(x) x
  given <- list(my_fn)
  expect_identical(to_chr(given, coerce_function = TRUE), "my_fn")
})

test_that("to_chr() errors for functions with several names (#451)", {
  given <- list(base::as.numeric)
  expect_pkg_error_snapshot(
    to_chr(given, coerce_function = TRUE),
    "stbl",
    "coerce",
    "character"
  )
})

test_that("to_chr() errors when no name can be found (#451)", {
  make_fn <- function() function(x) x
  given <- list(make_fn())
  expect_pkg_error_snapshot(
    to_chr(given, coerce_function = TRUE),
    "stbl",
    "coerce",
    "character"
  )
})

test_that("to_chr() rejects quosured functions in lists by default (#451)", {
  given <- list(rlang::quo(mean))
  expect_pkg_error_snapshot(
    to_chr(given),
    "stbl",
    "incompatible_values",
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
  expect_pkg_error_snapshot(
    to_chr(list(function(x) x), coerce_function = TRUE),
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
  given <- list("x", mean)
  expect_pkg_error_snapshot(
    to_chr(given),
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

  given <- list(a = 1, b = 1:5)
  expect_pkg_error_snapshot(
    to_chr(given),
    "stbl",
    "incompatible_values",
    "character"
  )
})

test_that("to_chr_scalar() allows length-1 chrs through (#22, #189)", {
  expect_identical(to_chr_scalar("a"), "a")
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
})

test_that("to_chr_scalar() respects allow_null (#22, #189)", {
  given <- NULL
  expect_pkg_error_snapshot(
    to_chr_scalar(given),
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

test_that("to_character() and to_character_scalar() exist (#164)", {
  expect_identical(to_character(TRUE), "TRUE")
  expect_identical(to_character_scalar(TRUE), "TRUE")
})

test_that("to_chr() converts formulas to readable strings (#259)", {
  expect_identical(to_chr(y ~ x), "y ~ x")
  expect_identical(to_chr(~ y + x), "~ y + x")
})

test_that("to_chr() formats conditions with full class hierarchy (#258, #377)", {
  given <- rlang::catch_cnd(
    .stbl_abort("A message.", "a_subclass"),
    classes = "error"
  )
  expect_identical(
    to_chr(given),
    paste0(
      "<",
      paste(class(given), collapse = "/"),
      ">\n",
      conditionMessage(given)
    )
  )
})

test_that("to_chr() falls back to as.character() for other types (#noissue)", {
  expect_identical(to_chr(1 + 2i), "1+2i")
  expect_identical(to_chr(as.Date("2026-01-15")), "2026-01-15")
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
})

test_that("to_chr() errors for unused dots (#444)", {
  expect_dots_not_empty_errors(to_chr, list("a"))
  expect_dots_not_empty_errors(to_chr_scalar, list("a"))
})

test_that("the chr family and to() name listed functions like to_chr() (#451)", {
  # Only the list() expression can choose between the names of as.numeric.
  expected <- "base::as.numeric"
  expect_identical(
    to_chr_scalar(list(as.numeric), coerce_function = TRUE),
    expected
  )
  expect_identical(
    stabilize_chr(list(as.numeric), coerce_function = TRUE),
    expected
  )
  expect_identical(
    stabilize_chr_scalar(list(as.numeric), coerce_function = TRUE),
    expected
  )
  expect_identical(
    to(list(as.numeric), character(), coerce_function = TRUE),
    expected
  )
})

test_that("to_chr() can't name a bare function passed from C (#451)", {
  expect_pkg_error_snapshot(
    .stbl_to(mean, "", args = list(coerce_function = TRUE)),
    "stbl",
    "coerce",
    "character"
  )
})
