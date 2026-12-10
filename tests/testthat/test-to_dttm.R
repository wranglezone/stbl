test_that("to_dttm() normalizes POSIXct to the target tz (#105)", {
  given <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  expect_identical(to_dttm(given), given)
  result <- to_dttm(given, tz = "America/Chicago")
  expect_identical(attr(result, "tzone"), "America/Chicago")
  expect_identical(as.numeric(result), as.numeric(given))
})

test_that("to_dttm() works for NULL (#105)", {
  given <- NULL
  expect_identical(to_dttm(given), given)
})

test_that("to_dttm() respects allow_null (#105)", {
  given <- NULL
  expect_pkg_error_snapshot(
    to_dttm(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_to_dttm(given, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

test_that("to_dttm() parses RFC 3339 date-time strings with Z (#105)", {
  given <- c("2024-01-01T12:00:00Z", "2024-06-15T00:00:00Z")
  expected <- as.POSIXct(given, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  expect_identical(to_dttm(given), expected)
})

test_that("to_dttm() parses numeric UTC offsets (#105)", {
  expect_identical(
    to_dttm("2024-01-01T12:00:00-05:00"),
    as.POSIXct("2024-01-01 17:00:00", tz = "UTC")
  )
  expect_identical(
    to_dttm("2024-01-01T12:00:00+05:30"),
    as.POSIXct("2024-01-01 06:30:00", tz = "UTC")
  )
})

test_that("to_dttm() allows a space instead of T (#105)", {
  expect_identical(
    to_dttm("2024-01-01 12:00:00Z"),
    as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  )
})

test_that("to_dttm() parses fractional seconds (#105)", {
  result <- to_dttm("2024-01-01T12:00:00.5Z")
  expect_identical(
    as.numeric(result),
    as.numeric(as.POSIXct(
      "2024-01-01 12:00:00",
      tz = "UTC"
    )) +
      0.5
  )
})

test_that("to_dttm() normalizes to the requested tz (#105)", {
  result <- to_dttm("2024-01-01T12:00:00Z", tz = "America/Chicago")
  expect_identical(attr(result, "tzone"), "America/Chicago")
  expect_identical(
    as.numeric(result),
    as.numeric(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
  )
})

test_that("to_dttm() keeps NA character elements as NA (#105)", {
  given <- c("2024-01-01T12:00:00Z", NA)
  result <- to_dttm(given)
  expect_identical(is.na(result), c(FALSE, TRUE))
})

test_that("to_dttm() rejects date-times without an offset (#105, #377)", {
  expect_pkg_error_snapshot(
    to_dttm("2024-01-01 12:00:00"),
    "stbl",
    "incompatible_values",
    "datetime"
  )
  expect_pkg_error_snapshot(
    wrapped_to_dttm("2024-01-01 12:00:00"),
    "stbl",
    "incompatible_values",
    "datetime"
  )
})

test_that("to_dttm() rejects unparseable date-time strings (#105, #377)", {
  given <- c("2024-01-01T12:00:00Z", "not-a-datetime")
  expect_pkg_error_snapshot(
    to_dttm(given),
    "stbl",
    "incompatible_values",
    "datetime"
  )
})

test_that("to_dttm() rejects impossible date-times (#105, #377)", {
  expect_pkg_error_snapshot(
    to_dttm("2024-02-30T12:00:00Z"),
    "stbl",
    "incompatible_values",
    "datetime"
  )
  expect_pkg_error_snapshot(
    to_dttm("2024-01-01T25:00:00Z"),
    "stbl",
    "incompatible_values",
    "datetime"
  )
})

test_that("to_dttm() rejects an unrecognized tz (#105)", {
  expect_pkg_error_snapshot(
    to_dttm("2024-01-01T12:00:00Z", tz = "Bogus/Zone"),
    "stbl",
    "bad_tz"
  )
})

test_that("to_dttm() converts factors via the character path (#105)", {
  given <- factor(c("2024-01-01T12:00:00Z", "2024-06-15T00:00:00Z"))
  expected <- to_dttm(as.character(given))
  expect_identical(to_dttm(given), expected)
})

test_that("to_dttm() errors informatively for bad factors (#105, #377)", {
  given <- factor(c("2024-01-01T12:00:00Z", "nope"))
  expect_pkg_error_snapshot(
    to_dttm(given),
    "stbl",
    "incompatible_values",
    "datetime"
  )
})

test_that("to_dttm() converts POSIXlt (#105)", {
  given <- as.POSIXlt("2024-01-01 12:00:00", tz = "UTC")
  expect_identical(
    to_dttm(given),
    as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  )
})

test_that("to_dttm() treats Date as midnight UTC (#105)", {
  given <- as.Date("2024-01-01")
  expect_identical(
    to_dttm(given),
    as.POSIXct("2024-01-01 00:00:00", tz = "UTC")
  )
})

test_that("to_dttm() treats numerics as seconds since the epoch (#105)", {
  expect_identical(to_dttm(0), as.POSIXct("1970-01-01 00:00:00", tz = "UTC"))
  expect_identical(to_dttm(0L), as.POSIXct("1970-01-01 00:00:00", tz = "UTC"))
})

test_that("to_dttm() treat_number_as = 'milliseconds' divides by 1000 (#372)", {
  expected <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  expect_identical(
    to_dttm(1704110400000, treat_number_as = "milliseconds"),
    expected
  )
  expect_identical(
    to_dttm(c(0L, NA), treat_number_as = "milliseconds"),
    as.POSIXct(c("1970-01-01 00:00:00", NA), tz = "UTC")
  )
  expect_identical(
    as.numeric(to_dttm(1500.5, treat_number_as = "milliseconds")),
    1.5005
  )
})

test_that("to_dttm() treat_number_as = 'seconds' is the default (#372)", {
  expect_identical(
    to_dttm(1.5, treat_number_as = "seconds"),
    to_dttm(1.5)
  )
  expect_identical(as.numeric(to_dttm(1.5)), 1.5)
  expect_identical(
    to_dttm(c(1L, NA)),
    as.POSIXct(c("1970-01-01 00:00:01", NA), tz = "UTC")
  )
  expect_identical(
    to_dttm(1704110400),
    as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  )
})

test_that("to_dttm() treat_number_as = 'error' rejects numbers (#372)", {
  expect_pkg_error_classes(
    to_dttm(1, treat_number_as = "error"),
    "stbl",
    "coerce",
    "datetime"
  )
  expect_pkg_error_classes(
    to_dttm(1L, treat_number_as = "error"),
    "stbl",
    "coerce",
    "datetime"
  )
  expect_pkg_error_classes(
    to_dttm(NA_real_, treat_number_as = "error"),
    "stbl",
    "coerce",
    "datetime"
  )
})

test_that("to_dttm() validates treat_number_as (#372)", {
  expect_error(to_dttm(1, treat_number_as = "bogus"), class = "rlang_error")
})

test_that("treat_number_as passes through to_dttm_scalar() (#372)", {
  expected <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  expect_identical(
    to_dttm_scalar(1704110400000, treat_number_as = "milliseconds"),
    expected
  )
  expect_pkg_error_classes(
    to_dttm_scalar(1, treat_number_as = "error"),
    "stbl",
    "coerce",
    "datetime"
  )
})

test_that("to_dttm() errors properly for other types (#105, #369)", {
  given <- as.raw(1:10)
  expect_pkg_error_classes(to_dttm(given), "stbl", "coerce", "datetime")
})

test_that("to_dttm_scalar() allows length-1 date-times through (#105)", {
  given <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  expect_identical(to_dttm_scalar(given), given)
})

test_that("to_dttm_scalar() applies tz to length-1 date-times (#423)", {
  given <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  result <- to_dttm_scalar(given, tz = "America/Chicago")
  expect_identical(attr(result, "tzone"), "America/Chicago")
  expect_equal(as.numeric(result), as.numeric(given))
})

test_that("to_dttm_scalar() rejects an unrecognized tz for length-1 date-times (#423)", {
  expect_pkg_error_classes(
    to_dttm_scalar(Sys.time(), tz = "Bogus/Zone"),
    "stbl",
    "bad_tz"
  )
})

test_that("to_dttm_scalar() converts length-1 input (#105)", {
  expect_identical(
    to_dttm_scalar("2024-01-01T12:00:00Z"),
    as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  )
})

test_that("to_dttm_scalar() provides informative error messages (#105)", {
  given <- c("2024-01-01T12:00:00Z", "2024-06-15T00:00:00Z")
  expect_pkg_error_snapshot(to_dttm_scalar(given), "stbl", "non_scalar")
  expect_pkg_error_snapshot(
    wrapped_to_dttm_scalar(given),
    "stbl",
    "non_scalar"
  )
})

test_that("to_dttm_scalar() respects allow_null (#105)", {
  given <- NULL
  expect_pkg_error_snapshot(to_dttm_scalar(given), "stbl", "bad_null")
  expect_pkg_error_snapshot(
    wrapped_to_dttm_scalar(given),
    "stbl",
    "bad_null"
  )
})

test_that("to_dttm_scalar() respects allow_zero_length (#105)", {
  given <- as.POSIXct(character(), tz = "UTC")
  expect_pkg_error_snapshot(to_dttm_scalar(given), "stbl", "bad_empty")
})

test_that("to_dttm() lets tz override the tzone of POSIXct input (#370)", {
  given <- as.POSIXct("2024-01-01 12:00:00", tz = "Asia/Tokyo")
  result <- to_dttm(given, tz = "America/Chicago")
  expect_identical(attr(result, "tzone"), "America/Chicago")
  expect_identical(as.numeric(result), as.numeric(given))
})

test_that("to_dttm() resolves an empty tz to the local time zone (#370)", {
  given <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  inputs <- list(
    given,
    as.POSIXlt(given),
    "2024-01-01T12:00:00Z",
    0,
    as.Date("2024-01-01")
  )
  for (zone in c("America/Chicago", "Asia/Tokyo")) {
    withr::local_timezone(zone)
    for (x in inputs) {
      result <- to_dttm(x, tz = "")
      expect_identical(attr(result, "tzone"), zone)
    }
  }
})

test_that("to_dttm() keeps the instant when resolving an empty tz (#370)", {
  withr::local_timezone("America/Chicago")
  given <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  expect_identical(as.numeric(to_dttm(given, tz = "")), as.numeric(given))
})

test_that("to_dttm() rejects tz values that aren't time zones (#370)", {
  expect_pkg_error_snapshot(
    to_dttm("2024-01-01T12:00:00Z", tz = "this is not a timezone"),
    "stbl",
    "bad_tz"
  )
})

test_that("to_dttm_scalar() resolves an empty tz (#370)", {
  withr::local_timezone("Asia/Tokyo")
  result <- to_dttm_scalar("2024-01-01T12:00:00Z", tz = "")
  expect_identical(attr(result, "tzone"), "Asia/Tokyo")
})

test_that("to_dttm() treat_number_as = 'days' gives midnight UTC (#381)", {
  expected <- as.POSIXct("2024-01-01", tz = "UTC")
  expect_identical(to_dttm(19723, treat_number_as = "days"), expected)
  expect_identical(to_dttm(19723L, treat_number_as = "days"), expected)
  expect_identical(
    to_dttm(c(0, NA), treat_number_as = "days"),
    as.POSIXct(c("1970-01-01", NA), tz = "UTC")
  )
  expect_identical(
    as.numeric(to_dttm(1.5, treat_number_as = "days")),
    129600
  )
})

test_that("to_dttm() treat_number_as = 'days' respects tz (#381)", {
  result <- to_dttm(19723, tz = "America/New_York", treat_number_as = "days")
  expect_identical(attr(result, "tzone"), "America/New_York")
  expect_identical(as.numeric(result), 1704067200)
  expect_pkg_error_classes(
    to_dttm(1, tz = "not/a_tz", treat_number_as = "days"),
    "stbl",
    "bad_tz"
  )
})

test_that("to_dttm() converts an empty list to an empty datetime (#392)", {
  expect_identical(
    to_dttm(list()),
    as.POSIXct(character(), tz = "UTC")
  )
})

test_that("to_dttm() still rejects non-empty lists (#392)", {
  expect_pkg_error_classes(to_dttm(list(1)), "stbl", "coerce", "datetime")
})

test_that("to_dttm() accepts custom accepted_datetime_formats (#437)", {
  expect_identical(
    to_dttm(
      "11/13/2018 08:00:00",
      accepted_datetime_formats = "%m/%d/%Y %H:%M:%S"
    ),
    as.POSIXct("2018-11-13 08:00:00", tz = "UTC")
  )
  expect_identical(
    to_dttm(
      factor("11/13/2018 08:00:00"),
      accepted_datetime_formats = "%m/%d/%Y %H:%M:%S"
    ),
    as.POSIXct("2018-11-13 08:00:00", tz = "UTC")
  )
  expect_identical(
    to_dttm_scalar(
      "11/13/2018 08:00:00",
      accepted_datetime_formats = "%m/%d/%Y %H:%M:%S"
    ),
    as.POSIXct("2018-11-13 08:00:00", tz = "UTC")
  )
})

test_that("to_dttm() treats a missing offset as wall-clock time in tz (#437)", {
  expect_identical(
    to_dttm(
      "2024-01-01 12:00:00",
      tz = "America/Chicago",
      accepted_datetime_formats = "%Y-%m-%d %H:%M:%S"
    ),
    as.POSIXct("2024-01-01 12:00:00", tz = "America/Chicago")
  )
  expect_identical(
    to_dttm(
      "2024-01-01 12:00:00-05:00",
      accepted_datetime_formats = "%Y-%m-%d %H:%M:%S"
    ),
    as.POSIXct("2024-01-01 17:00:00", tz = "UTC")
  )
})

test_that("to_dttm() requires one format to work for every element (#437)", {
  expect_pkg_error_classes(
    to_dttm(
      c("2024-01-01 00:00:00", "11/13/2018 08:00:00"),
      accepted_datetime_formats = "%Y-%m-%d %H:%M:%S"
    ),
    "stbl",
    "incompatible_values",
    "datetime"
  )
})

test_that(".format_to_capture_regex() tracks field order (#326)", {
  parts <- .format_to_capture_regex("%m/%d/%Y")
  expect_equal(parts$regex, "(\\d{2})/(\\d{2})/(\\d{4})")
  expect_equal(parts$fields, c("m", "d", "Y"))
})

test_that(".format_to_capture_regex() handles all specifiers and reordering (#326)", {
  parts <- .format_to_capture_regex("%Y-%m-%d %H:%M:%S")
  expect_equal(
    parts$regex,
    "(\\d{4})-(\\d{2})-(\\d{2}) (\\d{2}):(\\d{2}):(\\d{2})"
  )
  expect_equal(parts$fields, c("Y", "m", "d", "H", "M", "S"))
})

test_that(".try_dttm_formats() returns early when the first format succeeds (#326)", {
  result <- .try_dttm_formats(
    c(
      "2024-01-01T12:00:00Z",
      "2024-01-01T12:00:00+05:00",
      "2024-01-01T12:00:00"
    ),
    "%Y-%m-%dT%H:%M:%S",
    tz = "UTC"
  )
  expect_equal(
    result$parsed,
    as.POSIXct(
      c("2024-01-01 12:00:00", "2024-01-01 07:00:00", "2024-01-01 12:00:00"),
      tz = "UTC"
    )
  )
  expect_equal(result$failures, c(FALSE, FALSE, FALSE))
})

test_that(".try_dttm_formats() falls back to a later format (#326)", {
  result <- .try_dttm_formats(
    c("2024-01-01", "2024-01-02"),
    c("%Y-%m-%dT%H:%M:%S", "%Y-%m-%d"),
    tz = "UTC"
  )
  expect_equal(
    result$parsed,
    as.POSIXct(c("2024-01-01", "2024-01-02"), tz = "UTC")
  )
  expect_equal(result$failures, c(FALSE, FALSE))
})

test_that(".try_dttm_formats() treats a missing offset as wall-clock time in tz (#326)", {
  result <- .try_dttm_formats(
    "2024-01-01T12:00:00",
    "%Y-%m-%dT%H:%M:%S",
    tz = "America/Chicago"
  )
  expect_equal(
    result$parsed,
    as.POSIXct("2024-01-01 12:00:00", tz = "America/Chicago")
  )
  expect_false(result$failures)
})

test_that(".try_dttm_formats() skips elements that are NA or the wrong shape (#326)", {
  result <- .try_dttm_formats(
    c(NA_character_, "not-a-date"),
    "%Y-%m-%dT%H:%M:%S",
    tz = "UTC"
  )
  expect_true(all(is.na(result$parsed)))
  expect_equal(result$failures, c(FALSE, TRUE))
})

test_that(".try_dttm_formats() returns the first format's result when none succeed (#326)", {
  result <- .try_dttm_formats(
    "2024-02-30T12:00:00",
    "%Y-%m-%dT%H:%M:%S",
    tz = "UTC"
  )
  expect_true(is.na(result$parsed))
  expect_true(result$failures)
})

test_that(".parse_dttm_matches() defaults missing time fields to midnight (#326)", {
  parts <- .format_to_capture_regex("%Y-%m-%d")
  pattern <- paste0("^", parts$regex, "(Z|z|[+-]\\d{2}:\\d{2})?$")
  x <- c("2024-01-01", "2024-06-15")
  matches <- regmatches(x, regexec(pattern, x))
  parsed <- .parse_dttm_matches(matches, parts$fields, tz = "UTC")
  expect_equal(parsed, as.POSIXct(c("2024-01-01", "2024-06-15"), tz = "UTC"))
})

test_that(".parse_dttm_matches() returns NA for calendar-invalid dates (#326)", {
  parts <- .format_to_capture_regex("%Y-%m-%dT%H:%M:%S")
  pattern <- paste0("^", parts$regex, "(Z|z|[+-]\\d{2}:\\d{2})?$")
  x <- "2024-02-30T12:00:00"
  matches <- regmatches(x, regexec(pattern, x))
  parsed <- .parse_dttm_matches(matches, parts$fields, tz = "UTC")
  expect_true(is.na(parsed))
})

test_that(".parse_dttm_matches() applies an explicit UTC offset (#326)", {
  parts <- .format_to_capture_regex("%Y-%m-%dT%H:%M:%S")
  pattern <- paste0("^", parts$regex, "(Z|z|[+-]\\d{2}:\\d{2})?$")
  x <- "2024-01-01T12:00:00+05:00"
  matches <- regmatches(x, regexec(pattern, x))
  parsed <- .parse_dttm_matches(matches, parts$fields, tz = "UTC")
  expect_equal(parsed, as.POSIXct("2024-01-01 07:00:00", tz = "UTC"))
})

test_that("to_dttm() handles leap seconds, 24:00:00, and year 0000 (#440)", {
  expect_identical(
    to_dttm("2016-12-31T23:59:60Z"),
    as.POSIXct("2017-01-01 00:00:00", tz = "UTC")
  )
  expect_identical(
    to_dttm("2024-01-01T24:00:00Z"),
    as.POSIXct("2024-01-02 00:00:00", tz = "UTC")
  )
  # Compare components: format()'s zero-padding of %Y for years < 1000 varies by
  # platform.
  year_zero <- as.POSIXlt(to_dttm("0000-01-01T00:00:00Z"))
  expect_identical(
    c(year_zero$year + 1900L, year_zero$mon, year_zero$mday),
    c(0L, 0L, 1L)
  )
})

test_that("to_dttm() applies RFC 3339 offsets (#440)", {
  expect_identical(
    to_dttm("2024-01-01T12:00:00+05:30"),
    as.POSIXct("2024-01-01 06:30:00", tz = "UTC")
  )
  expect_identical(
    to_dttm("2024-01-01T00:00:00-01:00"),
    as.POSIXct("2024-01-01 01:00:00", tz = "UTC")
  )
})

test_that("to_dttm() errors for wall-clock times in a DST gap (#440)", {
  expect_pkg_error_classes(
    to_dttm(
      "2024-03-10 02:30:00",
      accepted_datetime_formats = "%Y-%m-%d %H:%M:%S",
      tz = "America/New_York"
    ),
    "stbl",
    "incompatible_values",
    "datetime"
  )
})

test_that("to_dttm() matches a literal '.' in accepted formats (#440)", {
  fmt <- "%Y-%m-%d.%H"
  expect_identical(
    to_dttm("2024-01-01.05", accepted_datetime_formats = fmt, tz = "UTC"),
    as.POSIXct("2024-01-01 05:00:00", tz = "UTC")
  )
  expect_error(
    to_dttm("2024-01-01x05", accepted_datetime_formats = fmt, tz = "UTC")
  )
})

test_that(".try_dttm_formats() delegates unsupported formats to R (#440)", {
  expect_identical(
    .try_dttm_formats("24-01-01 05", "%y-%m-%d %H", tz = "UTC"),
    .try_dttm_formats_r("24-01-01 05", "%y-%m-%d %H", tz = "UTC")
  )
})

test_that("to_dttm() falls back to R for unsupported formats (#440)", {
  expect_null(.Call(stbl_chr_to_dttm, "2024-01-01 5PM", "%Y-%m-%d %I%p"))
  expect_null(.Call(stbl_chr_to_dttm, "2024-01-01", "%Y-%m-%d-%d"))
  expect_identical(
    .try_dttm_formats("2024-01-01 05", "%Y-%m-%d %H", tz = "UTC"),
    .try_dttm_formats_r("2024-01-01 05", "%Y-%m-%d %H", tz = "UTC")
  )
})
