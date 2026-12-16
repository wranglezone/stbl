test_that("are_dur_ish() works for durations and NULL (#439)", {
  skip_if_not_installed("lubridate")
  expect_identical(are_dur_ish(lubridate::days(1:2)), c(TRUE, TRUE))
  expect_identical(are_dur_ish(as.difftime(5, units = "mins")), TRUE)
  expect_identical(are_dur_ish(NULL), logical(0))
})

test_that("are_dur_ish() works for characters (#439)", {
  expect_identical(
    are_dur_ish(c("P1Y2M3DT4H5M6S", "P2W", "1 day", "a", NA)),
    c(TRUE, TRUE, FALSE, FALSE, TRUE)
  )
})

test_that("are_dur_ish() works for factors (#439)", {
  expect_identical(are_dur_ish(factor(c("P1D", "a"))), c(TRUE, FALSE))
})

test_that("are_dur_ish() works for numbers (#439)", {
  expect_identical(are_dur_ish(c(0, 1L, NA)), rep(TRUE, 3))
  expect_identical(are_dur_ish(1, treat_number_as = "days"), TRUE)
  expect_identical(are_dur_ish(1, treat_number_as = "error"), FALSE)
})

test_that("are_dur_ish() works for lists and other types (#439)", {
  expect_identical(are_dur_ish(list("P1D", 60, "a")), c(TRUE, TRUE, FALSE))
  expect_identical(are_dur_ish(c(NA, NA)), c(TRUE, TRUE))
  expect_false(are_dur_ish(mean))
})

test_that("is_dur_ish() and the duration synonyms work (#439)", {
  expect_true(is_dur_ish(c("P1D", NA)))
  expect_false(is_duration_ish(c("P1D", "a")))
  expect_identical(are_duration_ish("P1D"), TRUE)
})

test_that("are_dur_ish() and is_dur_ish() error on unused dots (#444)", {
  expect_dots_not_empty_errors(
    are_dur_ish,
    list(
      lubridate::period(day = 1),
      as.difftime(5, units = "mins"),
      "P1D",
      factor("P1D"),
      60,
      list("P1D"),
      list(),
      NULL
    )
  )
  expect_dots_not_empty_errors(
    is_dur_ish,
    list(
      lubridate::period(day = 1),
      list(lubridate::period(day = 1))
    )
  )
})
