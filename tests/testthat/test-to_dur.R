test_that("to_dur() passes Period through (#295)", {
  given <- lubridate::period(year = 1, month = 2, day = 3)
  expect_identical(to_dur(given), given)
})

test_that("to_dur() works for NULL (#295)", {
  given <- NULL
  expect_identical(to_dur(given), given)
})

test_that("to_dur() respects allow_null (#295)", {
  given <- NULL
  expect_pkg_error_snapshot(
    to_dur(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_to_dur(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

test_that("to_dur() parses the full RFC 3339 date/time form (#295)", {
  expect_identical(
    to_dur("P3Y6M4DT12H30M5S"),
    .new_period_vec(3, 6, 4, 12, 30, 5)
  )
})

test_that("to_dur() parses date-only durations (#295)", {
  expect_identical(to_dur("P1Y"), .new_period_vec(1, 0, 0, 0, 0, 0))
  expect_identical(to_dur("P1M"), .new_period_vec(0, 1, 0, 0, 0, 0))
  expect_identical(to_dur("P1D"), .new_period_vec(0, 0, 1, 0, 0, 0))
  expect_identical(to_dur("P1Y2M3D"), .new_period_vec(1, 2, 3, 0, 0, 0))
})

test_that("to_dur() parses time-only durations (#295)", {
  expect_identical(to_dur("PT1H"), .new_period_vec(0, 0, 0, 1, 0, 0))
  expect_identical(to_dur("PT1M"), .new_period_vec(0, 0, 0, 0, 1, 0))
  expect_identical(to_dur("PT1S"), .new_period_vec(0, 0, 0, 0, 0, 1))
  expect_identical(to_dur("P23DT23H"), .new_period_vec(0, 0, 23, 23, 0, 0))
})

test_that("to_dur() parses the week form (#295)", {
  expect_identical(to_dur("P4W"), .new_period_vec(0, 0, 28, 0, 0, 0))
  expect_identical(to_dur("P0W"), .new_period_vec(0, 0, 0, 0, 0, 0))
})

test_that("to_dur() parses zero-length durations (#295)", {
  expect_identical(to_dur("P0D"), .new_period_vec(0, 0, 0, 0, 0, 0))
  expect_identical(to_dur("PT0S"), .new_period_vec(0, 0, 0, 0, 0, 0))
})

test_that("to_dur() keeps NA character elements as NA (#295)", {
  given <- c("P1D", NA)
  result <- to_dur(given)
  expect_identical(is.na(result), c(FALSE, TRUE))
})

test_that("to_dur() rejects a bare P or PT (#295, #377)", {
  expect_pkg_error_snapshot(
    to_dur("P"),
    "stbl",
    "incompatible_values",
    "duration"
  )
  expect_pkg_error_snapshot(
    to_dur("PT"),
    "stbl",
    "incompatible_values",
    "duration"
  )
})

test_that("to_dur() rejects mixing the week form with other units (#295, #377)", {
  expect_pkg_error_snapshot(
    to_dur("P1W2D"),
    "stbl",
    "incompatible_values",
    "duration"
  )
})

test_that("to_dur() rejects fractional components (#295, #377)", {
  expect_pkg_error_snapshot(
    to_dur("P1.5D"),
    "stbl",
    "incompatible_values",
    "duration"
  )
})

test_that("to_dur() rejects a negative sign (#295, #377)", {
  expect_pkg_error_snapshot(
    to_dur("-P1D"),
    "stbl",
    "incompatible_values",
    "duration"
  )
})

test_that("to_dur() rejects out-of-order components (#295, #377)", {
  expect_pkg_error_snapshot(
    to_dur("P1D1Y"),
    "stbl",
    "incompatible_values",
    "duration"
  )
})

test_that("to_dur() rejects lowercase durations (#295, #377)", {
  expect_pkg_error_snapshot(
    to_dur("p1y2m"),
    "stbl",
    "incompatible_values",
    "duration"
  )
})

test_that("to_dur() rejects unparseable duration strings (#295, #377)", {
  given <- c("P1D", "not-a-duration")
  expect_pkg_error_snapshot(
    to_dur(given),
    "stbl",
    "incompatible_values",
    "duration"
  )
  expect_pkg_error_snapshot(
    wrapped_to_dur(given),
    "stbl",
    "incompatible_values",
    "duration"
  )
})

test_that("to_dur() converts factors via the character path (#295)", {
  given <- factor(c("P1D", "P2D"))
  expected <- to_dur(as.character(given))
  expect_identical(to_dur(given), expected)
})

test_that("to_dur() errors informatively for bad factors (#295, #377)", {
  given <- factor(c("P1D", "nope"))
  expect_pkg_error_snapshot(
    to_dur(given),
    "stbl",
    "incompatible_values",
    "duration"
  )
})

test_that("to_dur() converts difftime values, preserving their unit (#295)", {
  expect_identical(
    to_dur(as.difftime(90, units = "mins")),
    lubridate::as.period(as.difftime(90, units = "mins"))
  )
  expect_identical(
    to_dur(as.difftime(2, units = "days")),
    lubridate::as.period(as.difftime(2, units = "days"))
  )
})

test_that("to_dur() matches lubridate for every difftime unit (#440)", {
  given <- c(1, -1, 0.5, -2.75, 0, NA, NaN, 90.123, 1e6)
  for (unit in c("secs", "mins", "hours", "days", "weeks")) {
    x <- as.difftime(given, units = unit)
    expect_identical(to_dur(x), lubridate::as.period(x))
  }
})

test_that("to_dur() keeps names on difftime input (#440)", {
  given <- as.difftime(c(a = 1, b = 2), units = "hours")
  expect_identical(names(to_dur(given)), c("a", "b"))
})

test_that("to_dur() converts hms values via the difftime path (#295)", {
  given <- hms::hms(0, 20, 13)
  expect_identical(to_dur(given), lubridate::as.period(given))
})

test_that("to_dur() treats numerics as seconds (#295)", {
  expect_identical(to_dur(3661), lubridate::seconds_to_period(3661))
  expect_identical(to_dur(3661L), lubridate::seconds_to_period(3661))
})

test_that("to_dur() treat_number_as = 'seconds' is the default (#382)", {
  expected <- lubridate::seconds_to_period(3661)
  expect_identical(to_dur(3661, treat_number_as = "seconds"), expected)
  expect_identical(to_dur(3661L, treat_number_as = "seconds"), expected)
})

test_that("to_dur() treat_number_as = 'milliseconds' divides by 1000 (#382)", {
  expect_identical(
    to_dur(86400000, treat_number_as = "milliseconds"),
    lubridate::seconds_to_period(86400)
  )
  expect_identical(
    to_dur(c(1500L, NA), treat_number_as = "milliseconds"),
    lubridate::seconds_to_period(c(1.5, NA))
  )
  expect_identical(
    to_dur(1234.5, treat_number_as = "milliseconds"),
    lubridate::seconds_to_period(1.2345)
  )
})

test_that("to_dur() treat_number_as = 'days' fills the day component (#382)", {
  expect_identical(
    to_dur(2, treat_number_as = "days"),
    lubridate::period(day = 2)
  )
  expect_identical(
    to_dur(400L, treat_number_as = "days"),
    lubridate::period(day = 400)
  )
  expect_identical(
    to_dur(c(0.5, -1.25, NA), treat_number_as = "days"),
    lubridate::period(
      day = c(0, -1, NA),
      hour = c(12, -6, NA)
    )
  )
})

test_that("to_dur() treat_number_as = 'error' rejects numbers (#382)", {
  expect_pkg_error_classes(
    to_dur(1, treat_number_as = "error"),
    "stbl",
    "coerce",
    "duration"
  )
  expect_pkg_error_classes(
    to_dur(1L, treat_number_as = "error"),
    "stbl",
    "coerce",
    "duration"
  )
  expect_pkg_error_classes(
    to_dur(NA_real_, treat_number_as = "error"),
    "stbl",
    "coerce",
    "duration"
  )
})

test_that("to_dur() validates treat_number_as (#382)", {
  expect_error(to_dur(1, treat_number_as = "bogus"), class = "rlang_error")
})

test_that("to_dur() ignores treat_number_as for non-numbers (#382)", {
  expect_identical(
    to_dur("P1D", treat_number_as = "error"),
    lubridate::period(day = 1)
  )
  expect_identical(
    to_dur(factor("P1D"), treat_number_as = "error"),
    lubridate::period(day = 1)
  )
  expect_identical(
    to_dur(as.difftime(90, units = "mins"), treat_number_as = "error"),
    lubridate::as.period(as.difftime(90, units = "mins"))
  )
  given <- lubridate::period(day = 1)
  expect_identical(to_dur(given, treat_number_as = "error"), given)
})

test_that("treat_number_as passes through to_dur_scalar() (#382)", {
  expect_identical(
    to_dur_scalar(1000, treat_number_as = "milliseconds"),
    lubridate::seconds_to_period(1)
  )
  expect_pkg_error_classes(
    to_dur_scalar(1, treat_number_as = "error"),
    "stbl",
    "coerce",
    "duration"
  )
})

test_that("to_dur() errors properly for other types (#295, #369)", {
  given <- as.raw(1:10)
  expect_pkg_error_classes(to_dur(given), "stbl", "coerce", "duration")
})

test_that("to_dur_scalar() allows length-1 durations through (#295)", {
  given <- lubridate::period(day = 1)
  expect_identical(to_dur_scalar(given), given)
})

test_that("to_dur_scalar() converts length-1 input (#295)", {
  expect_identical(to_dur_scalar("P1D"), to_dur("P1D"))
})

test_that("to_dur_scalar() provides informative error messages (#295)", {
  given <- c("P1D", "P2D")
  expect_pkg_error_snapshot(to_dur_scalar(given), "stbl", "non_scalar")
  expect_pkg_error_snapshot(
    wrapped_to_dur_scalar(given),
    "stbl",
    "non_scalar"
  )
})

test_that("to_dur_scalar() respects allow_null (#295)", {
  given <- NULL
  expect_pkg_error_snapshot(to_dur_scalar(given), "stbl", "bad_null")
  expect_pkg_error_snapshot(
    wrapped_to_dur_scalar(given),
    "stbl",
    "bad_null"
  )
})

test_that("to_dur_scalar() respects allow_zero_length (#295)", {
  given <- to_dur(character())
  expect_pkg_error_snapshot(to_dur_scalar(given), "stbl", "bad_empty")
})

test_that("to_dur() converts an empty list to an empty duration (#392)", {
  expect_identical(to_dur(list()), to_dur(character()))
})

test_that("to_dur() still rejects non-empty lists (#392)", {
  expect_pkg_error_classes(to_dur(list(1)), "stbl", "coerce", "duration")
})

test_that("to_dur() rejects empty duration designators (#440)", {
  expect_pkg_error_classes(
    to_dur("PT"),
    "stbl",
    "incompatible_values",
    "duration"
  )
  expect_pkg_error_classes(
    to_dur("P"),
    "stbl",
    "incompatible_values",
    "duration"
  )
})

test_that("to_dur() parses all components (#440)", {
  expect_identical(
    to_dur("P1Y2M3DT4H5M6S"),
    lubridate::period(
      year = 1,
      month = 2,
      day = 3,
      hour = 4,
      minute = 5,
      second = 6
    )
  )
})

test_that("to_dur() errors for unused dots (#444)", {
  expect_dots_not_empty_errors(
    to_dur,
    list(
      lubridate::period(day = 1),
      "P1D",
      factor("P1D"),
      60,
      as.difftime(5, units = "mins"),
      list("P1D"),
      NULL,
      TRUE
    )
  )
  expect_dots_not_empty_errors(
    to_dur_scalar,
    list("P1D", lubridate::period(day = 1))
  )
})
