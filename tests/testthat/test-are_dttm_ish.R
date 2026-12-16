test_that("are_dttm_ish() works for date-times, dates, and NULL (#439)", {
  expect_identical(are_dttm_ish(.POSIXct(c(0, NA), tz = "UTC")), c(TRUE, TRUE))
  expect_identical(are_dttm_ish(as.POSIXlt(.POSIXct(0, tz = "UTC"))), TRUE)
  expect_identical(are_dttm_ish(as.Date("2024-01-01")), TRUE)
  expect_identical(are_dttm_ish(NULL), logical(0))
})

test_that("are_dttm_ish() works for characters (#439)", {
  expect_identical(
    are_dttm_ish(c(
      "2024-01-01T12:00:00Z",
      "2024-01-01T12:00:00-05:00",
      "2024-01-01 12:00",
      "a",
      NA
    )),
    c(TRUE, TRUE, FALSE, FALSE, TRUE)
  )
})

test_that("are_dttm_ish() respects accepted_datetime_formats and tz (#439)", {
  fmt <- "%m/%d/%Y %H:%M:%S"
  expect_identical(
    are_dttm_ish(
      c("11/13/2018 12:00:00", "2024-01-01T12:00:00Z"),
      accepted_datetime_formats = fmt
    ),
    c(TRUE, FALSE)
  )
  # A wall-clock time in a daylight-saving gap doesn't exist.
  expect_identical(
    are_dttm_ish(
      c("03/10/2024 02:30:00", "03/10/2024 03:30:00"),
      tz = "America/New_York",
      accepted_datetime_formats = fmt
    ),
    c(FALSE, TRUE)
  )
  expect_error(
    are_dttm_ish(
      "11/13/2018 12:00:00",
      tz = "not/a_zone",
      accepted_datetime_formats = fmt
    )
  )
})

test_that("are_dttm_ish() works for factors (#439)", {
  expect_identical(
    are_dttm_ish(factor(c("2024-01-01T12:00:00Z", "a"))),
    c(TRUE, FALSE)
  )
})

test_that("are_dttm_ish() works for numbers (#439)", {
  expect_identical(are_dttm_ish(c(0, 1L, NA)), rep(TRUE, 3))
  expect_identical(are_dttm_ish(1, treat_number_as = "days"), TRUE)
  expect_identical(are_dttm_ish(1, treat_number_as = "error"), FALSE)
})

test_that("are_dttm_ish() works for lists and other types (#439)", {
  expect_identical(
    are_dttm_ish(list("2024-01-01T12:00:00Z", 0, "a")),
    c(TRUE, TRUE, FALSE)
  )
  expect_identical(are_dttm_ish(c(NA, NA)), c(TRUE, TRUE))
  expect_false(are_dttm_ish(mean))
})

test_that("is_dttm_ish() and the datetime synonyms work (#439)", {
  expect_true(is_dttm_ish(c("2024-01-01T12:00:00Z", NA)))
  expect_false(is_datetime_ish(c("2024-01-01T12:00:00Z", "a")))
  expect_identical(are_datetime_ish(0), TRUE)
})

test_that("are_dttm_ish() agrees with to_dttm() for %y and month names (#439)", {
  withr::local_locale(c(LC_TIME = "C"))
  expect_identical(
    are_dttm_ish(
      c(
        "02/01/24 01:02:03",
        "02/01/24 01:02:03+02:00",
        "30/02/24 01:02:03",
        "bad",
        NA
      ),
      accepted_datetime_formats = "%d/%m/%y %H:%M:%S"
    ),
    c(TRUE, TRUE, FALSE, FALSE, TRUE)
  )
  expect_identical(
    are_dttm_ish(
      c("02 Jan 2024 13:14", "32 Jan 2024 13:14", NA),
      accepted_datetime_formats = "%d %b %Y %H:%M"
    ),
    c(TRUE, FALSE, TRUE)
  )
})

test_that("are_dttm_ish() and is_dttm_ish() error on unused dots (#444)", {
  expect_dots_not_empty_errors(
    are_dttm_ish,
    list(
      as.POSIXct("2024-01-01 12:00:00", tz = "UTC"),
      as.POSIXlt("2024-01-01 12:00:00", tz = "UTC"),
      as.Date("2024-01-01"),
      "2024-01-01T12:00:00Z",
      factor("2024-01-01T12:00:00Z"),
      0,
      list("2024-01-01T12:00:00Z"),
      list(),
      NULL
    )
  )
  expect_dots_not_empty_errors(
    is_dttm_ish,
    list(
      as.POSIXct("2024-01-01 12:00:00", tz = "UTC"),
      list(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
    )
  )
})
