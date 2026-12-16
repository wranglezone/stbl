test_that("stabilize_date() converts and returns dates (#104)", {
  given <- c("2024-01-01", "2024-06-15")
  expect_identical(stabilize_date(given), as.Date(given))
})

test_that("stabilize_date() works for NULL (#104)", {
  expect_null(stabilize_date(NULL))
  expect_pkg_error_snapshot(
    stabilize_date(NULL, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

test_that("stabilize_date() respects allow_na (#104)", {
  given <- as.Date(c("2024-01-01", NA))
  expect_identical(stabilize_date(given), given)
  expect_pkg_error_snapshot(
    stabilize_date(given, allow_na = FALSE),
    "stbl",
    "bad_na"
  )
})

test_that("stabilize_date() checks min_value (#104)", {
  given <- as.Date(c("2024-01-01", "2024-06-15"))
  expect_identical(
    stabilize_date(given, min_value = "2024-01-01", max_value = "2024-12-31"),
    given
  )
  expect_pkg_error_snapshot(
    stabilize_date(given, min_value = "2024-06-01"),
    "stbl",
    "outside_range"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_date(given, min_value = "2024-06-01"),
    "stbl",
    "outside_range"
  )
})

test_that("stabilize_date() checks max_value (#104)", {
  given <- as.Date(c("2024-01-01", "2024-06-15"))
  expect_pkg_error_snapshot(
    stabilize_date(given, max_value = "2024-03-01"),
    "stbl",
    "outside_range"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_date(given, max_value = "2024-03-01"),
    "stbl",
    "outside_range"
  )
})

test_that("stabilize_date() attaches value failure locations (#104)", {
  cnd <- rlang::catch_cnd(stabilize_date(
    as.Date(c("2024-01-01", "2024-07-01", "2024-02-01")),
    min_value = "2024-06-01"
  ))
  expect_identical(cnd$locations, c(1L, 3L))
})

test_that("stabilize_date() describes a single out-of-range value (#104)", {
  expect_pkg_error_snapshot(
    stabilize_date(as.Date("2024-01-01"), min_value = "2024-06-01"),
    "stbl",
    "outside_range"
  )
})

test_that("stabilize_date() checks size (#104)", {
  given <- as.Date(c("2024-01-01", "2024-06-15"))
  expect_pkg_error_snapshot(
    stabilize_date(given, min_size = 3),
    "stbl",
    "size_too_small"
  )
  expect_pkg_error_snapshot(
    stabilize_date(given, max_size = 1),
    "stbl",
    "size_too_large"
  )
})

test_that("stabilize_date() enforces unique elements (#104)", {
  given <- as.Date(c("2024-01-01", "2024-06-15"))
  expect_identical(stabilize_date(given, unique = TRUE), given)
  expect_pkg_error_classes(
    stabilize_date(
      as.Date(c("2024-01-01", "2024-01-01")),
      unique = TRUE
    ),
    "stbl",
    "duplicate_elements"
  )
})

test_that("stabilize_date() checks allowed_values (#104)", {
  given <- as.Date(c("2024-01-01", "2024-06-15"))
  expect_identical(
    stabilize_date(given, allowed_values = c("2024-01-01", "2024-06-15")),
    given
  )
  expect_pkg_error_snapshot(
    stabilize_date(given, allowed_values = "2024-01-01"),
    "stbl",
    "allowed_values"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_date(given, allowed_values = "2024-01-01"),
    "stbl",
    "allowed_values"
  )
})

test_that("stabilize_date() passes accepted_datetime_formats along (#326, #437)", {
  expect_identical(
    stabilize_date(
      "11/13/2018",
      accepted_datetime_formats = locale_datetime_formats("en_US.UTF-8")
    ),
    as.Date("2018-11-13")
  )
  expect_identical(
    stabilize_date_scalar("13/11/2018", accepted_datetime_formats = "%d/%m/%Y"),
    as.Date("2018-11-13")
  )
})

test_that("stabilize_date() still rejects formats no candidate matches (#326)", {
  expect_pkg_error_classes(
    stabilize_date("2018-13-40"),
    "stbl",
    "incompatible_values",
    "date"
  )
})

test_that(".fmt_token_to_regex works for corner cases (#437)", {
  expect_identical(
    .fmt_token_to_regex("%Od"),
    "\\d{1,2}(?:\\.\\d+)?"
  )
})

test_that("stabilise_date() exists (#104)", {
  expect_no_error(stabilise_date("2024-01-01"))
})

test_that("stabilize_date_scalar() allows length-1 dates through (#104)", {
  given <- as.Date("2024-01-01")
  expect_identical(stabilize_date_scalar(given), given)
  expect_null(stabilize_date_scalar(NULL, allow_null = TRUE))
})

test_that("stabilize_date_scalar() respects allow_null (#104)", {
  expect_pkg_error_snapshot(
    stabilize_date_scalar(NULL),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_date_scalar(NULL),
    "stbl",
    "bad_null"
  )
})

test_that("stabilize_date_scalar() errors on non-scalars (#104)", {
  given <- as.Date(c("2024-01-01", "2024-06-15"))
  expect_pkg_error_snapshot(
    stabilize_date_scalar(given),
    "stbl",
    "non_scalar"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_date_scalar(given),
    "stbl",
    "non_scalar"
  )
})

test_that("stabilize_date_scalar() checks allowed_values (#104)", {
  expect_identical(
    stabilize_date_scalar(
      "2024-01-01",
      allowed_values = c("2024-01-01", "2024-06-15")
    ),
    as.Date("2024-01-01")
  )
  expect_pkg_error_snapshot(
    stabilize_date_scalar("2024-07-01", allowed_values = "2024-01-01"),
    "stbl",
    "allowed_values"
  )
})

test_that("stabilise_date_scalar() exists (#104)", {
  expect_no_error(stabilise_date_scalar("2024-01-01"))
})

test_that(".format_to_regex() converts specifiers to a shape-checking regex (#326)", {
  regex <- .format_to_regex("%Y-%m-%d")
  expect_true(grepl(regex, "2024-01-01", perl = TRUE))
  expect_true(grepl(regex, "2024-1-1", perl = TRUE))
  expect_false(grepl(regex, "2024-001-01", perl = TRUE))
  # Trailing characters aren't part of the shape, so they should fail.
  expect_false(grepl(regex, "2024-01-01T12:00:00"))
})

test_that(".format_to_regex() handles all supported specifiers (#326)", {
  regex <- .format_to_regex("%Y-%m-%d %H:%M:%S")
  expect_true(grepl(regex, "2024-01-01 12:30:45", perl = TRUE))
  expect_true(grepl(regex, "2024-1-1 1:3:4", perl = TRUE))
  expect_false(grepl(regex, "2024-01-01 12:30", perl = TRUE))
})

test_that(".try_date_formats() returns early when the first format succeeds (#326)", {
  result <- .try_date_formats(
    c("2024-01-01", "2024-01-02"),
    c("%Y-%m-%d", "%m/%d/%Y")
  )
  expect_equal(result$parsed, as.Date(c("2024-01-01", "2024-01-02")))
  expect_equal(result$failures, c(FALSE, FALSE))
})

test_that(".try_date_formats() falls back to a later format (#326)", {
  result <- .try_date_formats(
    c("01/02/2024", "03/04/2024"),
    c("%Y-%m-%d", "%m/%d/%Y")
  )
  expect_equal(result$parsed, as.Date(c("2024-01-02", "2024-03-04")))
  expect_equal(result$failures, c(FALSE, FALSE))
})

test_that(".try_date_formats() returns the first format's result when none succeed (#326)", {
  result <- .try_date_formats(
    c("13/01/2024", "2024-02-30"),
    c("%d/%m/%Y", "%Y-%m-%d")
  )
  expect_equal(result$parsed, as.Date(c("2024-01-13", NA)))
  expect_equal(result$failures, c(FALSE, TRUE))
})

test_that(".try_date_formats() skips NA elements (#326)", {
  result <- .try_date_formats(c(NA_character_, NA_character_), c("%Y-%m-%d"))
  expect_true(all(is.na(result$parsed)))
  expect_equal(result$failures, c(FALSE, FALSE))
})

test_that("stabilize_date() respects treat_number_as (#381)", {
  expected <- as.Date("2024-01-01")
  expect_identical(stabilize_date(19723), expected)
  expect_identical(
    stabilize_date(1704110400, treat_number_as = "seconds"),
    expected
  )
  expect_identical(
    stabilize_date(1704110400000, treat_number_as = "milliseconds"),
    expected
  )
  expect_pkg_error_classes(
    stabilize_date(1, treat_number_as = "error"),
    "stbl",
    "coerce",
    "date"
  )
  expect_error(
    stabilize_date(1, treat_number_as = "bogus"),
    class = "rlang_error"
  )
  expect_identical(
    stabilize_date("2024-01-01", treat_number_as = "error"),
    expected
  )
})

test_that("stabilize_date_scalar() respects treat_number_as (#381)", {
  expected <- as.Date("2024-01-01")
  expect_identical(
    stabilize_date_scalar(1704110400000, treat_number_as = "milliseconds"),
    expected
  )
  expect_pkg_error_classes(
    stabilize_date_scalar(1, treat_number_as = "error"),
    "stbl",
    "coerce",
    "date"
  )
  expect_identical(
    stabilize_date_scalar("2024-01-01", treat_number_as = "error"),
    expected
  )
})

test_that("stabilize_date*() respect tz for epoch numbers (#381)", {
  expected <- as.Date("2023-12-31")
  expect_identical(
    stabilize_date(
      1704067200,
      tz = "America/Los_Angeles",
      treat_number_as = "seconds"
    ),
    expected
  )
  expect_identical(
    stabilize_date_scalar(
      1704067200,
      tz = "America/Los_Angeles",
      treat_number_as = "seconds"
    ),
    expected
  )
})

test_that("stabilize_date() ignores an NA bound and NA values (#440)", {
  given <- as.Date(c("2024-01-01", NA))
  expect_identical(stabilize_date(given, min_value = NA), given)
  expect_identical(stabilize_date(given, max_value = NA), given)
})

test_that("stabilize_date() reports min and max failure locations (#440)", {
  given <- as.Date(c("2023-01-01", NA, "2024-06-01", "2025-01-01"))
  expect_pkg_error_classes(
    stabilize_date(given, min_value = "2024-01-01", max_value = "2024-12-31"),
    "stbl",
    "outside_range"
  )
  err <- rlang::catch_cnd(
    stabilize_date(given, min_value = "2024-01-01", max_value = "2024-12-31"),
    "rlang_error"
  )
  expect_identical(err$locations, c(1L, 4L))
})

test_that("stabilize_date() accepts %y and month-name formats (#439)", {
  withr::local_locale(c(LC_TIME = "C"))
  expect_identical(
    stabilize_date("02/01/24", accepted_datetime_formats = "%d/%m/%y"),
    as.Date("2024-01-02")
  )
  expect_identical(
    stabilize_date_scalar(
      "02 Jan 2024",
      accepted_datetime_formats = "%d %b %Y"
    ),
    as.Date("2024-01-02")
  )
})

test_that(".format_to_regex() translates common specifiers (#439)", {
  expect_true(grepl(.format_to_regex("%d/%m/%y"), "02/01/24", perl = TRUE))
  expect_false(grepl(.format_to_regex("%d/%m/%y"), "02/01/2024", perl = TRUE))
  expect_true(grepl(.format_to_regex("%e %b %Y"), " 2 Jan 2024", perl = TRUE))
  expect_true(grepl(.format_to_regex("%e %b %Y"), "12 Jan 2024", perl = TRUE))
  expect_false(grepl(.format_to_regex("%d.%m"), "02x01", perl = TRUE))
  # Unknown specifiers are left to base R to validate.
  expect_true(grepl(.format_to_regex("%Q"), "anything", perl = TRUE))
})

test_that(".try_date_formats_r() returns the first format's result when none succeed (#440)", {
  result <- .try_date_formats_r(
    c("02 Jan 2024", "nope"),
    c("%d %b %Y", "%b %d %Y")
  )
  expect_identical(result$failures, c(FALSE, TRUE))
  expect_identical(result$parsed, as.Date(c("2024-01-02", NA)))
})

test_that("stabilize_date() errors for unused dots (#444)", {
  expect_dots_not_empty_errors(
    stabilize_date,
    list("2024-01-01", as.Date("2024-01-01"))
  )
  expect_dots_not_empty_errors(stabilize_date_scalar, list("2024-01-01"))
})
