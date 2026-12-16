test_that("stabilize_dttm() converts and returns date-times (#105)", {
  given <- c("2024-01-01T12:00:00Z", "2024-06-15T00:00:00Z")
  expect_identical(stabilize_dttm(given), to_dttm(given))
})

test_that("stabilize_dttm() normalizes to the requested tz (#105)", {
  result <- stabilize_dttm("2024-01-01T12:00:00Z", tz = "America/Chicago")
  expect_identical(attr(result, "tzone"), "America/Chicago")
})

test_that("stabilize_dttm() works for NULL (#105)", {
  expect_null(stabilize_dttm(NULL))
  expect_pkg_error_snapshot(
    stabilize_dttm(NULL, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
})

test_that("stabilize_dttm() respects allow_na (#105)", {
  given <- to_dttm(c("2024-01-01T12:00:00Z", NA))
  expect_identical(stabilize_dttm(given), given)
  expect_pkg_error_snapshot(
    stabilize_dttm(given, allow_na = FALSE),
    "stbl",
    "bad_na"
  )
})

test_that("stabilize_dttm() checks min_value (#105)", {
  given <- to_dttm(c("2024-01-01T00:00:00Z", "2024-06-15T00:00:00Z"))
  expect_identical(
    stabilize_dttm(
      given,
      min_value = "2024-01-01T00:00:00Z",
      max_value = "2024-12-31T00:00:00Z"
    ),
    given
  )
  expect_pkg_error_snapshot(
    stabilize_dttm(given, min_value = "2024-06-01T00:00:00Z"),
    "stbl",
    "outside_range"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_dttm(given, min_value = "2024-06-01T00:00:00Z"),
    "stbl",
    "outside_range"
  )
})

test_that("stabilize_dttm() checks max_value (#105)", {
  given <- to_dttm(c("2024-01-01T00:00:00Z", "2024-06-15T00:00:00Z"))
  expect_pkg_error_snapshot(
    stabilize_dttm(given, max_value = "2024-03-01T00:00:00Z"),
    "stbl",
    "outside_range"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_dttm(given, max_value = "2024-03-01T00:00:00Z"),
    "stbl",
    "outside_range"
  )
})

test_that("stabilize_dttm() attaches value failure locations (#105)", {
  cnd <- rlang::catch_cnd(stabilize_dttm(
    to_dttm(c(
      "2024-01-01T00:00:00Z",
      "2024-07-01T00:00:00Z",
      "2024-02-01T00:00:00Z"
    )),
    min_value = "2024-06-01T00:00:00Z"
  ))
  expect_identical(cnd$locations, c(1L, 3L))
})

test_that("stabilize_dttm() describes a single out-of-range value (#105)", {
  expect_pkg_error_snapshot(
    stabilize_dttm(
      to_dttm("2024-01-01T00:00:00Z"),
      min_value = "2024-06-01T00:00:00Z"
    ),
    "stbl",
    "outside_range"
  )
})

test_that("stabilize_dttm() checks size (#105)", {
  given <- to_dttm(c("2024-01-01T00:00:00Z", "2024-06-15T00:00:00Z"))
  expect_pkg_error_snapshot(
    stabilize_dttm(given, min_size = 3),
    "stbl",
    "size_too_small"
  )
  expect_pkg_error_snapshot(
    stabilize_dttm(given, max_size = 1),
    "stbl",
    "size_too_large"
  )
})

test_that("stabilize_dttm() enforces unique elements (#105)", {
  given <- to_dttm(c("2024-01-01T00:00:00Z", "2024-06-15T00:00:00Z"))
  expect_identical(stabilize_dttm(given, unique = TRUE), given)
  expect_pkg_error_classes(
    stabilize_dttm(
      to_dttm(c("2024-01-01T00:00:00Z", "2024-01-01T00:00:00Z")),
      unique = TRUE
    ),
    "stbl",
    "duplicate_elements"
  )
})

test_that("stabilize_dttm() checks allowed_values (#105)", {
  given <- to_dttm(c("2024-01-01T00:00:00Z", "2024-06-15T00:00:00Z"))
  expect_identical(
    stabilize_dttm(
      given,
      allowed_values = c("2024-01-01T00:00:00Z", "2024-06-15T00:00:00Z")
    ),
    given
  )
  expect_pkg_error_snapshot(
    stabilize_dttm(given, allowed_values = "2024-01-01T00:00:00Z"),
    "stbl",
    "allowed_values"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_dttm(
      given,
      allowed_values = "2024-01-01T00:00:00Z"
    ),
    "stbl",
    "allowed_values"
  )
})

test_that("stabilize_dttm() passes accepted_datetime_formats along (#326, #437)", {
  expect_identical(
    stabilize_dttm(
      "11/13/2018 08:00:00",
      accepted_datetime_formats = locale_datetime_formats("en_US.UTF-8")
    ),
    as.POSIXct("2018-11-13 08:00:00", tz = "UTC")
  )
  expect_identical(
    stabilize_dttm_scalar(
      "13/11/2018 08:00:00",
      accepted_datetime_formats = "%d/%m/%Y %H:%M:%S"
    ),
    as.POSIXct("2018-11-13 08:00:00", tz = "UTC")
  )
})

test_that("stabilize_dttm() rejects an unrecognized tz (#105)", {
  expect_pkg_error_snapshot(
    stabilize_dttm("2024-01-01T12:00:00Z", tz = "Bogus/Zone"),
    "stbl",
    "bad_tz"
  )
})

test_that("stabilise_dttm() exists (#105)", {
  expect_no_error(stabilise_dttm("2024-01-01T12:00:00Z"))
})

test_that("stabilize_datetime() exists (#105)", {
  expect_no_error(stabilize_datetime("2024-01-01T12:00:00Z"))
})

test_that("stabilise_datetime() exists (#105)", {
  expect_no_error(stabilise_datetime("2024-01-01T12:00:00Z"))
})

test_that("stabilize_dttm_scalar() applies tz to length-1 date-times (#423)", {
  given <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  result <- stabilize_dttm_scalar(given, tz = "America/Chicago")
  expect_identical(attr(result, "tzone"), "America/Chicago")
  expect_pkg_error_classes(
    stabilize_dttm_scalar(given, tz = "Bogus/Zone"),
    "stbl",
    "bad_tz"
  )
})

test_that("stabilize_dttm_scalar() allows length-1 date-times through (#105)", {
  given <- to_dttm("2024-01-01T12:00:00Z")
  expect_identical(stabilize_dttm_scalar(given), given)
  expect_null(stabilize_dttm_scalar(NULL, allow_null = TRUE))
})

test_that("stabilize_dttm_scalar() respects allow_null (#105)", {
  expect_pkg_error_snapshot(
    stabilize_dttm_scalar(NULL),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_dttm_scalar(NULL),
    "stbl",
    "bad_null"
  )
})

test_that("stabilize_dttm_scalar() errors on non-scalars (#105)", {
  given <- to_dttm(c("2024-01-01T12:00:00Z", "2024-06-15T00:00:00Z"))
  expect_pkg_error_snapshot(
    stabilize_dttm_scalar(given),
    "stbl",
    "non_scalar"
  )
  expect_pkg_error_snapshot(
    wrapped_stabilize_dttm_scalar(given),
    "stbl",
    "non_scalar"
  )
})

test_that("stabilize_dttm_scalar() checks allowed_values (#105)", {
  expect_identical(
    stabilize_dttm_scalar(
      "2024-01-01T12:00:00Z",
      allowed_values = c("2024-01-01T12:00:00Z", "2024-06-15T00:00:00Z")
    ),
    to_dttm("2024-01-01T12:00:00Z")
  )
  expect_pkg_error_snapshot(
    stabilize_dttm_scalar(
      "2024-07-01T00:00:00Z",
      allowed_values = "2024-01-01T00:00:00Z"
    ),
    "stbl",
    "allowed_values"
  )
})

test_that("stabilise_dttm_scalar() exists (#105)", {
  expect_no_error(stabilise_dttm_scalar("2024-01-01T12:00:00Z"))
})

test_that("stabilize_datetime_scalar() exists (#105)", {
  expect_no_error(stabilize_datetime_scalar("2024-01-01T12:00:00Z"))
})

test_that("stabilise_datetime_scalar() exists (#105)", {
  expect_no_error(stabilise_datetime_scalar("2024-01-01T12:00:00Z"))
})

test_that("stabilize_dttm() resolves an empty tz to the local time zone (#370)", {
  withr::local_timezone("America/Chicago")
  result <- stabilize_dttm("2024-01-01 12:00:00", tz = "")
  expect_identical(attr(result, "tzone"), "America/Chicago")
  expect_identical(
    result,
    as.POSIXct("2024-01-01 12:00:00", tz = "America/Chicago")
  )
})

test_that("specify_dttm() resolves an empty tz to the local time zone (#370)", {
  withr::local_timezone("Asia/Tokyo")
  result <- specify_dttm(tz = "")("2024-01-01T12:00:00Z")
  expect_identical(attr(result, "tzone"), "Asia/Tokyo")
})

test_that("stabilize_dttm() respects treat_number_as (#372)", {
  expected <- as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  expect_identical(
    stabilize_dttm(1704110400000, treat_number_as = "milliseconds"),
    expected
  )
  expect_identical(stabilize_dttm(1704110400), expected)
  expect_identical(
    stabilize_dttm(1704110400L, treat_number_as = "seconds"),
    expected
  )
  expect_pkg_error_classes(
    stabilize_dttm(1, treat_number_as = "error"),
    "stbl",
    "coerce",
    "datetime"
  )
  expect_error(
    stabilize_dttm(1, treat_number_as = "bogus"),
    class = "rlang_error"
  )
})

test_that("stabilize_dttm() ignores treat_number_as for non-numbers (#372)", {
  expect_identical(
    stabilize_dttm("2024-01-01T12:00:00Z", treat_number_as = "error"),
    as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  )
  expect_identical(
    stabilize_dttm(
      factor("2024-01-01T12:00:00Z"),
      treat_number_as = "error"
    ),
    as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  )
})

test_that("stabilize_dttm_scalar() respects treat_number_as (#372)", {
  expect_identical(
    stabilize_dttm_scalar(1704110400000, treat_number_as = "milliseconds"),
    as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  )
  expect_pkg_error_classes(
    stabilize_dttm_scalar(1, treat_number_as = "error"),
    "stbl",
    "coerce",
    "datetime"
  )
  expect_identical(
    stabilize_dttm_scalar("2024-01-01T12:00:00Z", treat_number_as = "error"),
    as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  )
})

test_that("stabilize_dttm() ignores an NA bound (#440)", {
  given <- as.POSIXct(c("2024-01-01", NA), tz = "UTC")
  expect_identical(stabilize_dttm(given, max_value = NA), given)
})

test_that("stabilize_dttm() accepts %y formats (#439)", {
  expect_identical(
    stabilize_dttm(
      "02/01/24 13:14:15",
      accepted_datetime_formats = "%d/%m/%y %H:%M:%S",
      tz = "UTC"
    ),
    as.POSIXct("2024-01-02 13:14:15", tz = "UTC")
  )
})

test_that("stabilize_dttm() errors for unused dots (#444)", {
  expect_dots_not_empty_errors(stabilize_dttm, list("2024-01-01T12:00:00Z", 0))
  expect_dots_not_empty_errors(
    stabilize_dttm_scalar,
    list("2024-01-01T12:00:00Z")
  )
})
