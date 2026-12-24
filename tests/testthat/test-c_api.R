# chr -> date ------------------------------------------------------------------

test_that(".chr_to_date() parses dates (#440)", {
  expect_identical(
    .chr_to_date(c("2024-01-02", NA, "nope")),
    list(result = c(19724, NA, NA), valid = c(TRUE, TRUE, FALSE))
  )
})

test_that(".chr_to_date() tries each format in turn (#440)", {
  expect_identical(
    .chr_to_date("02/01/2024", c("%Y-%m-%d", "%d/%m/%Y"))$result,
    19724
  )
})

test_that(".chr_to_date() parses %y with the strptime() century pivot (#440, #439)", {
  res <- .chr_to_date(c("68-01-01", "69-01-01", "00-01-01", "bad"), "%y-%m-%d")
  expect_identical(
    res$result,
    c(
      as.numeric(as.Date("2068-01-01")),
      as.numeric(as.Date("1969-01-01")),
      as.numeric(as.Date("2000-01-01")),
      NA
    )
  )
  expect_identical(res$valid, c(TRUE, TRUE, TRUE, FALSE))
})

test_that(".chr_are_*ish() date/time functions return validity (#439)", {
  expect_identical(
    .chr_are_dateish(c("2024-01-02", NA, "nope")),
    c(TRUE, TRUE, FALSE)
  )
  expect_identical(
    .chr_are_dateish(c("24-01-02", "24-02-30"), "%y-%m-%d"),
    c(TRUE, FALSE)
  )
  expect_identical(
    .chr_are_dttmish(c("2024-01-02T03:04:05Z", NA, "nope")),
    c(TRUE, TRUE, FALSE)
  )
  expect_identical(
    .chr_are_dttmish("2024-01-02 03:04:05", "%Y-%m-%d %H:%M:%S"),
    TRUE
  )
  expect_identical(
    .chr_are_dttmish(c("24-01-02 03", "24-01-02"), "%y-%m-%d %H"),
    c(TRUE, FALSE)
  )
  expect_identical(
    .chr_are_timeish(c("13:20:00Z", NA, "13:20:00")),
    c(TRUE, TRUE, FALSE)
  )
  expect_identical(
    .chr_are_durish(c("P1D", NA, "1 day")),
    c(TRUE, TRUE, FALSE)
  )
})

# chr -> dbl -------------------------------------------------------------------

test_that(".chr_to_dbl() converts numeric strings (#221, #237)", {
  res <- .chr_to_dbl(c("1.5", "2.0", "-3.14"))
  expect_identical(res[["result"]], c(1.5, 2.0, -3.14))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".chr_to_dbl() converts Inf strings (#221, #237)", {
  res <- .chr_to_dbl(c("Inf", "-Inf"))
  expect_identical(res[["result"]], c(Inf, -Inf))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".chr_to_dbl() passes NA through as valid (#221, #237)", {
  res <- .chr_to_dbl(NA_character_)
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".chr_to_dbl() marks invalid strings as not valid (#221, #237)", {
  res <- .chr_to_dbl(c("a", "", "NaN"))
  expect_identical(res[["result"]], c(NA_real_, NA_real_, NA_real_))
  expect_identical(res[["valid"]], c(FALSE, FALSE, FALSE))
})

test_that(".chr_are_dblish() flags non-numeric strings (#noissue)", {
  expect_identical(
    .chr_are_dblish(c("1.5", "Inf", "a", "NaN", NA)),
    c(TRUE, TRUE, FALSE, FALSE, TRUE)
  )
})

# chr -> dttm ------------------------------------------------------------------

test_that(".chr_to_dttm() parses RFC 3339 date-times (#440)", {
  expect_identical(
    .chr_to_dttm("2024-01-02T03:04:05Z"),
    list(result = 1704164645, valid = TRUE, local = FALSE)
  )
})

test_that(".chr_to_dttm() flags local times from custom formats (#440)", {
  res <- .chr_to_dttm("2024-01-02 03:04:05", "%Y-%m-%d %H:%M:%S")
  expect_identical(res$result, 1704164645)
  expect_true(res$local)
})

test_that(".chr_to_dttm() parses %y with the strptime() century pivot (#440, #439)", {
  res <- .chr_to_dttm(c("68-01-01 00", "69-01-01 00"), "%y-%m-%d %H")
  expect_identical(
    res$result,
    as.numeric(as.POSIXct(c("2068-01-01", "1969-01-01"), tz = "UTC"))
  )
  expect_identical(res$valid, c(TRUE, TRUE))
})

test_that(".chr_to_dttm() parses very long fractional seconds (#440)", {
  given <- paste0("1970-01-01T00:00:00.5", strrep("0", 70), "Z")
  expect_equal(.chr_to_dttm(given)$result, 0.5)
})

test_that(".chr_to_dttm() rejects trailing text after a custom format (#440)", {
  expect_false(.chr_to_dttm("2024-01-02 nope", "%Y-%m-%d")$valid)
})

test_that(".chr_are_dttmish() returns NULL for unsupported formats (#443)", {
  expect_null(.chr_are_dttmish("2024-001", "%Y-%j"))
})

# chr -> dur -------------------------------------------------------------------

test_that(".chr_to_dur() parses very long digit runs (#440)", {
  given <- paste0("PT", strrep("0", 70), "5S")
  expect_equal(.chr_to_dur(given)$result[[6]], 5)
})

test_that(".chr_to_dur() parses RFC 3339 durations (#440)", {
  res <- .chr_to_dur(c("P1Y2M3DT4H5M6S", "bad"))
  expect_identical(res$valid, c(TRUE, FALSE))
  expect_identical(
    vapply(res$result, function(part) part[[1]], double(1)),
    c(1, 2, 3, 4, 5, 6)
  )
})

# chr -> fct -------------------------------------------------------------------

test_that(".chr_to_fct() infers sorted levels (#noissue)", {
  res <- .chr_to_fct(c("b", "a", "b", NA))
  expect_identical(res[["result"]], factor(c("b", "a", "b", NA)))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE, TRUE))
})

test_that(".chr_to_fct() marks values missing from levels as not valid (#noissue)", {
  res <- .chr_to_fct(c("a", "z"), levels = c("a", "b"))
  expect_identical(res[["result"]], factor(c("a", NA), levels = c("a", "b")))
  expect_identical(res[["valid"]], c(TRUE, FALSE))
})

test_that(".chr_to_fct() respects ordered (#noissue)", {
  res <- .chr_to_fct(c("a", "b"), levels = c("b", "a"), ordered = TRUE)
  expect_identical(
    res[["result"]],
    factor(c("a", "b"), levels = c("b", "a"), ordered = TRUE)
  )
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".chr_are_fctish() returns all TRUE when levels is NULL (#226, #237)", {
  expect_identical(
    .chr_are_fctish(c("a", "b", NA)),
    c(TRUE, TRUE, TRUE)
  )
})

test_that(".chr_are_fctish() checks membership in levels (#226, #237)", {
  expect_identical(
    .chr_are_fctish(c("a", "b", "c"), levels = c("a", "b")),
    c(TRUE, TRUE, FALSE)
  )
})

test_that(".chr_are_fctish() treats NA as fctish regardless of levels (#226, #237)", {
  expect_identical(
    .chr_are_fctish(NA_character_, levels = c("a", "b")),
    TRUE
  )
})

test_that(".chr_are_fctish() treats to_na values as fctish (#226, #237)", {
  expect_identical(
    .chr_are_fctish(c("a", "z"), levels = c("a", "b"), to_na = "z"),
    c(TRUE, TRUE)
  )
})

# chr -> fn --------------------------------------------------------------------

test_that(".chr_to_fn() works for dot-prefixed function names (#noissue)", {
  expect_identical(.chr_to_fn(".libPaths"), .libPaths)
})

test_that(".chr_are_fnish() returns TRUE for a dot-prefixed identifier (#noissue)", {
  expect_identical(.chr_are_fnish(".foo"), TRUE)
})

# chr -> int -------------------------------------------------------------------

test_that(".chr_to_int() converts integer strings (#219, #237)", {
  res <- .chr_to_int(c("1", "2", "-3", "0"))
  expect_identical(res[["result"]], c(1L, 2L, -3L, 0L))
  expect_false(any(res[["non_number"]]))
  expect_false(any(res[["bad_precision"]]))
})

test_that(".chr_to_int() converts whole-number double strings (#219, #237)", {
  res <- .chr_to_int(c("1.0", "2.00", "-3.0"))
  expect_identical(res[["result"]], c(1L, 2L, -3L))
})

test_that(".chr_to_int() passes NA through (#219, #237)", {
  res <- .chr_to_int(NA_character_)
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["non_number"]], FALSE)
  expect_identical(res[["bad_precision"]], FALSE)
})

test_that(".chr_to_int() marks fractional strings as bad_precision (#219, #237)", {
  res <- .chr_to_int(c("1.5", "2.9"))
  expect_identical(res[["result"]], c(NA_integer_, NA_integer_))
  expect_identical(res[["bad_precision"]], c(TRUE, TRUE))
  expect_false(any(res[["non_number"]]))
})

test_that(".chr_to_int() marks non-number strings as non_number (#219, #237)", {
  res <- .chr_to_int(c("a", "", "NaN"))
  expect_identical(res[["result"]], c(NA_integer_, NA_integer_, NA_integer_))
  expect_identical(res[["non_number"]], c(TRUE, TRUE, TRUE))
})

test_that(".chr_to_int() marks Inf strings as bad_precision (#219, #237)", {
  res <- .chr_to_int(c("Inf", "-Inf"))
  expect_identical(res[["result"]], c(NA_integer_, NA_integer_))
  expect_identical(res[["bad_precision"]], c(TRUE, TRUE))
})

test_that(".chr_are_intish() flags non-integer strings (#noissue)", {
  expect_identical(
    .chr_are_intish(c("1", "-2", "1.0", "1.5", "a", NA)),
    c(TRUE, TRUE, TRUE, FALSE, FALSE, TRUE)
  )
})

# chr -> lgl -------------------------------------------------------------------

test_that(".chr_to_lgl() converts TRUE/T strings to TRUE (#218, #237)", {
  res <- .chr_to_lgl(c("TRUE", "true", "T", "t"))
  expect_identical(res[["result"]], c(TRUE, TRUE, TRUE, TRUE))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE, TRUE))
})

test_that(".chr_to_lgl() converts FALSE/F strings to FALSE (#218, #237)", {
  res <- .chr_to_lgl(c("FALSE", "false", "F", "f"))
  expect_identical(res[["result"]], c(FALSE, FALSE, FALSE, FALSE))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE, TRUE))
})

test_that(".chr_to_lgl() passes NA through as valid (#218, #237)", {
  res <- .chr_to_lgl(NA_character_)
  expect_identical(res[["result"]], NA)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".chr_to_lgl() converts numeric strings (#218, #237)", {
  res <- .chr_to_lgl(c("0", "1", "-1", "1.5"))
  expect_identical(res[["result"]], c(FALSE, TRUE, TRUE, TRUE))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE, TRUE))
})

test_that(".chr_to_lgl() marks invalid strings as not valid (#218, #237)", {
  res <- .chr_to_lgl(c("a", "", "NaN"))
  expect_identical(res[["result"]], c(NA, NA, NA))
  expect_identical(res[["valid"]], c(FALSE, FALSE, FALSE))
})

test_that(".chr_are_lglish() flags strings that can't be logical (#noissue)", {
  expect_identical(
    .chr_are_lglish(c("TRUE", "f", "1", "a", NA)),
    c(TRUE, TRUE, TRUE, FALSE, TRUE)
  )
})

# chr -> time ------------------------------------------------------------------

test_that(".chr_to_time() parses RFC 3339 times (#440)", {
  expect_identical(
    .chr_to_time(c("01:00:00Z", "bad")),
    list(result = c(3600, NA), valid = c(TRUE, FALSE))
  )
})

# cpx -> dbl -------------------------------------------------------------------

test_that(".cpx_to_dbl() extracts real part when Im is zero (#226, #237)", {
  res <- .cpx_to_dbl(c(1 + 0i, -2 + 0i))
  expect_identical(res[["result"]], c(1.0, -2.0))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".cpx_to_dbl() passes NA complex through as NA_real; valid TRUE (#226, #237)", {
  res <- .cpx_to_dbl(NA_complex_)
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".cpx_to_dbl() returns real part and valid FALSE for non-zero Im (#226, #237)", {
  res <- .cpx_to_dbl(1 + 2i)
  expect_identical(res[["result"]], 1.0)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".cpx_are_dblish() flags non-zero imaginary parts (#noissue)", {
  expect_identical(
    .cpx_are_dblish(c(1 + 0i, 1 + 1i, NA)),
    c(TRUE, FALSE, TRUE)
  )
})

# cpx -> int -------------------------------------------------------------------

test_that(".cpx_to_int() converts whole-number complex with Im 0 (#226, #237)", {
  res <- .cpx_to_int(c(1 + 0i, -3 + 0i))
  expect_identical(res[["result"]], c(1L, -3L))
  expect_false(any(res[["non_number"]]))
  expect_false(any(res[["bad_precision"]]))
})

test_that(".cpx_to_int() passes NA complex through; flags FALSE (#226, #237)", {
  res <- .cpx_to_int(NA_complex_)
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["non_number"]], FALSE)
  expect_identical(res[["bad_precision"]], FALSE)
})

test_that(".cpx_to_int() marks non-zero Im as non_number (#226, #237)", {
  res <- .cpx_to_int(1 + 2i)
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["non_number"]], TRUE)
})

test_that(".cpx_to_int() marks fractional real part as bad_precision (#226, #237)", {
  res <- .cpx_to_int(1.5 + 0i)
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["bad_precision"]], TRUE)
})

test_that(".cpx_are_intish() flags fractional or imaginary values (#noissue)", {
  expect_identical(
    .cpx_are_intish(c(1 + 0i, 1.5 + 0i, 1 + 1i, NA)),
    c(TRUE, FALSE, FALSE, TRUE)
  )
})

# dbl -> chr -------------------------------------------------------------------

test_that(".dbl_to_chr() converts doubles to character (#noissue)", {
  res <- .dbl_to_chr(c(1.5, -3.14, NA_real_))
  expect_identical(res[["result"]], c("1.5", "-3.14", NA_character_))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".dbl_are_chrish() returns all TRUE (#noissue)", {
  expect_identical(.dbl_are_chrish(c(1.5, NA_real_, Inf)), rep(TRUE, 3))
})

# dbl -> int -------------------------------------------------------------------

test_that(".dbl_to_int() converts integer-valued doubles (#217, #237)", {
  res <- .dbl_to_int(c(1.0, 2.0, -3.0, 0.0))
  expect_identical(res[["result"]], c(1L, 2L, -3L, 0L))
  expect_false(any(res[["bad_precision"]]))
})

test_that(".dbl_to_int() passes NA and NaN through as not bad_precision (#217, #237)", {
  res_na <- .dbl_to_int(NA_real_)
  res_nan <- .dbl_to_int(NaN)
  expect_identical(res_na[["result"]], NA_integer_)
  expect_identical(res_na[["bad_precision"]], FALSE)
  expect_identical(res_nan[["result"]], NA_integer_)
  expect_identical(res_nan[["bad_precision"]], FALSE)
})

test_that(".dbl_to_int() marks fractional doubles as bad_precision (#217, #237)", {
  res <- .dbl_to_int(c(1.5, 2.9))
  expect_identical(res[["result"]], c(NA_integer_, NA_integer_))
  expect_identical(res[["bad_precision"]], c(TRUE, TRUE))
})

test_that(".dbl_to_int() marks Inf and out-of-range values as bad_precision (#217, #237)", {
  res_inf <- .dbl_to_int(c(Inf, -Inf))
  res_range <- .dbl_to_int(2147483648)
  expect_identical(res_inf[["bad_precision"]], c(TRUE, TRUE))
  expect_identical(res_range[["bad_precision"]], TRUE)
})

test_that(".dbl_are_intish() flags fractional and out-of-range doubles (#noissue)", {
  expect_identical(
    .dbl_are_intish(c(1, 1.5, NA, 2^31)),
    c(TRUE, FALSE, TRUE, FALSE)
  )
})

# dbl -> lgl -------------------------------------------------------------------

test_that(".dbl_to_lgl() converts 0 to FALSE with valid TRUE (#226, #237)", {
  res <- .dbl_to_lgl(0.0)
  expect_identical(res[["result"]], FALSE)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".dbl_to_lgl() converts non-zero to TRUE with valid TRUE (#226, #237)", {
  res <- .dbl_to_lgl(c(1.0, -1.0, 1.5))
  expect_identical(res[["result"]], c(TRUE, TRUE, TRUE))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".dbl_to_lgl() passes NA and NaN through; valid always TRUE (#226, #237)", {
  res_na <- .dbl_to_lgl(NA_real_)
  res_nan <- .dbl_to_lgl(NaN)
  expect_identical(res_na[["result"]], NA)
  expect_identical(res_na[["valid"]], TRUE)
  expect_identical(res_nan[["result"]], NA)
  expect_identical(res_nan[["valid"]], TRUE)
})

test_that(".dbl_to_lgl() handles integer input; valid always TRUE (#226, #237)", {
  res_zero <- .dbl_to_lgl(0L)
  res_one <- .dbl_to_lgl(1L)
  res_na <- .dbl_to_lgl(NA_integer_)
  expect_identical(res_zero[["result"]], FALSE)
  expect_identical(res_one[["result"]], TRUE)
  expect_identical(res_na[["result"]], NA)
  expect_true(all(res_zero[["valid"]]))
  expect_true(all(res_one[["valid"]]))
  expect_true(all(res_na[["valid"]]))
})

test_that(".dbl_are_lglish() returns all TRUE (#218, #237)", {
  expect_identical(.dbl_are_lglish(c(0.0, 1.0, NA_real_, NaN)), rep(TRUE, 4))
})

# fct -> chr -------------------------------------------------------------------

test_that(".fct_to_chr() handles a malformed factor code gracefully (#noissue)", {
  # A factor with a code that exceeds the number of levels is malformed.
  bad_fct <- structure(3L, levels = c("a", "b"), class = "factor")
  res <- .fct_to_chr(bad_fct)
  expect_identical(res[["result"]], NA_character_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".fct_are_chrish() returns TRUE for valid and NA codes (#noissue)", {
  expect_identical(
    .fct_are_chrish(factor(c("a", "b", NA))),
    c(TRUE, TRUE, TRUE)
  )
})

test_that(".fct_are_chrish() returns FALSE for out-of-range factor codes (#noissue)", {
  bad_fct <- structure(c(1L, 3L), levels = c("a", "b"), class = "factor")
  expect_identical(.fct_are_chrish(bad_fct), c(TRUE, FALSE))
})

# fct -> dbl -------------------------------------------------------------------

test_that(".fct_to_dbl() converts numeric factor levels to doubles (#226, #237)", {
  res <- .fct_to_dbl(factor(c("1.5", "2.0", "3.14")))
  expect_identical(res[["result"]], c(1.5, 2.0, 3.14))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".fct_to_dbl() passes NA factor element through; valid TRUE (#226, #237)", {
  res <- .fct_to_dbl(factor(c("1.0", NA)))
  expect_identical(res[["result"]], c(1.0, NA_real_))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".fct_to_dbl() marks non-numeric levels as not valid (#226, #237)", {
  res <- .fct_to_dbl(factor(c("a", "1.0")))
  expect_identical(res[["result"]], c(NA_real_, 1.0))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".fct_are_dblish() flags levels that aren't numbers (#noissue)", {
  expect_identical(
    .fct_are_dblish(factor(c("1.5", "a", NA))),
    c(TRUE, FALSE, TRUE)
  )
})

# fct -> fct -------------------------------------------------------------------

test_that(".fct_are_fctish() returns all TRUE when levels is NULL (#226, #237)", {
  expect_identical(
    .fct_are_fctish(factor(c("a", "b"))),
    c(TRUE, TRUE)
  )
})

test_that(".fct_are_fctish() checks factor level membership in target levels (#226, #237)", {
  f <- factor(c("a", "b", "c"))
  expect_identical(
    .fct_are_fctish(f, levels = c("a", "b")),
    c(TRUE, TRUE, FALSE)
  )
})

test_that(".fct_are_fctish() treats NA as fctish regardless of levels (#226, #237)", {
  f <- factor(c("a", NA))
  expect_identical(
    .fct_are_fctish(f, levels = c("a", "b")),
    c(TRUE, TRUE)
  )
})

test_that(".fct_are_fctish() treats to_na values as fctish (#noissue)", {
  f <- factor(c("a", "z", NA))
  expect_identical(
    .fct_are_fctish(f, levels = c("a", "b"), to_na = "z"),
    c(TRUE, TRUE, TRUE)
  )
})

# fct -> int -------------------------------------------------------------------

test_that(".fct_to_int() converts whole-number factor levels to integers (#226, #237)", {
  res <- .fct_to_int(factor(c("1", "2", "-3")))
  expect_identical(res[["result"]], c(1L, 2L, -3L))
  expect_false(any(res[["non_number"]]))
  expect_false(any(res[["bad_precision"]]))
})

test_that(".fct_to_int() passes NA factor element through; flags FALSE (#226, #237)", {
  res <- .fct_to_int(factor(c("1", NA)))
  expect_identical(res[["result"]], c(1L, NA_integer_))
  expect_identical(res[["non_number"]], c(FALSE, FALSE))
  expect_identical(res[["bad_precision"]], c(FALSE, FALSE))
})

test_that(".fct_to_int() marks non-integer levels correctly (#226, #237)", {
  res <- .fct_to_int(factor(c("a", "1.5")))
  expect_identical(res[["result"]], c(NA_integer_, NA_integer_))
  expect_identical(res[["non_number"]], c(TRUE, FALSE))
  expect_identical(res[["bad_precision"]], c(FALSE, TRUE))
})

test_that(".fct_are_intish() flags levels that aren't whole numbers (#noissue)", {
  expect_identical(
    .fct_are_intish(factor(c("1", "1.5", "a", NA))),
    c(TRUE, FALSE, FALSE, TRUE)
  )
})

# fct -> lgl -------------------------------------------------------------------

test_that(".fct_to_lgl() converts TRUE/FALSE levels (#226, #237)", {
  res <- .fct_to_lgl(factor(c("TRUE", "FALSE", "T", "F")))
  expect_identical(res[["result"]], c(TRUE, FALSE, TRUE, FALSE))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE, TRUE))
})

test_that(".fct_to_lgl() passes NA factor element through; valid TRUE (#226, #237)", {
  res <- .fct_to_lgl(factor(c("TRUE", NA)))
  expect_identical(res[["result"]], c(TRUE, NA))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".fct_to_lgl() marks non-logical levels as not valid (#226, #237)", {
  res <- .fct_to_lgl(factor(c("a", "TRUE")))
  expect_identical(res[["result"]], c(NA, TRUE))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".fct_to_lgl() converts numeric levels with trailing whitespace (#noissue)", {
  res <- .fct_to_lgl(factor(c("1 ", "0 ")))
  expect_identical(res[["result"]], c(TRUE, FALSE))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".fct_are_lglish() flags levels that aren't logical (#noissue)", {
  expect_identical(
    .fct_are_lglish(factor(c("TRUE", "f", "a", NA))),
    c(TRUE, TRUE, FALSE, TRUE)
  )
})

# int -> chr -------------------------------------------------------------------

test_that(".int_to_chr() converts integers to character (#noissue)", {
  res <- .int_to_chr(c(1L, -3L, NA_integer_))
  expect_identical(res[["result"]], c("1", "-3", NA_character_))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".int_are_chrish() returns all TRUE (#noissue)", {
  expect_identical(.int_are_chrish(c(1L, NA_integer_, 0L)), rep(TRUE, 3))
})

# int -> dbl -------------------------------------------------------------------

test_that(".int_to_dbl() converts integers to doubles; valid always TRUE (#226, #237)", {
  res <- .int_to_dbl(c(1L, 2L, -3L, 0L))
  expect_identical(res[["result"]], c(1.0, 2.0, -3.0, 0.0))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE, TRUE))
})

test_that(".int_to_dbl() passes NA through; valid TRUE (#226, #237)", {
  res <- .int_to_dbl(NA_integer_)
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".int_are_dblish() returns all TRUE (#226, #237)", {
  expect_identical(.int_are_dblish(c(1L, NA_integer_, 0L)), rep(TRUE, 3))
})

# int -> fct -------------------------------------------------------------------

test_that(".int_to_fct() marks integers not matching any level as not valid (#noissue)", {
  res <- .int_to_fct(5L, c("1", "2"), FALSE)
  expect_true(is.na(res[["result"]]))
  expect_identical(res[["valid"]], FALSE)
})

# lgl -> chr -------------------------------------------------------------------

test_that(".lgl_to_chr() converts logicals to character (#noissue)", {
  res <- .lgl_to_chr(c(TRUE, FALSE, NA))
  expect_identical(res[["result"]], c("TRUE", "FALSE", NA_character_))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lgl_are_chrish() returns all TRUE (#noissue)", {
  expect_identical(.lgl_are_chrish(c(TRUE, FALSE, NA)), rep(TRUE, 3))
})

# lgl -> dbl -------------------------------------------------------------------

test_that(".lgl_to_dbl() converts TRUE to 1.0; valid TRUE (#226, #237)", {
  res <- .lgl_to_dbl(TRUE)
  expect_identical(res[["result"]], 1.0)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lgl_to_dbl() converts FALSE to 0.0; valid TRUE (#226, #237)", {
  res <- .lgl_to_dbl(FALSE)
  expect_identical(res[["result"]], 0.0)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lgl_to_dbl() passes NA through; valid TRUE (#226, #237)", {
  res <- .lgl_to_dbl(NA)
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lgl_are_dblish() returns all TRUE (#226, #237)", {
  expect_identical(.lgl_are_dblish(c(TRUE, FALSE, NA)), rep(TRUE, 3))
})

# lgl -> int -------------------------------------------------------------------

test_that(".lgl_to_int() converts TRUE to 1L; valid TRUE (#226, #237)", {
  res <- .lgl_to_int(TRUE)
  expect_identical(res[["result"]], 1L)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lgl_to_int() converts FALSE to 0L; valid TRUE (#226, #237)", {
  res <- .lgl_to_int(FALSE)
  expect_identical(res[["result"]], 0L)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lgl_to_int() passes NA through; valid TRUE (#226, #237)", {
  res <- .lgl_to_int(NA)
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lgl_are_intish() returns all TRUE (#237)", {
  expect_identical(.lgl_are_intish(c(TRUE, FALSE, NA)), rep(TRUE, 3))
})

# lst -> chr -------------------------------------------------------------------

test_that(".lst_to_chr() passes character scalars through; valid TRUE (#226, #237)", {
  res <- .lst_to_chr(list("a", "b", "c"))
  expect_identical(res[["result"]], c("a", "b", "c"))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_chr() passes NA_character_ through; valid TRUE (#226, #237)", {
  res <- .lst_to_chr(list(NA_character_))
  expect_identical(res[["result"]], NA_character_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_chr() converts non-character atomic scalars to strings (#226, #237, #239)", {
  res <- .lst_to_chr(list(1.0, 1L, TRUE))
  expect_identical(res[["result"]], c("1", "1", "TRUE"))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_chr() converts factor elements via their level labels (#226, #237, #239)", {
  res <- .lst_to_chr(list(factor("a")))
  expect_identical(res[["result"]], "a")
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_chr() unpacks a one-element list with a character vector (#237)", {
  res <- .lst_to_chr(list(c("a", "b")))
  expect_identical(res[["result"]], c("a", "b"))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_chr() marks non-character single-element vectors as not valid (#226, #237)", {
  res <- .lst_to_chr(list(c(1L, 2L, 3L)))
  expect_identical(res[["result"]], NA_character_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_chr() marks non-scalar elements in multi-element lists as not valid (#226, #237)", {
  res <- .lst_to_chr(list(c("a", "b"), "c"))
  expect_identical(res[["result"]], c(NA_character_, "c"))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".lst_to_chr() unwraps singly-nested lists (#239)", {
  res <- .lst_to_chr(list(list("a"), "b"))
  expect_identical(res[["result"]], c("a", "b"))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_chr() marks multiply-nested lists as not valid (#239)", {
  res <- .lst_to_chr(list(list("a", "b"), "c"))
  expect_identical(res[["result"]], c(NA_character_, "c"))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".lst_to_chr() marks raw scalar elements as not valid (#noissue)", {
  res <- .lst_to_chr(list(as.raw(1)))
  expect_identical(res[["result"]], NA_character_)
  expect_identical(res[["valid"]], FALSE)
})

# lst -> dbl -------------------------------------------------------------------

test_that(".lst_to_dbl() converts a flat list of numeric/lgl/int scalars (#226, #237)", {
  res <- .lst_to_dbl(list(1.0, 2L, TRUE))
  expect_identical(res[["result"]], c(1.0, 2.0, 1.0))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_dbl() converts numeric character strings (#226, #237)", {
  res <- .lst_to_dbl(list("1.5", "Inf", "-3.14"))
  expect_identical(res[["result"]], c(1.5, Inf, -3.14))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_dbl() marks non-parseable character strings as not valid (#226, #237)", {
  res <- .lst_to_dbl(list("a"))
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_dbl() converts complex with Im == 0 (#226, #237)", {
  res <- .lst_to_dbl(list(1 + 0i, -2 + 0i))
  expect_identical(res[["result"]], c(1.0, -2.0))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_dbl() marks complex with Im != 0 as not valid (#226, #237)", {
  res <- .lst_to_dbl(list(1 + 2i))
  expect_identical(res[["result"]], 1.0)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_dbl() converts factor elements via their level strings (#226, #237)", {
  res <- .lst_to_dbl(list(factor("1.5"), factor("a")))
  expect_identical(res[["result"]], c(1.5, NA_real_))
  expect_identical(res[["valid"]], c(TRUE, FALSE))
})

test_that(".lst_to_dbl() passes NA through; valid TRUE (#226, #237)", {
  res <- .lst_to_dbl(list(NA_real_))
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_dbl() passes NA_character_ through; valid TRUE (#226, #237)", {
  res <- .lst_to_dbl(list(NA_character_))
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_dbl() unpacks a one-element list with a double vector (#237)", {
  res <- .lst_to_dbl(list(c(1.0, 2.0)))
  expect_identical(res[["result"]], c(1.0, 2.0))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_dbl() unpacks a one-element list with an integer vector (#237)", {
  res <- .lst_to_dbl(list(1:3))
  expect_identical(res[["result"]], c(1.0, 2.0, 3.0))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_dbl() unpacks a one-element list with a character vector (#237)", {
  res <- .lst_to_dbl(list(c("1.5", "2.5")))
  expect_identical(res[["result"]], c(1.5, 2.5))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_dbl() marks non-convertible single-element as not valid (#237)", {
  res <- .lst_to_dbl(list(list(1.0, 2.0)))
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_dbl() unwraps singly-nested lists (#239)", {
  res <- .lst_to_dbl(list(list(1.0), 1.0))
  expect_identical(res[["result"]], rep(1.0, 2))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_dbl() marks multiply-nested lists as not valid (#239)", {
  res <- .lst_to_dbl(list(list(c(1.0, 2.0)), 1.0))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".lst_to_dbl() marks non-scalar elements in multi-element lists as not valid (#226, #237)", {
  res <- .lst_to_dbl(list(c(1.0, 2.0), 3.0))
  expect_identical(res[["result"]], c(NA_real_, 3.0))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".lst_to_dbl() unpacks a one-element list with a logical vector (#noissue)", {
  res <- .lst_to_dbl(list(c(TRUE, FALSE, NA)))
  expect_identical(res[["result"]], c(1.0, 0.0, NA_real_))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_dbl() unpacks a one-element list with a complex vector (#noissue)", {
  res <- .lst_to_dbl(list(c(1 + 0i, -2 + 0i)))
  expect_identical(res[["result"]], c(1.0, -2.0))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_dbl() unpacks a one-element list with a factor vector (#noissue)", {
  res <- .lst_to_dbl(list(factor(c("1.5", "a"))))
  expect_identical(res[["result"]], c(1.5, NA_real_))
  expect_identical(res[["valid"]], c(TRUE, FALSE))
})

test_that(".lst_to_dbl() passes NA factor element through; valid TRUE (#noissue)", {
  res <- .lst_to_dbl(list(factor(NA_character_)))
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_dbl() passes NA complex through; valid TRUE (#noissue)", {
  res <- .lst_to_dbl(list(NA_complex_))
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_dbl() marks non-atomic scalar elements as not valid (#noissue)", {
  res <- .lst_to_dbl(list(as.raw(1)))
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_dbl() marks NaN strings as not valid (#noissue)", {
  res <- .lst_to_dbl(list("NaN"))
  expect_identical(res[["result"]], NA_real_)
  expect_identical(res[["valid"]], FALSE)
})

# lst -> fct -------------------------------------------------------------------

test_that(".lst_to_fct() passes character scalars through; valid TRUE (#226, #237)", {
  res <- .lst_to_fct(list("a", "b", "c"))
  expect_identical(res[["result"]], c("a", "b", "c"))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_fct() passes NA_character_ through; valid TRUE (#226, #237)", {
  res <- .lst_to_fct(list(NA_character_))
  expect_identical(res[["result"]], NA_character_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_fct() marks non-character scalars as not valid (#226, #237)", {
  res <- .lst_to_fct(list(1.0, 1L, TRUE))
  expect_identical(
    res[["result"]],
    c(NA_character_, NA_character_, NA_character_)
  )
  expect_identical(res[["valid"]], c(FALSE, FALSE, FALSE))
})

test_that(".lst_to_fct() marks factor elements as valid (#226, #237)", {
  res <- .lst_to_fct(list(factor("a")))
  expect_identical(res[["result"]], "a")
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_fct() treats NA factor element as NA_character_ and valid (#noissue)", {
  res <- .lst_to_fct(list(factor(NA_character_)))
  expect_identical(res[["result"]], NA_character_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_fct() unpacks a one-element list with a character vector (#237)", {
  res <- .lst_to_fct(list(c("a", "b")))
  expect_identical(res[["result"]], c("a", "b"))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_fct() unpacks a one-element list with a factor (#237)", {
  res <- .lst_to_fct(list(factor(c("x", "y", "z"))))
  expect_identical(res[["result"]], c("x", "y", "z"))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_fct() marks non-character/factor single-element vectors as not valid (#226, #237)", {
  res <- .lst_to_fct(list(c(1L, 2L, 3L)))
  expect_identical(res[["result"]], NA_character_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_fct() marks non-scalar elements in multi-element lists as not valid (#226, #237)", {
  res <- .lst_to_fct(list(c("a", "b"), "c"))
  expect_identical(res[["result"]], c(NA_character_, "c"))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".lst_to_fct() unwraps singly-nested lists (#239)", {
  res <- .lst_to_fct(list(list("a"), "b"))
  expect_identical(res[["result"]], c("a", "b"))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_fct() marks multiply-nested lists as not valid (#239)", {
  res <- .lst_to_fct(list(list("a", "b"), "c"))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

# lst -> int -------------------------------------------------------------------

test_that(".lst_to_int() converts a flat list of integer/logical scalars (#226, #237)", {
  res <- .lst_to_int(list(1L, FALSE, TRUE))
  expect_identical(res[["result"]], c(1L, 0L, 1L))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_int() converts whole-number doubles (#226, #237)", {
  res <- .lst_to_int(list(1.0, 2.0))
  expect_identical(res[["result"]], c(1L, 2L))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_int() converts integer-valued character strings (#226, #237)", {
  res <- .lst_to_int(list("1", "2", "3"))
  expect_identical(res[["result"]], c(1L, 2L, 3L))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_int() marks fractional character strings as not valid (#226, #237)", {
  res <- .lst_to_int(list("1.5"))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_int() marks non-number character strings as not valid (#226, #237)", {
  res <- .lst_to_int(list("a"))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_int() converts complex with Im == 0 and whole Re (#226, #237)", {
  res <- .lst_to_int(list(2 + 0i))
  expect_identical(res[["result"]], 2L)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_int() marks complex with Im != 0 as not valid (#226, #237)", {
  res <- .lst_to_int(list(1 + 2i))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_int() converts factor elements via their level strings (#226, #237)", {
  res <- .lst_to_int(list(factor("2"), factor("1.5")))
  expect_identical(res[["result"]], c(2L, NA_integer_))
  expect_identical(res[["valid"]], c(TRUE, FALSE))
})

test_that(".lst_to_int() passes NA through; valid TRUE (#226, #237)", {
  res <- .lst_to_int(list(NA_integer_))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_int() passes NA_character_ through; valid TRUE (#226, #237)", {
  res <- .lst_to_int(list(NA_character_))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_int() marks fractional doubles as not valid (#226, #237)", {
  res <- .lst_to_int(list(1.5))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_int() unpacks a one-element list with an integer vector (#237)", {
  res <- .lst_to_int(list(1:3))
  expect_identical(res[["result"]], c(1L, 2L, 3L))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_int() unpacks a one-element list with a character vector (#237)", {
  res <- .lst_to_int(list(c("1", "2", "3")))
  expect_identical(res[["result"]], c(1L, 2L, 3L))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_int() unpacks a one-element list with a double vector (#237)", {
  res <- .lst_to_int(list(c(1.0, 2.0)))
  expect_identical(res[["result"]], c(1L, 2L))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_int() marks non-convertible single-element as not valid (#226, #237)", {
  res <- .lst_to_int(list(list(1L, 2L)))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_int() unwraps singly-nested lists (#239)", {
  res <- .lst_to_int(list(list(1L), 1L))
  expect_identical(res[["result"]], rep(1L, 2))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_int() marks multiply-nested lists as not valid (#239)", {
  res <- .lst_to_int(list(list(c(1L, 2L)), 1L))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".lst_to_int() marks non-scalar elements in multi-element lists as not valid (#226, #237)", {
  res <- .lst_to_int(list(c(1L, 2L), 3L))
  expect_identical(res[["result"]], c(NA_integer_, 3L))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".lst_to_int() unpacks a one-element list with a logical vector (#noissue)", {
  res <- .lst_to_int(list(c(TRUE, FALSE, NA)))
  expect_identical(res[["result"]], c(1L, 0L, NA_integer_))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_int() unpacks a one-element list with a factor vector (#noissue)", {
  res <- .lst_to_int(list(factor(c("1", "a"))))
  expect_identical(res[["result"]], c(1L, NA_integer_))
  expect_identical(res[["valid"]], c(TRUE, FALSE))
})

test_that(".lst_to_int() unpacks a one-element list with a complex vector (#noissue)", {
  res <- .lst_to_int(list(c(2 + 0i, 1 + 1i)))
  expect_identical(res[["result"]], c(2L, NA_integer_))
  expect_identical(res[["valid"]], c(TRUE, FALSE))
})

test_that(".lst_to_int() unpacks one-element list with fractional-real complex vector (#noissue)", {
  res <- .lst_to_int(list(c(1.5 + 0i, 2 + 0i)))
  expect_identical(res[["result"]], c(NA_integer_, 2L))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".lst_to_int() unpacks one-element list with fractional double vector (#noissue)", {
  res <- .lst_to_int(list(c(1.0, 1.5)))
  expect_identical(res[["result"]], c(1L, NA_integer_))
  expect_identical(res[["valid"]], c(TRUE, FALSE))
})

test_that(".lst_to_int() passes NA factor element through; valid TRUE (#noissue)", {
  res <- .lst_to_int(list(factor(NA_character_)))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_int() passes NA complex through; valid TRUE (#noissue)", {
  res <- .lst_to_int(list(NA_complex_))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_int() marks fractional complex scalar as not valid (#noissue)", {
  res <- .lst_to_int(list(1.5 + 0i))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_int() marks non-atomic scalar elements as not valid (#noissue)", {
  res <- .lst_to_int(list(as.raw(1)))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_int() marks NaN strings as not valid (#noissue)", {
  res <- .lst_to_int(list("NaN"))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_int() marks Inf strings as not valid (#noissue)", {
  res <- .lst_to_int(list("Inf"))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_int() passes NA double through; valid TRUE (#noissue)", {
  res <- .lst_to_int(list(NA_real_))
  expect_identical(res[["result"]], NA_integer_)
  expect_identical(res[["valid"]], TRUE)
})

# lst -> lgl -------------------------------------------------------------------

test_that(".lst_to_lgl() converts a flat list of lgl/int/dbl scalars (#226, #237)", {
  res <- .lst_to_lgl(list(TRUE, 0L, 1.0))
  expect_identical(res[["result"]], c(TRUE, FALSE, TRUE))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_lgl() converts lgl-ish character strings (#226, #237)", {
  res <- .lst_to_lgl(list("TRUE", "FALSE", "T", "F", "1", "0"))
  expect_identical(res[["result"]], c(TRUE, FALSE, TRUE, FALSE, TRUE, FALSE))
  expect_identical(res[["valid"]], rep(TRUE, 6))
})

test_that(".lst_to_lgl() marks non-lgl character strings as not valid (#226, #237)", {
  res <- .lst_to_lgl(list("a"))
  expect_identical(res[["result"]], NA)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_lgl() converts factor elements via their level strings (#226, #237)", {
  res <- .lst_to_lgl(list(factor("TRUE"), factor("a")))
  expect_identical(res[["result"]], c(TRUE, NA))
  expect_identical(res[["valid"]], c(TRUE, FALSE))
})

test_that(".lst_to_lgl() passes NA through; valid TRUE (#226, #237)", {
  res <- .lst_to_lgl(list(NA))
  expect_identical(res[["result"]], NA)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_lgl() passes NA_character_ through; valid TRUE (#226, #237)", {
  res <- .lst_to_lgl(list(NA_character_))
  expect_identical(res[["result"]], NA)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_lgl() unpacks a one-element list with a logical vector (#237)", {
  res <- .lst_to_lgl(list(c(TRUE, FALSE)))
  expect_identical(res[["result"]], c(TRUE, FALSE))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_lgl() unpacks a one-element list with a character vector (#237)", {
  res <- .lst_to_lgl(list(c("TRUE", "FALSE", "1")))
  expect_identical(res[["result"]], c(TRUE, FALSE, TRUE))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_lgl() marks non-convertible single-element as not valid (#226, #237)", {
  res <- .lst_to_lgl(list(c(1 + 2i, 3 + 4i)))
  expect_identical(res[["result"]], NA)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_lgl() unwraps singly-nested lists (#239)", {
  res <- .lst_to_lgl(list(list(TRUE), TRUE))
  expect_identical(res[["result"]], rep(TRUE, 2))
  expect_identical(res[["valid"]], c(TRUE, TRUE))
})

test_that(".lst_to_lgl() marks multiply-nested lists as not valid (#239)", {
  res <- .lst_to_lgl(list(list(c(TRUE, FALSE)), TRUE))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".lst_to_lgl() marks non-scalar elements in multi-element lists as not valid (#226, #237)", {
  res <- .lst_to_lgl(list(c(TRUE, FALSE), TRUE))
  expect_identical(res[["result"]], c(NA, TRUE))
  expect_identical(res[["valid"]], c(FALSE, TRUE))
})

test_that(".lst_to_lgl() unpacks a one-element list with an integer vector (#noissue)", {
  res <- .lst_to_lgl(list(c(0L, 1L, NA_integer_)))
  expect_identical(res[["result"]], c(FALSE, TRUE, NA))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_lgl() unpacks a one-element list with a double vector (#noissue)", {
  res <- .lst_to_lgl(list(c(0.0, 1.5, NA_real_)))
  expect_identical(res[["result"]], c(FALSE, TRUE, NA))
  expect_identical(res[["valid"]], c(TRUE, TRUE, TRUE))
})

test_that(".lst_to_lgl() unpacks a one-element list with a factor vector (#noissue)", {
  res <- .lst_to_lgl(list(factor(c("TRUE", "a", NA))))
  expect_identical(res[["result"]], c(TRUE, NA, NA))
  expect_identical(res[["valid"]], c(TRUE, FALSE, TRUE))
})

test_that(".lst_to_lgl() passes NA factor element through; valid TRUE (#noissue)", {
  res <- .lst_to_lgl(list(factor(NA_character_)))
  expect_identical(res[["result"]], NA)
  expect_identical(res[["valid"]], TRUE)
})

test_that(".lst_to_lgl() marks non-atomic scalar elements as not valid (#noissue)", {
  res <- .lst_to_lgl(list(as.raw(1)))
  expect_identical(res[["result"]], NA)
  expect_identical(res[["valid"]], FALSE)
})

test_that(".lst_to_lgl() marks NaN numeric strings as not valid (#noissue)", {
  res <- .lst_to_lgl(list("NaN"))
  expect_identical(res[["result"]], NA)
  expect_identical(res[["valid"]], FALSE)
})

# stbl_to ----------------------------------------------------------------------

# error context
test_that(".stbl_to() uses x_arg and call when supplied (#369, #377)", {
  .stbl_to("a", logical(), x_arg = "my_arg", call = quote(my_fn())) |>
    expect_pkg_error_snapshot("stbl", "incompatible_values", "logical")
})

test_that(".stbl_to() uses to_arg when supplied (#371, #377)", {
  .stbl_to("a", logical(), x_arg = "my_arg", to_arg = "my_to") |>
    expect_pkg_error_snapshot("stbl", "incompatible_values", "logical")
})

test_that(".stbl_to() doesn't derive a to_arg when it is NULL (#371, #377)", {
  .stbl_to("a", logical(), x_arg = "my_arg") |>
    expect_pkg_error_snapshot("stbl", "incompatible_values", "logical")
})

# passthrough: same type returns x unchanged
test_that(".stbl_to() returns lgl unchanged when to is lgl", {
  expect_identical(.stbl_to(c(TRUE, FALSE, NA), TRUE), c(TRUE, FALSE, NA))
})

test_that(".stbl_to() returns int unchanged when to is int", {
  expect_identical(.stbl_to(1L, 0L), 1L)
})

test_that(".stbl_to() returns chr unchanged when to is chr", {
  expect_identical(.stbl_to("a", ""), "a")
})

# NULL passes through
test_that(".stbl_to() passes NULL through for all target types", {
  expect_null(.stbl_to(NULL, TRUE))
  expect_null(.stbl_to(NULL, 1L))
  expect_null(.stbl_to(NULL, 1.0))
  expect_null(.stbl_to(NULL, ""))
})

# conversions
test_that(".stbl_to() converts int to lgl", {
  expect_identical(.stbl_to(c(0L, 1L, NA_integer_), TRUE), c(FALSE, TRUE, NA))
})

test_that(".stbl_to() converts dbl to lgl", {
  expect_identical(.stbl_to(c(0.0, 1.5, NA_real_), TRUE), c(FALSE, TRUE, NA))
})

test_that(".stbl_to() converts chr to lgl", {
  expect_identical(
    .stbl_to(c("TRUE", "FALSE", "T", "F"), TRUE),
    c(TRUE, FALSE, TRUE, FALSE)
  )
})

test_that(".stbl_to() errors on non-convertible chr to lgl (#369)", {
  expect_pkg_error_classes(
    .stbl_to("a", TRUE),
    "stbl",
    "incompatible_values",
    "logical"
  )
})

test_that(".stbl_to() converts factor to lgl", {
  expect_identical(.stbl_to(factor(c("TRUE", "FALSE")), TRUE), c(TRUE, FALSE))
})

test_that(".stbl_to() converts list to lgl", {
  expect_identical(.stbl_to(list(TRUE, 0L, 1.0), TRUE), c(TRUE, FALSE, TRUE))
})

test_that(".stbl_to() converts lgl to int", {
  expect_identical(.stbl_to(c(TRUE, FALSE, NA), 0L), c(1L, 0L, NA_integer_))
})

test_that(".stbl_to() converts whole-number dbl to int", {
  expect_identical(.stbl_to(c(1.0, 2.0), 0L), c(1L, 2L))
})

test_that(".stbl_to() errors on fractional dbl to int (#369)", {
  expect_pkg_error_classes(
    .stbl_to(1.5, 0L),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that(".stbl_to() converts chr integer strings to int", {
  expect_identical(.stbl_to(c("1", "2"), 0L), c(1L, 2L))
})

test_that(".stbl_to() converts factor integer levels to int", {
  expect_identical(.stbl_to(factor(c("1", "2")), 0L), c(1L, 2L))
})

test_that(".stbl_to() converts list to int", {
  expect_identical(.stbl_to(list(1L, TRUE), 0L), c(1L, 1L))
})

test_that(".stbl_to() converts cpx with Im == 0 to int", {
  expect_identical(.stbl_to(c(1 + 0i, -3 + 0i), 0L), c(1L, -3L))
})

test_that(".stbl_to() errors on cpx with Im != 0 to int (#369)", {
  expect_pkg_error_classes(
    .stbl_to(1 + 2i, 0L),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that(".stbl_to() errors on fractional cpx to int (#369)", {
  expect_pkg_error_classes(
    .stbl_to(1.5 + 0i, 0L),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that(".stbl_to() converts int to dbl", {
  expect_identical(.stbl_to(c(1L, 2L, NA_integer_), 0.0), c(1.0, 2.0, NA_real_))
})

test_that(".stbl_to() converts lgl to dbl", {
  expect_identical(.stbl_to(c(TRUE, FALSE, NA), 0.0), c(1.0, 0.0, NA_real_))
})

test_that(".stbl_to() converts chr numeric strings to dbl", {
  expect_identical(.stbl_to(c("1.5", "-3.14"), 0.0), c(1.5, -3.14))
})

test_that(".stbl_to() errors on non-numeric chr to dbl (#369)", {
  expect_pkg_error_classes(
    .stbl_to("a", 0.0),
    "stbl",
    "incompatible_values",
    "double"
  )
})

test_that(".stbl_to() converts factor numeric levels to dbl", {
  expect_identical(.stbl_to(factor(c("1.5", "2.0")), 0.0), c(1.5, 2.0))
})

test_that(".stbl_to() converts list to dbl", {
  expect_identical(.stbl_to(list(1.0, 2L), 0.0), c(1.0, 2.0))
})

test_that(".stbl_to() converts cpx with Im == 0 to dbl", {
  expect_identical(.stbl_to(c(1 + 0i, -2 + 0i), 0.0), c(1.0, -2.0))
})

test_that(".stbl_to() errors on cpx with Im != 0 to dbl (#369)", {
  expect_pkg_error_classes(
    .stbl_to(1 + 2i, 0.0),
    "stbl",
    "incompatible_values",
    "double"
  )
})

test_that(".stbl_to() converts int to chr", {
  expect_identical(
    .stbl_to(c(1L, -3L, NA_integer_), ""),
    c("1", "-3", NA_character_)
  )
})

test_that(".stbl_to() converts dbl to chr", {
  expect_identical(.stbl_to(c(1.5, NA_real_), ""), c("1.5", NA_character_))
})

test_that(".stbl_to() converts lgl to chr", {
  expect_identical(
    .stbl_to(c(TRUE, FALSE, NA), ""),
    c("TRUE", "FALSE", NA_character_)
  )
})

test_that(".stbl_to() converts factor to chr", {
  expect_identical(.stbl_to(factor(c("a", "b")), ""), c("a", "b"))
})

# delegation to the R-level to()
test_that(".stbl_to() converts to list via R-level to() (#366)", {
  expect_identical(.stbl_to(1:3, list()), as.list(1:3))
})

test_that(".stbl_to() converts chr to Date via R-level to() (#366)", {
  expect_identical(
    .stbl_to("2024-01-01", as.Date("2024-01-01")),
    as.Date("2024-01-01")
  )
})

test_that(".stbl_to() converts chr to POSIXct via R-level to() (#366)", {
  expect_identical(
    .stbl_to("2024-01-01T12:00:00Z", as.POSIXct("2024-01-01", tz = "UTC")),
    as.POSIXct("2024-01-01 12:00:00", tz = "UTC")
  )
})

test_that(".stbl_to() falls back to vctrs for unknown targets (#367)", {
  proto <- as.difftime(1, units = "days")
  expect_identical(.stbl_to(proto, proto), proto)
})

test_that(".stbl_to() errors for unsupported target types (#367, #401)", {
  expect_pkg_error_classes(
    .stbl_to(1L, as.raw(1L)),
    "stbl",
    "coerce",
    "raw"
  )
})

test_that(".stbl_to() routes matrix targets through R-level to() (#366)", {
  result <- .stbl_to(1:4, matrix(0L, 2, 2))
  # vctrs recycles to size-4 rows; the point is that dims are preserved.
  expect_identical(dim(result), c(4L, 2L))
  expect_identical(result[, 1], 1:4)
})

test_that(".stbl_to() treats language-valued input as data (#366)", {
  given <- quote(a + b)
  result <- .stbl_to(given, list())
  expect_identical(result, to(given, list()))
})

# factor targets
test_that(".stbl_to() converts chr to fct, inferring levels", {
  out <- .stbl_to(c("b", "a", "b"), factor())
  expect_s3_class(out, "factor")
  expect_identical(as.character(out), c("b", "a", "b"))
  expect_identical(levels(out), c("a", "b"))
})

test_that(".stbl_to() converts chr to fct, respecting levels from `to`", {
  out <- .stbl_to(c("a", "b"), factor(NA_character_, levels = c("b", "a")))
  expect_identical(levels(out), c("b", "a"))
  expect_identical(as.character(out), c("a", "b"))
})

test_that(".stbl_to() errors on chr to fct when value not in levels (#369)", {
  expect_pkg_error_classes(
    .stbl_to("c", factor(NA_character_, levels = c("a", "b"))),
    "stbl",
    "fct_levels"
  )
})

test_that(".stbl_to() converts int to fct, respecting levels from `to`", {
  out <- .stbl_to(c(1L, 2L), factor(NA_character_, levels = c("2", "1")))
  expect_identical(levels(out), c("2", "1"))
})

test_that(".stbl_to() converts dbl to fct, inferring levels", {
  out <- .stbl_to(c(1.5, 2.5), factor())
  expect_s3_class(out, "factor")
  expect_identical(as.character(out), c("1.5", "2.5"))
})

test_that(".stbl_to() converts lgl to fct, inferring levels", {
  out <- .stbl_to(c(TRUE, FALSE), factor())
  expect_s3_class(out, "factor")
  expect_identical(as.character(out), c("TRUE", "FALSE"))
})

test_that(".stbl_to() converts fct to fct, respecting levels from `to`", {
  out <- .stbl_to(
    factor(c("a", "b")),
    factor(NA_character_, levels = c("b", "a"))
  )
  expect_identical(levels(out), c("b", "a"))
})

test_that(".stbl_to() converts lst to fct, inferring levels", {
  out <- .stbl_to(list("b", "a"), factor())
  expect_s3_class(out, "factor")
  expect_identical(as.character(out), c("b", "a"))
})

test_that(".stbl_to() produces an ordered factor when `to` is ordered", {
  out <- .stbl_to(c("a", "b"), ordered(NA_character_, levels = c("a", "b")))
  expect_s3_class(out, "ordered")
  expect_identical(levels(out), c("a", "b"))
})

test_that(".stbl_to() produces an unordered factor when `to` is unordered", {
  out <- .stbl_to(c("a", "b"), factor(NA_character_, levels = c("a", "b")))
  expect_false(is.ordered(out))
})

test_that(".stbl_to() passes NA through in fct conversion", {
  out <- .stbl_to(c("a", NA_character_), factor())
  expect_identical(is.na(out), c(FALSE, TRUE))
})

# unsupported source and target types
test_that(".stbl_to() errors on raw source -> lgl target (#369)", {
  expect_pkg_error_classes(
    .stbl_to(as.raw(1), TRUE),
    "stbl",
    "coerce",
    "logical"
  )
})

test_that(".stbl_to() errors on raw source -> int target (#369)", {
  expect_pkg_error_classes(
    .stbl_to(as.raw(1), 1L),
    "stbl",
    "coerce",
    "integer"
  )
})

test_that(".stbl_to() errors on raw source -> dbl target (#369)", {
  expect_pkg_error_classes(
    .stbl_to(as.raw(1), 1.0),
    "stbl",
    "coerce",
    "double"
  )
})

test_that(".stbl_to() matches to() for raw source -> chr target (#369)", {
  expect_identical(.stbl_to(as.raw(1), ""), to(as.raw(1), character()))
})

test_that(".stbl_to() matches to() for cpx source -> fct target (#369)", {
  expect_identical(.stbl_to(1 + 0i, factor()), to(1 + 0i, factor()))
})

test_that(".stbl_to() errors on raw target (#367, #401)", {
  expect_pkg_error_classes(
    .stbl_to(1L, as.raw(0)),
    "stbl",
    "coerce",
    "raw"
  )
})

# args (#447)
test_that(".stbl_to() treats NULL and empty args like no args (#447)", {
  expect_identical(.stbl_to("a", "", args = NULL), "a")
  expect_identical(.stbl_to("a", "", args = list()), "a")
  expect_identical(.stbl_to(1L, TRUE, args = list()), TRUE)
})

test_that(".stbl_to() converts a quosured function to its name (#447)", {
  fn <- mean
  expect_identical(
    .stbl_to(
      rlang::quo(fn),
      "",
      args = list(coerce_function = TRUE)
    ),
    "fn"
  )
  expect_identical(
    .stbl_to(
      rlang::quo(base::mean),
      "",
      args = list(coerce_function = TRUE)
    ),
    "base::mean"
  )
})

test_that(".stbl_to() converts non-function quosures like to_chr() (#451)", {
  value <- "hello"
  expect_identical(
    .stbl_to(rlang::quo(value), "", args = list(coerce_function = TRUE)),
    "hello"
  )
  expect_identical(
    .stbl_to(
      list(rlang::quo(value), rlang::quo(mean)),
      "",
      args = list(coerce_function = TRUE)
    ),
    c("hello", "base::mean")
  )
})

test_that(".stbl_to() rejects a bare function with coerce_function = TRUE (#447)", {
  .stbl_to(mean, "", args = list(coerce_function = TRUE)) |>
    expect_pkg_error_snapshot("stbl", "coerce", "character")
  .stbl_to(sum, "", args = list(coerce_function = TRUE)) |>
    expect_pkg_error_classes("stbl", "coerce", "character")
})

test_that(".stbl_to() rejects a bare function with coerce_function = FALSE (#447)", {
  .stbl_to(mean, "", args = list(coerce_function = FALSE)) |>
    expect_pkg_error_classes("stbl", "bad_function")
})

test_that(".stbl_to() rejects a bare function when args lack coerce_function (#447)", {
  .stbl_to(mean, "", args = list(allow_null = TRUE)) |>
    expect_pkg_error_classes("stbl", "bad_function")
})

test_that(".stbl_to() uses the character fast path with args (#447)", {
  expect_identical(.stbl_to(1L, "", args = list(coerce_function = TRUE)), "1")
})

test_that(".stbl_to() converts lists to character with known args (#447)", {
  expect_identical(
    .stbl_to(
      list("a", 1L),
      "",
      args = list(coerce_function = TRUE, allow_null = FALSE)
    ),
    c("a", "1")
  )
})

test_that(".stbl_to() converts functions inside lists when allowed (#447, #451)", {
  expect_identical(
    .stbl_to(list(mean), "", args = list(coerce_function = TRUE)),
    "base::mean"
  )
  expect_identical(
    .stbl_to(
      list(rlang::quo(mean)),
      "",
      args = list(coerce_function = TRUE)
    ),
    "base::mean"
  )
})

test_that(".stbl_to() handles lists without coercing functions (#447, #451)", {
  value <- "hello"
  expect_identical(.stbl_to(list(rlang::quo(value)), ""), "hello")
  expect_pkg_error_classes(
    .stbl_to(list(mean), "", args = list(coerce_function = FALSE)),
    "stbl",
    "incompatible_values",
    "character"
  )
})

test_that(".stbl_to() lets to() reject unknown args for lists (#447)", {
  expect_error(
    .stbl_to(list("a"), "", args = list(nope = 1)),
    class = "rlib_error_dots_nonempty"
  )
})

test_that(".stbl_to() passes NULL through to character when allowed (#447)", {
  expect_null(.stbl_to(NULL, "", args = list(coerce_function = TRUE)))
  expect_null(
    .stbl_to(NULL, "", args = list(allow_null = TRUE, coerce_function = TRUE))
  )
})

test_that(".stbl_to() forwards args to a factor target (#447)", {
  expect_identical(
    .stbl_to("a", factor(), args = list(levels = c("a", "b"))),
    factor("a", levels = c("a", "b"))
  )
  expect_identical(
    .stbl_to("a", factor(), args = list(ordered = TRUE)),
    factor("a", ordered = TRUE)
  )
})

test_that(".stbl_to() forwards args to numeric and logical targets (#447)", {
  expect_identical(.stbl_to(1L, TRUE, args = list(allow_null = FALSE)), TRUE)
  expect_identical(
    .stbl_to("1", 1L, args = list(coerce_character = TRUE)),
    1L
  )
})

test_that(".stbl_to() respects allow_null in args (#447)", {
  expect_null(.stbl_to(NULL, "", args = list(allow_null = TRUE)))
  expect_error(
    .stbl_to(NULL, "", args = list(allow_null = FALSE)),
    class = "stbl-error-bad_null"
  )
  expect_error(
    .stbl_to(NULL, 1L, args = list(allow_null = FALSE)),
    class = "stbl-error-bad_null"
  )
})

test_that(".stbl_to() requires args to be a named list (#447)", {
  expect_error(.stbl_to("a", "", args = 1), "NULL or a fully named list")
  expect_error(.stbl_to("a", "", args = list(TRUE)), "fully named")
})

test_that(".stbl_to() lets to() reject unknown args (#447)", {
  expect_error(.stbl_to(as.raw(1), "", args = list(nope = 1)))
  expect_error(.stbl_to("a", factor(), args = list(nope = 1)))
  expect_error(.stbl_to("a", TRUE, args = list(nope = 1)))
  expect_error(.stbl_to(1, 1L, args = list(nope = 1)))
})

test_that(".stbl_to() protects its evaluation bindings (#447)", {
  expect_error(.stbl_to("a", list(), args = list(to = function(...) "wrong")))
  for (name in c("x", ".to", "x_arg", "to_arg", "call", "x_class")) {
    expect_error(.stbl_to("a", "", args = setNames(list(1), name)), name)
  }
})

test_that(".stbl_to() forwards custom options without binding collisions (#447)", {
  methods <- get(".__S3MethodsTable__.", envir = asNamespace("stbl"))
  registerS3method(
    "to",
    "stbl_review_target",
    function(x, .to, ..., to) list(x = x, to = to, dots = list(...)),
    envir = asNamespace("stbl")
  )
  withr::defer(rm("to.stbl_review_target", envir = methods))
  fn <- function(...) "wrong"
  result <- .stbl_to(
    "a",
    structure(list(), class = "stbl_review_target"),
    args = list(to = fn, ..stbl_arg_0 = quote(a + b))
  )
  expect_identical(result$x, "a")
  expect_identical(result$to, fn)
  expect_identical(result$dots$..stbl_arg_0, quote(a + b))
})

test_that(".stbl_to() requires complete and unique argument names (#447)", {
  for (args in list(
    list(allow_null = TRUE, FALSE),
    setNames(list(TRUE), NA_character_),
    structure(list(TRUE, FALSE), names = c("allow_null", "allow_null"))
  )) {
    expect_error(.stbl_to("a", "", args = args))
    expect_error(.stbl_to(NULL, 1L, args = args))
    expect_error(.stbl_to("a", list(), args = args))
  }
})

test_that(".stbl_to() validates options before fast or NULL returns (#447)", {
  for (x in list("a", 1L, NULL)) {
    expect_error(.stbl_to(x, "", args = list(nope = 1)))
  }
  for (target in list(TRUE, 1L, 1, factor(), list())) {
    expect_error(.stbl_to(NULL, target, args = list(nope = 1)))
  }
  expect_identical(.stbl_to("a", "", args = list(coerce_function = TRUE)), "a")
  expect_null(.stbl_to(NULL, 1L, args = list(coerce_character = TRUE)))
})

test_that(".stbl_to() rejects numeric truthy function coercion (#447)", {
  for (flag in list(1L, 1, -1, 1 + 0i)) {
    expect_pkg_error_classes(
      .stbl_to(mean, "", args = list(coerce_function = flag)),
      "stbl",
      "coerce",
      "character"
    )
  }
  expect_pkg_error_classes(
    .stbl_to(mean, "", args = list(coerce_function = 0L)),
    "stbl",
    "bad_function"
  )
})

test_that(".stbl_to() agrees with to() across inputs, targets, and args (#447, #452)", {
  inputs <- list(
    null = NULL,
    lgl = c(TRUE, NA),
    int = c(1L, NA),
    dbl = c(1, 2.5),
    chr = c("a", "1"),
    chr_num = c("1", "2"),
    fct = factor(c("a", "b")),
    lst = list("a", "b"),
    lst_bad = list("a", 1:2),
    cpx = 1i,
    date = as.Date("2020-01-01"),
    mat = matrix(1:4, 2),
    fn_bare = mean,
    fn_quo = rlang::new_quosure(mean)
  )
  targets <- list(
    lgl = logical(),
    int = integer(),
    dbl = double(),
    chr = character(),
    fct = factor(),
    fct_levels = factor(levels = c("a", "b")),
    date = as.Date(character()),
    lst = list()
  )
  # Compare the value, or the class and message of the error.
  outcome <- function(expr) {
    tryCatch(
      list(value = expr),
      error = function(e) list(class = class(e), message = conditionMessage(e))
    )
  }

  expect_agreement <- function(x_name, to_name, args = NULL) {
    x <- inputs[[x_name]]
    target <- targets[[to_name]]
    expect_identical(
      outcome(.stbl_to(x, target, args, x_arg = "x", to_arg = NULL)),
      outcome(rlang::inject(
        to(x, target, x_arg = "x", to_arg = NULL, !!!args)
      )),
      info = paste("x:", x_name, "to:", to_name, "args:", deparse1(args))
    )
  }

  # Without args, C dispatches on the types of x and to.
  for (x_name in names(inputs)) {
    for (to_name in names(targets)) {
      expect_agreement(x_name, to_name)
    }
  }

  # With args, only a character target has a C fast path.
  for (x_name in names(inputs)) {
    expect_agreement(x_name, "chr", list(allow_null = FALSE))
    # The one known difference: C can't name a bare function (#447).
    if (x_name != "fn_bare") {
      expect_agreement(x_name, "chr", list(coerce_function = TRUE))
    }
  }
  expect_agreement("null", "chr", list(allow_null = TRUE))
  expect_agreement("fn_quo", "chr", list(coerce_function = FALSE))
  expect_agreement("chr", "chr", list())
  expect_agreement("chr", "chr", list(not_an_arg = 1))
  expect_agreement("null", "int", list(allow_null = FALSE))
})

# reconcile --------------------------------------------------------------------

test_that(".reconcile() returns the narrowest value and no mismatch (#414)", {
  expect_identical(.reconcile(list(1L, 1)), list(result = 1L, mismatch = NULL))
})

test_that(".reconcile() locates the first mismatch (#414)", {
  mismatch <- .reconcile(list(
    list(1, list(x = 1)),
    list(1, list(x = 2))
  ))$mismatch
  expect_identical(mismatch$at, c(2L, 1L))
  expect_identical(c(mismatch$i, mismatch$j), c(1L, 2L))
  expect_identical(mismatch$reason, 0L)
})

test_that(".reconcile() requires a non-empty list (#414)", {
  expect_error(.reconcile(list()), "non-empty|at least one")
  expect_error(.reconcile(1:3), "at least one")
})

# range checks -----------------------------------------------------------------

test_that(".check_min_dbl() returns NULL when all values pass (#220)", {
  expect_null(.check_min_dbl(c(1.0, 2.0, 3.0), 1.0))
  expect_null(.check_min_dbl(double(0), 0.0))
})

test_that(".check_min_dbl() returns failure indices for values below min (#220)", {
  expect_identical(.check_min_dbl(c(1.0, 2.0, 3.0), 2.0), 1L)
  expect_identical(.check_min_dbl(c(0.0, 1.0, 2.0, 3.0), 2.0), c(1L, 2L))
})

test_that(".check_min_dbl() treats NA as passing (#220)", {
  expect_null(.check_min_dbl(c(NA_real_, 2.0), 1.0))
  expect_identical(.check_min_dbl(c(NA_real_, 0.5), 1.0), 2L)
})

test_that(".check_min_dbl() handles integer input (#220)", {
  expect_null(.check_min_dbl(c(2L, 3L), 1.0))
  expect_identical(.check_min_dbl(c(1L, 2L, 3L), 2.0), 1L)
  expect_null(.check_min_dbl(c(NA_integer_, 2L), 1.0))
})

test_that(".check_max_dbl() returns NULL when all values pass (#220)", {
  expect_null(.check_max_dbl(c(1.0, 2.0, 3.0), 3.0))
  expect_null(.check_max_dbl(double(0), 0.0))
})

test_that(".check_max_dbl() returns failure indices for values above max (#220)", {
  expect_identical(.check_max_dbl(c(1.0, 2.0, 3.0), 2.0), 3L)
  expect_identical(.check_max_dbl(c(1.0, 2.0, 3.0, 4.0), 2.0), c(3L, 4L))
})

test_that(".check_max_dbl() treats NA as passing (#220)", {
  expect_null(.check_max_dbl(c(NA_real_, 1.0), 2.0))
  expect_identical(.check_max_dbl(c(NA_real_, 3.0), 2.0), 2L)
})

test_that(".check_max_dbl() handles integer input (#220)", {
  expect_null(.check_max_dbl(c(1L, 2L), 3.0))
  expect_identical(.check_max_dbl(c(1L, 2L, 3L), 2.0), 3L)
  expect_null(.check_max_dbl(c(NA_integer_, 1L), 2.0))
})

test_that(".check_min_dbl_exclusive() returns NULL when all values pass (#276)", {
  expect_null(.check_min_dbl_exclusive(c(1.0, 2.0, 3.0), 0.0))
  expect_null(.check_min_dbl_exclusive(double(0), 0.0))
})

test_that(".check_min_dbl_exclusive() fails on values equal to the boundary (#276)", {
  expect_identical(.check_min_dbl_exclusive(c(1.0, 2.0, 3.0), 1.0), 1L)
  expect_identical(.check_min_dbl_exclusive(c(0.0, 1.0, 2.0), 1.0), c(1L, 2L))
})

test_that(".check_min_dbl_exclusive() treats NA as passing (#276)", {
  expect_null(.check_min_dbl_exclusive(c(NA_real_, 2.0), 1.0))
  expect_identical(.check_min_dbl_exclusive(c(NA_real_, 1.0), 1.0), 2L)
})

test_that(".check_min_dbl_exclusive() handles integer input (#276)", {
  expect_null(.check_min_dbl_exclusive(c(2L, 3L), 1.0))
  expect_identical(.check_min_dbl_exclusive(c(1L, 2L, 3L), 1.0), 1L)
  expect_null(.check_min_dbl_exclusive(c(NA_integer_, 2L), 1.0))
})

test_that(".check_max_dbl_exclusive() returns NULL when all values pass (#276)", {
  expect_null(.check_max_dbl_exclusive(c(1.0, 2.0, 3.0), 4.0))
  expect_null(.check_max_dbl_exclusive(double(0), 0.0))
})

test_that(".check_max_dbl_exclusive() fails on values equal to the boundary (#276)", {
  expect_identical(.check_max_dbl_exclusive(c(1.0, 2.0, 3.0), 3.0), 3L)
  expect_identical(.check_max_dbl_exclusive(c(1.0, 2.0, 3.0), 2.0), c(2L, 3L))
})

test_that(".check_max_dbl_exclusive() treats NA as passing (#276)", {
  expect_null(.check_max_dbl_exclusive(c(NA_real_, 1.0), 2.0))
  expect_identical(.check_max_dbl_exclusive(c(NA_real_, 2.0), 2.0), 2L)
})

test_that(".check_max_dbl_exclusive() handles integer input (#276)", {
  expect_null(.check_max_dbl_exclusive(c(1L, 2L), 3.0))
  expect_identical(.check_max_dbl_exclusive(c(1L, 2L, 3L), 3.0), 3L)
  expect_null(.check_max_dbl_exclusive(c(NA_integer_, 1L), 2.0))
})

test_that(".check_range_dbl() matches the specific range checks (#440)", {
  given <- c(0, 1, 2, 3, NA)
  expect_identical(
    .check_range_dbl(given, 2, "low"),
    .check_min_dbl(given, 2)
  )
  expect_identical(
    .check_range_dbl(given, 2, "high"),
    .check_max_dbl(given, 2)
  )
  expect_identical(
    .check_range_dbl(given, 2, "low", exclusive = TRUE),
    .check_min_dbl_exclusive(given, 2)
  )
  expect_identical(
    .check_range_dbl(given, 2, "high", exclusive = TRUE),
    .check_max_dbl_exclusive(given, 2)
  )
})

test_that(".check_range_dbl() rejects a bad direction (#440)", {
  expect_error(.check_range_dbl(1, 1, "middle"), "must be")
  expect_error(.check_range_dbl(1, 1, c("low", "high")), "single string")
})
