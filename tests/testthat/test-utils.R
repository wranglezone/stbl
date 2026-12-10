test_that(".glue2() works with custom delimiters", {
  local_var <- "test"
  expect_equal(.glue2("A {local_var} message."), "A {local_var} message.")
  expect_equal(.glue2("A [local_var] message."), "A test message.")
})

test_that(".cli_escape() escapes curly braces", {
  expect_equal(.cli_escape("{message}"), "{{message}}")
  expect_equal(.cli_escape("{{message}}"), "{{{{message}}}}")
  expect_equal(.cli_escape("no braces"), "no braces")
})

test_that(".cli_mark() wraps text in cli markup", {
  expect_equal(.cli_mark("text", "val"), "{.val text}")
  expect_equal(.cli_mark("text", "var"), "{.var text}")
})

test_that("%&&% works as expected", {
  expect_null(NULL %&&% "value")
  expect_equal("not null" %&&% "value", "value")
  expect_equal(TRUE %&&% "value", "value")
})

test_that(".find_failures() works", {
  x <- c("a", "b", "c")
  check_fn <- function(vec, val) {
    vec == val
  }

  expect_null(.find_failures(x, NULL, check_fn))
  expect_null(.find_failures(x, "d", check_fn))
  expect_equal(.find_failures(x, "b", check_fn), 2)
  expect_equal(.find_failures(c(x, "b"), "b", check_fn), c(2, 4))
})

test_that(".copy_names() copies names only when they apply (#8)", {
  given <- c(a = 1L, b = 2L)
  expect_named(.copy_names(1:2, given), c("a", "b"))
  expect_identical(.copy_names(1:2, 1:2), 1:2)
  expect_named(.copy_names(c(x = 1L, y = 2L), given), c("x", "y"))
  expect_null(names(.copy_names(1L, given)))
})

test_that(".as_chr_named() keeps names (#8)", {
  expect_identical(
    .as_chr_named(factor(c(a = "x", b = "y"))),
    c(a = "x", b = "y")
  )
})

test_that(".find_range_failures() returns NULL without a bound (#440)", {
  expect_null(.find_range_failures(hms::hms(1), NULL, "low"))
})

test_that(".find_range_failures() returns NULL when nothing fails (#440)", {
  expect_null(.find_range_failures(c(1, 5, NA), 0, "low"))
  expect_null(.find_range_failures(double(), 0, "high"))
})

test_that(".find_range_failures() returns locations for each direction (#440)", {
  given <- c(1, 5, NA, 3)
  expect_identical(.find_range_failures(given, 3, "low"), 1L)
  expect_identical(.find_range_failures(given, 3, "high"), 2L)
})

test_that(".find_range_failures() ignores an NA bound (#440)", {
  expect_null(.find_range_failures(c(1, 5), NA_real_, "low"))
})

test_that(".find_range_failures() supports exclusive bounds (#441)", {
  given <- c(1L, 3L, 5L)
  expect_identical(.find_range_failures(given, 3, "low"), 1L)
  expect_identical(.find_range_failures(given, 3, "low", exclusive = TRUE), 1:2)
  expect_identical(
    .find_range_failures(given, 3, "high", exclusive = TRUE),
    2:3
  )
})

test_that(".find_range_failures() handles date-like classes (#440)", {
  expect_identical(
    .find_range_failures(hms::hms(c(1, 5, NA)), hms::hms(3), "high"),
    2L
  )
  expect_identical(
    .find_range_failures(
      as.Date(c("2024-01-01", "2024-03-01")),
      as.Date("2024-02-01"),
      "low"
    ),
    1L
  )
  given <- as.POSIXct(c("2024-01-01", "2024-03-01"), tz = "UTC")
  expect_identical(
    .find_range_failures(given, as.POSIXct("2024-02-01", tz = "UTC"), "high"),
    2L
  )
})

test_that(".find_range_failures() errors for a bad direction (#440)", {
  check_it <- function(x) .find_range_failures(x, 1, "middle")
  expect_snapshot(check_it(1), error = TRUE)
})

test_that(".describe_failure_range() returns NULL without failures (#441)", {
  expect_null(.describe_failure_range(1, NULL, "low", 2, x_arg = "x"))
})

test_that(".describe_failure_range() describes a single failing value (#441)", {
  expect_identical(
    unname(.describe_failure_range(1, 1L, "low", 2, x_arg = "x")),
    c(
      format_inline("{.arg x} must be >= 2."),
      format_inline("{.val {1}} is too low.")
    )
  )
  expect_identical(
    names(.describe_failure_range(1, 1L, "high", 0, x_arg = "x")),
    c("", "x")
  )
})

test_that(".describe_failure_range() describes multiple failures (#441)", {
  res <- .describe_failure_range(c(1, 5, 0), c(1L, 3L), "low", 2, x_arg = "x")
  expect_identical(names(res), c("", "i", "x", "x"))
  expect_identical(
    unname(res),
    c(
      format_inline("{.arg x} must be >= 2."),
      "Some values are too low.",
      format_inline("Locations: {c(1L, 3L)}"),
      format_inline("Values: {c(1, 0)}")
    )
  )
})

test_that(".describe_failure_range() drops the equals sign for exclusive bounds (#441)", {
  low <- .describe_failure_range(1, 1L, "low", 1, x_arg = "x", exclusive = TRUE)
  expect_identical(unname(low[[1]]), format_inline("{.arg x} must be > 1."))
  high <- .describe_failure_range(
    1,
    1L,
    "high",
    1,
    x_arg = "x",
    exclusive = TRUE
  )
  expect_identical(unname(high[[1]]), format_inline("{.arg x} must be < 1."))
})

test_that(".describe_failure_range() formats the bound and values with format_value (#441)", {
  res <- .describe_failure_range(
    as.Date("2024-01-01"),
    1L,
    "low",
    as.Date("2024-02-01"),
    x_arg = "x",
    format_value = as.character
  )
  expect_identical(
    unname(res),
    c(
      format_inline("{.arg x} must be >= 2024-02-01."),
      format_inline("{.val {'2024-01-01'}} is too low.")
    )
  )
})

test_that(".check_range() passes silently when nothing fails (#441)", {
  expect_null(.check_range(c(1, 2, NA), 0, 3, x_arg = "x", call = NULL))
  expect_null(.check_range(c(1, 2), x_arg = "x", call = NULL))
  expect_null(.check_range(c(1, 2), NA_real_, NA_real_, x_arg = "x"))
})

test_that(".check_range() errors for a value below the minimum (#441)", {
  check_it <- function(x) .check_range(x, min_value = 2, x_arg = "x")
  expect_pkg_error_snapshot(check_it(1), "stbl", "outside_range")
  expect_pkg_error_snapshot(check_it(c(1, 5, 0)), "stbl", "outside_range")
})

test_that(".check_range() errors for a value above the maximum (#441)", {
  check_it <- function(x) .check_range(x, max_value = 2, x_arg = "x")
  expect_pkg_error_snapshot(check_it(3), "stbl", "outside_range")
})

test_that(".check_range() errors for exclusive bounds (#441)", {
  check_it <- function(x) {
    .check_range(
      x,
      exclusive_min_value = 2,
      exclusive_max_value = 4,
      x_arg = "x"
    )
  }
  expect_pkg_error_snapshot(check_it(c(2, 3, 4)), "stbl", "outside_range")
})

test_that(".check_range() reports every failing bound with sorted locations (#441)", {
  given <- c(5, 1, 3, 3, 0)
  err <- expect_pkg_error_classes(
    .check_range(
      given,
      min_value = 2,
      max_value = 4,
      exclusive_min_value = 3,
      exclusive_max_value = 3,
      x_arg = "x"
    ),
    "stbl",
    "outside_range"
  )
  expect_identical(err$locations, 1:5)
})

test_that(".check_range() uses format_value for date-times (#441)", {
  check_it <- function(x) {
    .check_range(
      x,
      min_value = as.POSIXct("2024-02-01", tz = "UTC"),
      format_value = function(v) format(v, usetz = TRUE),
      x_arg = "x"
    )
  }
  expect_pkg_error_snapshot(
    check_it(as.POSIXct("2024-01-01", tz = "UTC")),
    "stbl",
    "outside_range"
  )
})
