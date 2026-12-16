test_that("are_date_ish() works for dates, date-times, and NULL (#439)", {
  expect_identical(are_date_ish(as.Date(c("2024-01-01", NA))), c(TRUE, TRUE))
  expect_identical(are_date_ish(.POSIXct(0, tz = "UTC")), TRUE)
  expect_identical(are_date_ish(as.POSIXlt(.POSIXct(0, tz = "UTC"))), TRUE)
  expect_identical(are_date_ish(NULL), logical(0))
})

test_that("are_date_ish() works for characters (#439)", {
  expect_identical(
    are_date_ish(c("2024-01-01", "11/13/2018", "a", NA)),
    c(TRUE, FALSE, FALSE, TRUE)
  )
})

test_that("are_date_ish() respects accepted_datetime_formats (#439)", {
  expect_identical(
    are_date_ish(
      c("11/13/2018", "2024-01-01"),
      accepted_datetime_formats = "%m/%d/%Y"
    ),
    c(TRUE, FALSE)
  )
})

test_that("are_date_ish() agrees with to_date() for %y and month names (#439)", {
  withr::local_locale(c(LC_TIME = "C"))
  expect_identical(
    are_date_ish(
      c("02/01/24", "30/02/24", "bad", NA),
      accepted_datetime_formats = "%d/%m/%y"
    ),
    c(TRUE, FALSE, FALSE, TRUE)
  )
  expect_identical(
    are_date_ish(
      c("02 Jan 2024", "32 Jan 2024", NA),
      accepted_datetime_formats = "%d %b %Y"
    ),
    c(TRUE, FALSE, TRUE)
  )
})

test_that("are_date_ish() works for factors (#439)", {
  expect_identical(
    are_date_ish(factor(c("2024-01-01", "a"))),
    c(TRUE, FALSE)
  )
})

test_that("are_date_ish() works for numbers (#439)", {
  expect_identical(are_date_ish(c(0, 1L, NA)), rep(TRUE, 3))
  expect_identical(are_date_ish(1:2, treat_number_as = "seconds"), rep(TRUE, 2))
  expect_identical(are_date_ish(1:2, treat_number_as = "error"), rep(FALSE, 2))
  expect_error(are_date_ish(1, treat_number_as = "weeks"))
})

test_that("are_date_ish() works for lists and other types (#439)", {
  expect_identical(
    are_date_ish(list("2024-01-01", 0, "a", c("2024-01-01", "2024-01-02"))),
    c(TRUE, TRUE, FALSE, FALSE)
  )
  expect_identical(are_date_ish(list("2024-01-01"), depth = 2), FALSE)
  expect_identical(are_date_ish(c(NA, NA)), c(TRUE, TRUE))
  expect_identical(are_date_ish(c(TRUE, NA)), c(FALSE, TRUE))
  expect_false(are_date_ish(mean))
})

test_that("is_date_ish() checks all elements (#439)", {
  expect_true(is_date_ish(c("2024-01-01", NA)))
  expect_false(is_date_ish(c("2024-01-01", "a")))
})

test_that("are_date_ish() accepts fewer digits in numeric fields (#439)", {
  expect_identical(
    are_date_ish(
      c("1/2/2024", "01/02/2024", "1/32/2024"),
      accepted_datetime_formats = "%m/%d/%Y"
    ),
    c(TRUE, TRUE, FALSE)
  )
})

test_that("are_date_ish() and is_date_ish() error on unused dots (#444)", {
  expect_dots_not_empty_errors(
    are_date_ish,
    list(
      as.Date("2024-01-01"),
      as.POSIXct("2024-01-01 12:00:00", tz = "UTC"),
      as.POSIXlt("2024-01-01 12:00:00", tz = "UTC"),
      "2024-01-01",
      factor("2024-01-01"),
      0,
      list("2024-01-01"),
      list(),
      NULL
    )
  )
  expect_dots_not_empty_errors(
    is_date_ish,
    list(
      as.Date("2024-01-01"),
      list(as.Date("2024-01-01"))
    )
  )
})
