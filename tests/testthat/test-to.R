# identity conversions ---------------------------------------------------------

test_that("to() returns logical unchanged (#182)", {
  given <- c(TRUE, FALSE, NA)
  expect_identical(to(given, logical()), given)
})

test_that("to() returns integer unchanged (#182)", {
  given <- 1:5
  expect_identical(to(given, integer()), given)
})

test_that("to() returns double unchanged (#182)", {
  given <- c(1.5, 2.5, NA_real_)
  expect_identical(to(given, double()), given)
})

test_that("to() returns character unchanged (#182)", {
  given <- c("a", "b", NA_character_)
  expect_identical(to(given, character()), given)
})

# NULL input -------------------------------------------------------------------

test_that("to() passes NULL through unchanged (#182)", {
  expect_null(to(NULL, integer()))
  expect_null(to(NULL, double()))
  expect_null(to(NULL, character()))
  expect_null(to(NULL, logical()))
})

# to logical -------------------------------------------------------------------

test_that("to() converts integer to logical (#182)", {
  expect_identical(to(1L, logical()), TRUE)
  expect_identical(to(0L, logical()), FALSE)
  expect_identical(to(NA_integer_, logical()), NA)
})

test_that("to() converts double to logical (#182)", {
  expect_identical(to(1.0, logical()), TRUE)
  expect_identical(to(0.0, logical()), FALSE)
  expect_identical(to(NA_real_, logical()), NA)
})

test_that("to() converts character to logical (#182)", {
  expect_identical(to("TRUE", logical()), TRUE)
  expect_identical(to("FALSE", logical()), FALSE)
  expect_identical(to(NA_character_, logical()), NA)
})

test_that("to() errors for incompatible character -> logical (#182, #401)", {
  expect_pkg_error_classes(
    to("xyz", logical()),
    "stbl",
    "incompatible_values",
    "logical"
  )
})

test_that("to() converts factor to logical (#182)", {
  fct <- factor(c("TRUE", "FALSE"))
  expect_identical(to(fct, logical()), c(TRUE, FALSE))
})

test_that("to() errors for incompatible factor -> logical (#182, #401)", {
  fct <- factor(c("a", "b"))
  expect_pkg_error_classes(
    to(fct, logical()),
    "stbl",
    "incompatible_values",
    "logical"
  )
})

test_that("to() converts list to logical (#182)", {
  expect_identical(to(list(TRUE, FALSE), logical()), c(TRUE, FALSE))
})

# to integer -------------------------------------------------------------------

test_that("to() converts logical to integer (#182)", {
  expect_identical(to(TRUE, integer()), 1L)
  expect_identical(to(FALSE, integer()), 0L)
  expect_identical(to(NA, integer()), NA_integer_)
})

test_that("to() converts double to integer (#182)", {
  expect_identical(to(1.0, integer()), 1L)
  expect_identical(to(c(1.0, 2.0, NA_real_), integer()), c(1L, 2L, NA_integer_))
})

test_that("to() errors for double -> integer with precision loss (#182, #401)", {
  expect_pkg_error_classes(
    to(1.5, integer()),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("to() converts character to integer (#182)", {
  expect_identical(to("1", integer()), 1L)
  expect_identical(to(c("1", "2"), integer()), c(1L, 2L))
})

test_that("to() errors for incompatible character -> integer (#182, #401)", {
  expect_pkg_error_classes(
    to("abc", integer()),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("to() converts factor to integer (#182)", {
  fct <- factor(c("1", "2", "3"))
  expect_identical(to(fct, integer()), c(1L, 2L, 3L))
})

test_that("to() converts list to integer (#182)", {
  expect_identical(to(list(1L, 2L), integer()), c(1L, 2L))
})

# to double --------------------------------------------------------------------

test_that("to() converts integer to double (#182)", {
  expect_identical(to(1L, double()), 1.0)
  expect_identical(to(c(1L, 2L, NA_integer_), double()), c(1.0, 2.0, NA_real_))
})

test_that("to() converts logical to double (#182)", {
  expect_identical(to(TRUE, double()), 1.0)
  expect_identical(to(FALSE, double()), 0.0)
})

test_that("to() converts character to double (#182)", {
  expect_identical(to("3.14", double()), 3.14)
  expect_identical(to(c("1", "2.5"), double()), c(1.0, 2.5))
})

test_that("to() errors for incompatible character -> double (#182, #401)", {
  expect_pkg_error_classes(
    to("xyz", double()),
    "stbl",
    "incompatible_values",
    "double"
  )
})

test_that("to() converts factor to double (#182)", {
  fct <- factor(c("1.5", "2.5"))
  expect_identical(to(fct, double()), c(1.5, 2.5))
})

test_that("to() converts list to double (#182)", {
  expect_identical(to(list(1.0, 2.0), double()), c(1.0, 2.0))
})

# to character -----------------------------------------------------------------

test_that("to() converts integer to character (#182)", {
  expect_identical(to(1L, character()), "1")
  expect_identical(to(c(1L, 2L), character()), c("1", "2"))
})

test_that("to() converts double to character (#182)", {
  expect_identical(to(1.5, character()), "1.5")
})

test_that("to() converts logical to character (#182)", {
  expect_identical(to(TRUE, character()), "TRUE")
  expect_identical(to(FALSE, character()), "FALSE")
})

test_that("to() converts factor to character (#182)", {
  fct <- factor(c("a", "b"))
  expect_identical(to(fct, character()), c("a", "b"))
})

test_that("to() converts list to character (#182)", {
  expect_identical(to(list("a", "b"), character()), c("a", "b"))
})

test_that("to() names listed functions like to_chr() (#451)", {
  expect_identical(
    to(list(as.numeric), character(), coerce_function = TRUE),
    "base::as.numeric"
  )
})

# to factor (R-level) ----------------------------------------------------------

test_that("to() converts character to factor using .to levels (#182)", {
  proto <- factor(levels = c("a", "b", "c"))
  result <- to("a", proto)
  expect_identical(class(result), "factor")
  expect_identical(levels(result), c("a", "b", "c"))
  expect_identical(as.character(result), "a")
})

test_that("to() converts integer to factor using .to levels (#182)", {
  proto <- factor(levels = c("1", "2", "3"))
  result <- to(1L, proto)
  expect_identical(class(result), "factor")
  expect_identical(as.character(result), "1")
})

test_that("to() passes levels through from factor .to (#182)", {
  proto <- factor(c("x", "y"), levels = c("x", "y", "z"))
  result <- to(c("x", "z"), proto)
  expect_identical(levels(result), c("x", "y", "z"))
})

test_that("to() respects explicit levels argument in to.factor (#182)", {
  proto <- factor(levels = c("a", "b", "c"))
  result <- to("a", proto, levels = c("a", "b"))
  expect_identical(levels(result), c("a", "b"))
})

test_that("to() preserves ordered input when converting to factor (#246)", {
  proto <- factor(levels = c("a", "b"))
  given <- ordered("a", levels = c("a", "b"))
  result <- to(given, proto)
  expect_s3_class(result, "ordered")
  expect_identical(levels(result), c("a", "b"))
})

test_that("to() uses orderedness from factor .to (#246)", {
  proto <- ordered(NA_character_, levels = c("a", "b"))
  result <- to("a", proto)
  expect_s3_class(result, "ordered")
  expect_identical(levels(result), c("a", "b"))
})

test_that("to() respects to_na argument in to.factor (#182)", {
  proto <- factor(levels = c("a", "b", "c"))
  result <- to(c("a", "b"), proto, to_na = "b")
  expect_true(is.na(result[[2L]]))
})

# to list (R-level) ------------------------------------------------------------

test_that("to() converts to list (#182)", {
  result <- to(1:3, list())
  expect_type(result, "list")
  expect_length(result, 3L)
})

test_that("to() treats language input as data for list targets (#366)", {
  given <- quote(a + b)
  expect_identical(to(given, list()), as.list(given))
})

test_that("to() accepts x_class for lists (#419)", {
  expect_identical(to(list(1), list(), x_class = "a"), list(1))
})

# allow_null -------------------------------------------------------------------

test_that("to() returns NULL by default when x is NULL (#182)", {
  expect_null(to(NULL, integer()))
  expect_null(to(NULL, double()))
  expect_null(to(NULL, character()))
  expect_null(to(NULL, logical()))
  expect_null(to(NULL, factor()))
  expect_null(to(NULL, list()))
})

test_that("to() errors when x is NULL and allow_null = FALSE (#182, #401)", {
  expect_pkg_error_classes(
    to(NULL, integer(), allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_classes(
    to(NULL, double(), allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_classes(
    to(NULL, character(), allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_classes(
    to(NULL, logical(), allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_classes(
    to(NULL, factor(), allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_classes(
    to(NULL, list(), allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

# to data frame ----------------------------------------------------------------

test_that("to() passes data frame through unchanged with data frame target (#182)", {
  df <- mtcars
  expect_identical(to(df, mtcars[0, ]), df)
})

test_that("to() converts list to data frame (#182)", {
  given <- list(name = c("Alice", "Bob"), age = c(30L, 25L))
  result <- to(given, data.frame())
  expect_s3_class(result, "data.frame")
  expect_equal(names(result), c("name", "age"))
})

test_that("to() converts vector to data frame (#182)", {
  given <- c("a", "b", "c")
  result <- to(given, data.frame())
  expected <- data.frame(x = c("a", "b", "c"), stringsAsFactors = FALSE)
  expect_identical(result, expected)
})

test_that("to() accepts x_class for df (#419)", {
  expect_identical(
    to(data.frame(a = 1), data.frame(), x_class = "a"),
    data.frame(a = 1)
  )
})

test_that("to() converts an empty list to an empty data frame (#392)", {
  expect_identical(to(list(), data.frame(a = 1)), data.frame())
})

# to NULL (target) --------------------------------------------------------------

test_that("to() returns NULL when .to is NULL (#182)", {
  expect_null(to(1L, NULL))
  expect_null(to("x", NULL))
  expect_null(to(c(1, 2, 3), NULL))
})

test_that("to() errors when .to is NULL and allow_null = FALSE (#182, #401)", {
  expect_pkg_error_classes(
    to(1L, NULL, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

# coerce_character -------------------------------------------------------------

test_that("to() respects coerce_character = FALSE for integer target (#182, #401)", {
  expect_pkg_error_classes(
    to("1", integer(), coerce_character = FALSE),
    "stbl",
    "coerce",
    "integer"
  )
})

test_that("to() respects coerce_character = FALSE for double target (#182, #401)", {
  expect_pkg_error_classes(
    to("1.5", double(), coerce_character = FALSE),
    "stbl",
    "coerce",
    "double"
  )
})

test_that("to() returns function names for character target (#395)", {
  expect_identical(to(mean, "a", coerce_function = TRUE), "base::mean")
  expect_identical(to(base::mean, "a", coerce_function = TRUE), "base::mean")
  expect_pkg_error_classes(to(mean, "a"), "stbl", "bad_function")
  expect_pkg_error_classes(
    to(function(x) x, "a", coerce_function = TRUE),
    "stbl",
    "coerce",
    "character"
  )
})

# to function ------------------------------------------------------------------

test_that("to() converts character to function (#250)", {
  expect_identical(to("mean", mean), mean)
  expect_identical(to("stats::median", mean), stats::median)
})

test_that("to() passes function through unchanged (#250)", {
  expect_identical(to(mean, mean), mean)
})

test_that("to() converts formula to function (#250)", {
  expect_identical(to(~ . + 1, mean), rlang::as_function(~ . + 1))
})

test_that("to() errors for non-convertible types to function (#250, #377)", {
  expect_snapshot(to(1L, mean), error = TRUE)
})

# to Date ----------------------------------------------------------------------

test_that("to() converts character to Date (#366)", {
  expect_identical(
    to("2024-01-01", as.Date("2024-01-01")),
    as.Date("2024-01-01")
  )
})

test_that("to() passes Date through unchanged (#366)", {
  given <- as.Date("2024-01-01")
  expect_identical(to(given, as.Date("2024-01-01")), given)
})

test_that("to() converts POSIXct to Date (#366, #435)", {
  given <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  expect_identical(
    to(given, as.Date("2024-01-01"), tz = "UTC"),
    as.Date("2024-01-01")
  )
})

test_that("to() errors for incompatible character -> Date (#366, #401)", {
  expect_pkg_error_classes(
    to("not-a-date", as.Date("2024-01-01")),
    "stbl",
    "incompatible_values",
    "date"
  )
})

test_that("treat_number_as passes through to() (#381, #435)", {
  expected <- as.Date("2024-01-01")
  expect_identical(
    to(1704110400, expected, treat_number_as = "seconds", tz = "UTC"),
    expected
  )
})

test_that("tz passes through to() (#381)", {
  expect_identical(
    to(
      1704067200,
      as.Date("2024-01-01"),
      tz = "America/Los_Angeles",
      treat_number_as = "seconds"
    ),
    as.Date("2023-12-31")
  )
})

# to POSIXct -------------------------------------------------------------------

test_that("to() converts character to POSIXct (#366)", {
  result <- to("2024-01-01T12:00:00Z", as.POSIXct("2024-01-01", tz = "UTC"))
  expect_s3_class(result, "POSIXct")
  expect_identical(result, as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
})

test_that("to() uses tzone from POSIXct .to (#366)", {
  proto <- as.POSIXct("2024-01-01", tz = "America/Chicago")
  result <- to("2024-01-01T12:00:00Z", proto)
  expect_identical(attr(result, "tzone"), "America/Chicago")
})

test_that("to() converts Date to POSIXct (#366)", {
  result <- to(as.Date("2024-01-01"), as.POSIXct("2024-01-01", tz = "UTC"))
  expect_s3_class(result, "POSIXct")
})

test_that("to() errors for incompatible character -> POSIXct (#366, #401)", {
  expect_pkg_error_classes(
    to("not-a-datetime", as.POSIXct("2024-01-01", tz = "UTC")),
    "stbl",
    "incompatible_values",
    "datetime"
  )
})

test_that("treat_number_as passes through to() (#372)", {
  expected <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  expect_identical(
    to(1704110400000, expected, treat_number_as = "milliseconds"),
    expected
  )
  expect_pkg_error_classes(
    to(1, expected, treat_number_as = "error"),
    "stbl",
    "coerce",
    "datetime"
  )
})

# to hms -----------------------------------------------------------------------

test_that("to() converts character to hms (#366)", {
  skip_if_not_installed("hms")
  expect_identical(
    to("13:20:00Z", hms::hms()),
    hms::as_hms("13:20:00")
  )
})

test_that("to() passes hms through unchanged (#366)", {
  skip_if_not_installed("hms")
  given <- hms::as_hms("13:20:00")
  expect_identical(to(given, hms::hms()), given)
})

test_that("to() errors for incompatible character -> hms (#366, #401)", {
  skip_if_not_installed("hms")
  expect_pkg_error_classes(
    to("not-a-time", hms::hms()),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("treat_number_as passes through to() (#387)", {
  expect_identical(
    to(0.5, hms::hms(), treat_number_as = "days"),
    hms::hms(43200)
  )
})

# to Period --------------------------------------------------------------------

test_that("to() converts character to Period (#366)", {
  skip_if_not_installed("lubridate")
  result <- to("P1Y", lubridate::period())
  expect_s4_class(result, "Period")
})

test_that("to() passes Period through unchanged (#366)", {
  skip_if_not_installed("lubridate")
  given <- lubridate::period(1, "year")
  expect_identical(to(given, lubridate::period()), given)
})

test_that("to() errors for incompatible character -> Period (#366, #401)", {
  skip_if_not_installed("lubridate")
  expect_pkg_error_classes(
    to("not-a-duration", lubridate::period()),
    "stbl",
    "incompatible_values",
    "duration"
  )
})

test_that("treat_number_as passes through to() (#382)", {
  expect_identical(
    to(1, lubridate::period(), treat_number_as = "days"),
    lubridate::period(day = 1)
  )
})

# vctrs fallback ---------------------------------------------------------------

test_that("to() falls back to vctrs::vec_cast for unknown prototypes (#367)", {
  # vctrs supports rational-class conversions that stbl does not dispatch on.
  proto <- vctrs::new_rcrd(
    list(a = integer(), b = integer()),
    class = "vctrs_rational"
  )
  given <- vctrs::new_rcrd(list(a = 1L, b = 2L), class = "vctrs_rational")
  expect_identical(to(given, proto), given)
})

test_that("to() routes POSIXlt prototypes through vctrs (#366)", {
  proto <- as.POSIXlt("2024-01-01", tz = "UTC")
  result <- to(proto, proto)
  expect_s3_class(result, "POSIXlt")
})

test_that("to() routes difftime prototypes through vctrs (#366)", {
  proto <- as.difftime(1, units = "days")
  result <- to(proto, proto)
  expect_s3_class(result, "difftime")
})

test_that("to() routes tibble prototypes through vctrs (#367)", {
  skip_if_not_installed("tibble")
  proto <- tibble::tibble(a = integer())
  result <- to(data.frame(a = 1L), proto)
  expect_s3_class(result, "tbl_df")
  expect_identical(result$a, 1L)
})

test_that("to() routes list_of prototypes through vctrs (#367)", {
  proto <- vctrs::list_of(integer())
  result <- to(list(1L, 2L), proto)
  expect_s3_class(result, "vctrs_list_of")
})

test_that("to() routes matrix targets through vctrs (#366)", {
  expect_identical(
    to(1:4, matrix(0L, 2, 2)),
    vctrs::vec_cast(1:4, matrix(0L, 2, 2))
  )
  expect_identical(
    to(c(1.5, 2.5), matrix(0.0, 1, 2)),
    vctrs::vec_cast(c(1.5, 2.5), matrix(0.0, 1, 2))
  )
  expect_identical(
    to(c(TRUE, FALSE), matrix(TRUE, 1, 2)),
    vctrs::vec_cast(c(TRUE, FALSE), matrix(TRUE, 1, 2))
  )
  expect_identical(
    to(c("a", "b"), matrix("", 1, 2)),
    vctrs::vec_cast(c("a", "b"), matrix("", 1, 2))
  )
  expect_identical(
    to(1:8, array(0L, c(2, 2, 2))),
    vctrs::vec_cast(1:8, array(0L, c(2, 2, 2)))
  )
})

# unsupported ------------------------------------------------------------------

test_that("to() errors for unsupported target types (#182, #367)", {
  to(1L, as.raw(1L)) |>
    expect_pkg_error_classes("stbl", "coerce", "raw")
})

# to_arg -----------------------------------------------------------------------

test_that("to() names both sides of a stbl-handled conversion (#371, #377)", {
  ptype <- integer()
  to("a", ptype, x_arg = "x") |>
    expect_pkg_error_snapshot("stbl", "incompatible_values", "integer")
})

test_that("to() uses a supplied to_arg (#371, #377)", {
  to("a", integer(), x_arg = "x", to_arg = "my_ptype") |>
    expect_pkg_error_snapshot("stbl", "incompatible_values", "integer")
})

test_that("to() shows a literal .to as to_arg (#371, #377)", {
  to("a", integer(), x_arg = "x") |>
    expect_pkg_error_snapshot("stbl", "incompatible_values", "integer")
})

test_that("to() names both sides when falling through to vctrs (#371, #377)", {
  proto <- as.raw(1L)
  to(1L, proto, x_arg = "x") |>
    expect_pkg_error_snapshot("stbl", "coerce", "raw")
  to(1L, as.raw(1L), x_arg = "x", to_arg = "y") |>
    expect_pkg_error_snapshot("stbl", "coerce", "raw")
})

test_that("to() rejects a non-scalar to_arg (#371)", {
  to("a", integer(), to_arg = c("a", "b")) |>
    expect_pkg_error_snapshot("stbl", "non_scalar")
})

test_that("to_*() functions keep names (#8)", {
  date <- as.Date("2020-01-01")
  dttm <- as.POSIXct("2020-01-01 10:00:00", tz = "UTC")
  difftime_x <- as.difftime(c(a = 1), units = "mins")
  hms_x <- hms::hms(3600)
  names(hms_x) <- "a"
  cases <- list(
    to_lgl(c(a = TRUE)),
    to_lgl(c(a = 1)),
    to_lgl(c(a = "T")),
    to_lgl(factor(c(a = "T"))),
    to_lgl(list(a = TRUE)),
    to_int(c(a = TRUE)),
    to_int(c(a = 1)),
    to_int(c(a = "1")),
    to_int(factor(c(a = "1"))),
    to_int(c(a = 1 + 0i)),
    to_int(list(a = 1L)),
    to_dbl(c(a = TRUE)),
    to_dbl(c(a = 1L)),
    to_dbl(c(a = "1")),
    to_dbl(factor(c(a = "1"))),
    to_dbl(c(a = 1 + 0i)),
    to_dbl(list(a = 1)),
    to_chr(c(a = TRUE)),
    to_chr(c(a = 1L)),
    to_chr(c(a = 1)),
    to_chr(factor(c(a = "x"))),
    to_chr(c(a = 1 + 0i)),
    to_chr(c(a = date)),
    to_chr(list(a = "x")),
    to_fct(c(a = "x")),
    to_fct(c(a = "x"), levels = "x"),
    to_fct(c(a = 1L)),
    to_fct(c(a = 1L), levels = "1"),
    to_fct(factor(c(a = "x"))),
    to_fct(list(a = "x")),
    to_date(c(a = "2020-01-01")),
    to_date(factor(c(a = "2020-01-01"))),
    to_date(c(a = date)),
    to_date(c(a = dttm)),
    to_date(c(a = 1)),
    to_dttm(c(a = "2020-01-01T10:00:00Z")),
    to_dttm(factor(c(a = "2020-01-01T10:00:00Z"))),
    to_dttm(c(a = dttm)),
    to_dttm(c(a = date)),
    to_dttm(c(a = 1)),
    to_time(c(a = "10:00:00Z")),
    to_time(factor(c(a = "10:00:00Z"))),
    to_time(c(a = dttm)),
    to_time(c(a = 1)),
    to_time(difftime_x),
    to_time(hms_x),
    to_dur(c(a = "P1D")),
    to_dur(factor(c(a = "P1D"))),
    to_dur(c(a = 1)),
    to_dur(c(a = 1), treat_number_as = "days"),
    to_dur(difftime_x)
  )
  for (i in seq_along(cases)) {
    expect_named(cases[[i]], "a")
  }
})

test_that("to() errors for unused dots (#444)", {
  # Methods that forward `...` to a `to_*()` function with `check_dots_empty0()`.
  to_with_dots <- function(.to) {
    function(x, ...) to(x, .to, ...)
  }
  expect_dots_not_empty_errors(
    to_with_dots(logical()),
    list(TRUE, 1L, "TRUE", NULL)
  )
  expect_dots_not_empty_errors(to_with_dots(integer()), list(1L, 1, "1", NULL))
  expect_dots_not_empty_errors(to_with_dots(double()), list(1, 1L, "1", NULL))
  expect_dots_not_empty_errors(to_with_dots(character()), list("a", 1, NULL))
  expect_dots_not_empty_errors(
    to_with_dots(factor()),
    list(factor("a"), "a", NULL)
  )
  expect_dots_not_empty_errors(
    to_with_dots(Sys.Date()),
    list(Sys.Date(), "2020-01-01")
  )
  expect_dots_not_empty_errors(
    to_with_dots(Sys.time()),
    list(Sys.time(), "2020-01-01")
  )
  expect_dots_not_empty_errors(
    to_with_dots(hms::hms(1)),
    list(hms::hms(1), "10:00:00")
  )
  expect_dots_not_empty_errors(to_with_dots(lubridate::days(1)), list("P1D", 1))
  expect_dots_not_empty_errors(to_with_dots(mean), list(mean, "mean", ~.x))
  # Methods that ignore `...` entirely.
  expect_dots_not_empty_errors(to_with_dots(NULL), list(NULL, 1))
  expect_dots_not_empty_errors(to_with_dots(matrix(1)), list(matrix(1), 1))
  expect_dots_not_empty_errors(to_with_dots(1i), list(1i, 1))
  expect_dots_not_empty_errors(
    to_with_dots(tibble::tibble(a = 1)),
    list(tibble::tibble(a = 1), 1)
  )
  # Targets whose `to_*()` generic uses `check_dots_used()`.
  expect_unused_dots_errors(
    function(x, ...) to(x, list(), ...),
    list(1:2, "a")
  )
  expect_unused_dots_errors(
    function(x, ...) to(x, data.frame(), ...),
    list(list(a = "x"))
  )
})
