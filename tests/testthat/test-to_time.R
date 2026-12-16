test_that("to_time() passes hms through (#294)", {
  given <- hms::hms(0, 20, 13)
  expect_identical(to_time(given), given)
})

test_that("to_time() works for NULL (#294)", {
  given <- NULL
  expect_identical(to_time(given), given)
})

test_that("to_time() respects allow_null (#294)", {
  given <- NULL
  expect_pkg_error_snapshot(
    to_time(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_to_time(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

test_that("to_time() parses RFC 3339 full-time strings with Z (#294)", {
  given <- c("13:20:00Z", "00:00:00Z")
  expected <- hms::as_hms(c("13:20:00", "00:00:00"))
  expect_identical(to_time(given), expected)
})

test_that("to_time() normalizes numeric offsets to UTC (#294)", {
  expect_identical(to_time("13:20:00-05:00"), hms::as_hms("18:20:00"))
  expect_identical(to_time("13:20:00+05:30"), hms::as_hms("07:50:00"))
})

test_that("to_time() wraps offsets across midnight (#294)", {
  expect_identical(to_time("23:30:00-01:00"), hms::as_hms("00:30:00"))
  expect_identical(to_time("00:30:00+01:00"), hms::as_hms("23:30:00"))
})

test_that("to_time() parses fractional seconds (#294)", {
  result <- to_time("13:20:00.5Z")
  expect_identical(
    as.numeric(result),
    as.numeric(hms::as_hms("13:20:00")) + 0.5
  )
})

test_that("to_time() keeps NA character elements as NA (#294)", {
  given <- c("13:20:00Z", NA)
  result <- to_time(given)
  expect_identical(is.na(result), c(FALSE, TRUE))
})

test_that("to_time() rejects times without an offset (#294, #377)", {
  expect_pkg_error_snapshot(
    to_time("13:20:00"),
    "stbl",
    "incompatible_values",
    "time"
  )
  expect_pkg_error_snapshot(
    wrapped_to_time("13:20:00"),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() rejects unparseable time strings (#294, #377)", {
  given <- c("13:20:00Z", "not-a-time")
  expect_pkg_error_snapshot(
    to_time(given),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() rejects impossible times (#294, #377)", {
  expect_pkg_error_snapshot(
    to_time("25:00:00Z"),
    "stbl",
    "incompatible_values",
    "time"
  )
  expect_pkg_error_snapshot(
    to_time("13:60:00Z"),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() converts factors via the character path (#294)", {
  given <- factor(c("13:20:00Z", "14:20:00Z"))
  expected <- to_time(as.character(given))
  expect_identical(to_time(given), expected)
})

test_that("to_time() errors informatively for bad factors (#294, #377)", {
  given <- factor(c("13:20:00Z", "nope"))
  expect_pkg_error_snapshot(
    to_time(given),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() extracts time-of-day from POSIXct, normalized to UTC (#294)", {
  given <- as.POSIXct("2024-01-01 13:20:00", tz = "America/Chicago")
  expect_identical(
    to_time(given),
    to_time(as.POSIXct(format(given, tz = "UTC"), tz = "UTC"))
  )
})

test_that("to_time() converts POSIXlt (#294)", {
  given <- as.POSIXlt("2024-01-01 13:20:00", tz = "UTC")
  expect_identical(to_time(given), hms::as_hms("13:20:00"))
})

test_that("to_time() treats numerics as seconds since midnight (#294)", {
  expect_identical(to_time(3600), hms::as_hms("01:00:00"))
  expect_identical(to_time(3600L), hms::as_hms("01:00:00"))
})

test_that("to_time() rejects out-of-range numerics (#294, #377)", {
  expect_pkg_error_snapshot(to_time(-1), "stbl", "incompatible_values", "time")
  expect_pkg_error_snapshot(
    to_time(86400),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() converts difftime values (#294)", {
  given <- as.difftime(1.5, units = "hours")
  expect_identical(to_time(given), hms::as_hms("01:30:00"))
})

test_that("to_time() rejects out-of-range difftime values (#294, #377)", {
  given <- as.difftime(25, units = "hours")
  expect_pkg_error_snapshot(
    to_time(given),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() rejects out-of-range hms values (#294, #377)", {
  given <- hms::as_hms(90000)
  expect_pkg_error_snapshot(
    to_time(given),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() errors properly for other types (#294, #369)", {
  given <- as.raw(1:10)
  expect_pkg_error_classes(to_time(given), "stbl", "coerce", "time")
})

test_that("to_time_scalar() allows length-1 times through (#294)", {
  given <- hms::hms(0, 20, 13)
  expect_identical(to_time_scalar(given), given)
})

test_that("to_time_scalar() converts length-1 input (#294)", {
  expect_identical(to_time_scalar("13:20:00Z"), hms::as_hms("13:20:00"))
})

test_that("to_time_scalar() provides informative error messages (#294)", {
  given <- c("13:20:00Z", "14:20:00Z")
  expect_pkg_error_snapshot(to_time_scalar(given), "stbl", "non_scalar")
  expect_pkg_error_snapshot(
    wrapped_to_time_scalar(given),
    "stbl",
    "non_scalar"
  )
})

test_that("to_time_scalar() respects allow_null (#294)", {
  given <- NULL
  expect_pkg_error_snapshot(to_time_scalar(given), "stbl", "bad_null")
  expect_pkg_error_snapshot(
    wrapped_to_time_scalar(given),
    "stbl",
    "bad_null"
  )
})

test_that("to_time_scalar() respects allow_zero_length (#294)", {
  given <- hms::as_hms(character())
  expect_pkg_error_snapshot(to_time_scalar(given), "stbl", "bad_empty")
})

test_that("to_time() treat_number_as = 'seconds' is the default (#387)", {
  expected <- hms::hms(3600)
  expect_identical(to_time(3600, treat_number_as = "seconds"), expected)
  expect_identical(to_time(3600L, treat_number_as = "seconds"), expected)
  expect_identical(
    to_time(c(1.5, NA), treat_number_as = "seconds"),
    hms::as_hms(c(1.5, NA))
  )
  expect_pkg_error_classes(
    to_time(86400, treat_number_as = "seconds"),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() treat_number_as = 'milliseconds' divides by 1000 (#387)", {
  expect_identical(
    to_time(3600000, treat_number_as = "milliseconds"),
    hms::hms(3600)
  )
  expect_identical(
    to_time(c(1500L, NA), treat_number_as = "milliseconds"),
    hms::as_hms(c(1.5, NA))
  )
  expect_identical(
    to_time(1234.5, treat_number_as = "milliseconds"),
    hms::as_hms(1.2345)
  )
  expect_pkg_error_classes(
    to_time(86400000, treat_number_as = "milliseconds"),
    "stbl",
    "incompatible_values",
    "time"
  )
  expect_pkg_error_classes(
    to_time(-1L, treat_number_as = "milliseconds"),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() treat_number_as = 'days' uses a fraction of a day (#387)", {
  expect_identical(
    to_time(c(0.5, 0, NA), treat_number_as = "days"),
    hms::as_hms(c(43200, 0, NA))
  )
  expect_identical(to_time(0L, treat_number_as = "days"), hms::hms(0))
  expect_pkg_error_classes(
    to_time(1, treat_number_as = "days"),
    "stbl",
    "incompatible_values",
    "time"
  )
  expect_pkg_error_classes(
    to_time(-0.1, treat_number_as = "days"),
    "stbl",
    "incompatible_values",
    "time"
  )
  expect_pkg_error_classes(
    to_time(1L, treat_number_as = "days"),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() treat_number_as = 'error' rejects numbers (#387)", {
  for (x in list(1, 1L, NA_real_, NA_integer_)) {
    expect_pkg_error_classes(
      to_time(x, treat_number_as = "error"),
      "stbl",
      "coerce",
      "time"
    )
  }
})

test_that("to_time() validates treat_number_as (#387)", {
  expect_error(to_time(1, treat_number_as = "bogus"), class = "rlang_error")
})

test_that("to_time() ignores treat_number_as for non-numbers (#387)", {
  expected <- hms::hms(0, 20, 13)
  expect_identical(
    to_time("13:20:00Z", treat_number_as = "error"),
    expected
  )
  expect_identical(
    to_time(factor("13:20:00Z"), treat_number_as = "error"),
    expected
  )
  expect_identical(to_time(expected, treat_number_as = "error"), expected)
  expect_identical(
    to_time(as.difftime(1, units = "hours"), treat_number_as = "milliseconds"),
    hms::hms(3600)
  )
  expect_identical(
    to_time(
      as.POSIXct("2020-01-01 13:20:00", tz = "UTC"),
      treat_number_as = "error"
    ),
    expected
  )
})

test_that("treat_number_as passes through to_time_scalar() (#387)", {
  expect_identical(
    to_time_scalar(3600000, treat_number_as = "milliseconds"),
    hms::hms(3600)
  )
  expect_pkg_error_classes(
    to_time_scalar(1, treat_number_as = "error"),
    "stbl",
    "coerce",
    "time"
  )
})

test_that("to_time() converts an empty list to an empty time (#392)", {
  expect_identical(to_time(list()), to_time(character()))
})

test_that("to_time() still rejects non-empty lists (#392)", {
  expect_pkg_error_classes(to_time(list(1)), "stbl", "coerce", "time")
})

test_that("to_time() handles leap seconds and rejects 24:00:00 (#440)", {
  expect_identical(to_time("23:59:60Z"), hms::as_hms("00:00:00"))
  expect_pkg_error_classes(
    to_time("24:00:00Z"),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() keeps fractional seconds with offsets (#440)", {
  expect_equal(
    as.numeric(to_time("00:00:00.5+01:00")),
    82800.5
  )
})

test_that("to_time() reports invalid character input without requiring hms (#440)", {
  local_mocked_bindings(
    check_installed = function(pkg, ...) {
      if (identical(pkg, "hms")) rlang::abort("hms is required.")
    },
    .package = "rlang"
  )
  expect_pkg_error_classes(
    to_time("not-a-time"),
    "stbl",
    "incompatible_values",
    "time"
  )
})

test_that("to_time() reports out-of-range numbers without requiring hms (#440)", {
  local_mocked_bindings(
    check_installed = function(pkg, ...) {
      if (identical(pkg, "hms")) rlang::abort("hms is required.")
    },
    .package = "rlang"
  )
  expect_pkg_error_classes(to_time(-1), "stbl", "incompatible_values", "time")
})

test_that("to_time() requires hms to build a valid result (#440)", {
  local_mocked_bindings(
    check_installed = function(pkg, ...) {
      if (identical(pkg, "hms")) rlang::abort("hms is required.")
    },
    .package = "rlang"
  )
  expect_error(to_time("13:20:00Z"), "hms is required")
  expect_error(to_time(3600), "hms is required")
  expect_error(to_time(Sys.time()), "hms is required")
  expect_error(to_time(as.difftime(1, units = "hours")), "hms is required")
})

test_that("to_time() errors for unused dots (#444)", {
  expect_dots_not_empty_errors(
    to_time,
    list(
      hms::hms(0, 20, 13),
      "13:20:00Z",
      factor("13:20:00Z"),
      3600,
      as.difftime(5, units = "mins"),
      as.POSIXct("2024-01-01 12:00:00", tz = "UTC"),
      as.POSIXlt("2024-01-01 13:00:00", tz = "UTC"),
      list("13:20:00Z"),
      NULL,
      TRUE
    )
  )
  expect_dots_not_empty_errors(
    to_time_scalar,
    list("13:20:00Z", hms::hms(0, 20, 13))
  )
})
