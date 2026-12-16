test_that("are_time_ish() works for date-times and NULL (#439)", {
  expect_identical(are_time_ish(.POSIXct(c(0, NA), tz = "UTC")), c(TRUE, TRUE))
  expect_identical(are_time_ish(as.POSIXlt(.POSIXct(0, tz = "UTC"))), TRUE)
  expect_identical(are_time_ish(NULL), logical(0))
})

test_that("are_time_ish() works for characters (#439)", {
  expect_identical(
    are_time_ish(c("13:20:00Z", "13:20:00-05:00", "13:20:00", "a", NA)),
    c(TRUE, TRUE, FALSE, FALSE, TRUE)
  )
})

test_that("are_time_ish() works for factors (#439)", {
  expect_identical(are_time_ish(factor(c("13:20:00Z", "a"))), c(TRUE, FALSE))
})

test_that("are_time_ish() works for numbers (#439)", {
  expect_identical(
    are_time_ish(c(0, 86399, 86400, -1, NA, Inf)),
    c(TRUE, TRUE, FALSE, FALSE, TRUE, FALSE)
  )
  expect_identical(are_time_ish(c(0L, 5L)), c(TRUE, TRUE))
  expect_identical(
    are_time_ish(c(0, 86399999, 86400000), treat_number_as = "milliseconds"),
    c(TRUE, TRUE, FALSE)
  )
  expect_identical(
    are_time_ish(c(0.5, 1), treat_number_as = "days"),
    c(TRUE, FALSE)
  )
  expect_identical(are_time_ish(1, treat_number_as = "error"), FALSE)
})

test_that("are_time_ish() works for difftimes (#439)", {
  expect_identical(
    are_time_ish(as.difftime(c(1, 24), units = "hours")),
    c(TRUE, FALSE)
  )
  expect_identical(are_time_ish(hms::hms(3600)), TRUE)
})

test_that("are_time_ish() works for lists and other types (#439)", {
  expect_identical(
    are_time_ish(list("13:20:00Z", 0, "a")),
    c(TRUE, TRUE, FALSE)
  )
  expect_identical(are_time_ish(c(NA, NA)), c(TRUE, TRUE))
  expect_false(are_time_ish(mean))
})

test_that("is_time_ish() checks all elements (#439)", {
  expect_true(is_time_ish(c("13:20:00Z", NA)))
  expect_false(is_time_ish(c("13:20:00Z", "a")))
})

test_that("are_time_ish() and is_time_ish() error on unused dots (#444)", {
  expect_dots_not_empty_errors(
    are_time_ish,
    list(
      as.POSIXct("2024-01-01 12:00:00", tz = "UTC"),
      as.POSIXlt("2024-01-01 12:00:00", tz = "UTC"),
      as.difftime(5, units = "mins"),
      "13:20:00Z",
      factor("13:20:00Z"),
      3600,
      list("13:20:00Z"),
      list(),
      NULL
    )
  )
  expect_dots_not_empty_errors(
    is_time_ish,
    list(
      as.POSIXct("2024-01-01 12:00:00", tz = "UTC"),
      list(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
    )
  )
})
