test_that("stabilize() agrees with the stabilize_*() function for each target (#448)", {
  expect_identical(stabilize("1", integer()), stabilize_int("1"))
  expect_identical(stabilize("1.5", double()), stabilize_dbl("1.5"))
  expect_identical(stabilize("T", logical()), stabilize_lgl("T"))
  expect_identical(stabilize(1L, character()), stabilize_chr(1L))
  expect_identical(
    stabilize("a", factor(levels = c("a", "b"))),
    stabilize_fct("a", levels = c("a", "b"))
  )
  expect_identical(
    stabilize("2024-01-01", as.Date("2000-01-01")),
    stabilize_date("2024-01-01", tz = resolve_tz(as.Date("2000-01-01")))
  )
  expect_identical(
    stabilize("2024-01-01 01:02:03", as.POSIXct("2000-01-01", tz = "UTC")),
    stabilize_dttm("2024-01-01 01:02:03")
  )
  expect_identical(
    stabilize("13:02:00Z", hms::hms()),
    stabilize_time("13:02:00Z")
  )
  expect_identical(
    stabilize("P1D", lubridate::period()),
    stabilize_dur("P1D")
  )
})

test_that("stabilise() is a synonym of stabilize() (#448)", {
  expect_identical(stabilise("1", integer()), 1L)
})

test_that("stabilize() forwards target-specific arguments (#448)", {
  expect_pkg_error_classes(
    stabilize("1", integer(), min_value = 2),
    "stbl",
    "outside_range"
  )
  expect_pkg_error_classes(
    stabilize("abc", character(), max_characters = 2),
    "stbl",
    "n_characters",
    "too_many"
  )
  expect_pkg_error_classes(
    stabilize(c("a", "a"), character(), unique = TRUE),
    "stbl",
    "duplicate_elements"
  )
  expect_pkg_error_classes(
    stabilize(1:2, double(), max_size = 1),
    "stbl",
    "size_too_large"
  )
  expect_identical(
    stabilize("a", factor(levels = c("a", "b")), to_na = "a"),
    factor(NA_character_, levels = c("a", "b"))
  )
  expect_identical(
    stabilize(mean, character(), coerce_function = TRUE),
    "base::mean"
  )
})

test_that("stabilize() applies allow_null and allow_na (#448, #461)", {
  expect_null(stabilize(NULL, integer()))
  targets <- list(
    integer(),
    character(),
    list(),
    data.frame(),
    mean,
    raw(),
    NULL
  )
  for (target in targets) {
    expect_pkg_error_classes(
      stabilize(NULL, target, allow_null = FALSE),
      "stbl",
      "bad_null"
    )
  }
  for (target in list(integer(), vctrs::new_vctr(1L))) {
    expect_pkg_error_classes(
      stabilize(NA_integer_, target, allow_na = FALSE),
      "stbl",
      "bad_na"
    )
  }
  expect_pkg_error_classes(
    stabilize(list(a = NA), list(), allow_na = FALSE, .extra_named = TRUE),
    "stbl",
    "bad_na"
  )
  expect_pkg_error_classes(
    stabilize(list(a = NA), data.frame(), allow_na = FALSE, .extra_cols = TRUE),
    "stbl",
    "bad_na"
  )
})

test_that("stabilize() names both sides in conversion errors (#448)", {
  proto <- integer()
  expect_pkg_error_snapshot(
    stabilize("a", proto),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that("stabilize() reports invalid argument names (#448)", {
  expect_error(
    stabilize("1", integer(), bogus = 1),
    class = "rlib_error_dots_nonempty"
  )
  expect_error(
    stabilize(as.raw(1), raw(), bogus = 1),
    class = "rlib_error_dots_nonempty"
  )
  expect_error(
    stabilize(1L, NULL, bogus = 1),
    class = "rlib_error_dots_nonempty"
  )
})

test_that("stabilize() validates list and data frame targets (#448, #461)", {
  expect_identical(
    stabilize(list(a = "1"), list(), a = specify_int()),
    list(a = 1L)
  )
  expect_identical(
    stabilize(list(a = "1"), data.frame(), a = specify_int()),
    data.frame(a = 1L)
  )
  expect_pkg_error_classes(
    stabilize(list(a = 1), list(), .required = "b", .extra_named = TRUE),
    "stbl",
    "missing_element"
  )
})

test_that("stabilize() falls back to to() with generic checks (#448)", {
  expect_identical(stabilize("mean", mean), base::mean)
  expect_identical(stabilize(mean, mean, allow_na = FALSE), base::mean)
  expect_null(stabilize(NULL, mean))
  expect_identical(
    stabilize(1:4, matrix(integer(), 0, 1)),
    to(1:4, matrix(integer(), 0, 1))
  )
  expect_identical(
    stabilize(list(1L), vctrs::list_of(.ptype = integer())),
    to(list(1L), vctrs::list_of(.ptype = integer()))
  )
  expect_identical(
    stabilize(data.frame(a = 1), tibble::tibble(a = double())),
    tibble::tibble(a = 1)
  )
  expect_pkg_error_classes(
    stabilize(1:2, raw(0), max_size = 1),
    "stbl",
    "coerce",
    "raw"
  )
})

test_that("stabilize_*() functions accept to_arg (#448)", {
  fns <- list(
    stabilize_chr,
    stabilize_date,
    stabilize_dbl,
    stabilize_dttm,
    stabilize_dur,
    stabilize_fct,
    stabilize_int,
    stabilize_lgl,
    stabilize_time
  )
  for (fn in fns) {
    expect_true("to_arg" %in% rlang::fn_fmls_names(fn))
  }
  expect_pkg_error_snapshot(
    stabilize_int("a", to_arg = "target"),
    "stbl",
    "incompatible_values",
    "integer"
  )
  expect_pkg_error_snapshot(
    stabilize_chr(mean, to_arg = "target"),
    "stbl",
    "bad_function"
  )
})

test_that("stabilize() rejects NA list elements when allow_na = FALSE (#448, #461)", {
  expect_pkg_error_classes(
    stabilize(
      list("a", NA, "b"),
      list(),
      allow_na = FALSE,
      .extra_unnamed = TRUE
    ),
    "stbl",
    "bad_na"
  )
  expect_pkg_error_classes(
    stabilize(c("a", NA, "b"), list(), allow_na = FALSE, .extra_unnamed = TRUE),
    "stbl",
    "bad_na"
  )
})

test_that("stabilize_*_scalar() functions use to_arg (#448)", {
  fns <- list(
    stabilize_date_scalar,
    stabilize_dbl_scalar,
    stabilize_dttm_scalar,
    stabilize_dur_scalar,
    stabilize_int_scalar,
    stabilize_lgl_scalar,
    stabilize_time_scalar
  )
  for (fn in fns) {
    expect_error(fn("a", to_arg = "target"), "to match `target`")
  }
  expect_error(
    stabilize_fct_scalar("a", levels = "b", to_na = 1:2, to_arg = "target"),
    class = "stbl-error"
  )
  expect_error(
    stabilize_fct_scalar(mean, to_arg = "target"),
    "to match `target`"
  )
  expect_error(
    stabilize_chr_scalar(data.frame(a = 1), to_arg = "target"),
    "to match `target`"
  )
})

test_that("stabilize() passes ... to to() for other targets (#448)", {
  .S3method(
    "to",
    "stbl_test_dots",
    function(x, .to, ..., suffix = "", x_arg, to_arg, call, x_class) {
      rlang::check_dots_empty()
      paste0(x, suffix)
    }
  )
  target <- structure(list(), class = "stbl_test_dots")
  expect_identical(stabilize("a", target, suffix = "b"), "ab")
  env <- new.env()
  env$my_fn <- function() NULL
  expect_identical(stabilize("my_fn", mean, definition_env = env), env$my_fn)

  targets <- list(mean, raw(), matrix(integer(), 0, 1))
  for (target in targets) {
    expect_error(
      stabilize(NULL, target, bogus = 1),
      class = "rlib_error_dots_nonempty"
    )
  }
  expect_error(
    stabilize("mean", mean, bogus = 1),
    class = "rlib_error_dots_nonempty"
  )
})

test_that("stabilize() checks function targets with stabilize_arg() (#448)", {
  expect_no_warning(stabilize(mean, mean, allow_na = FALSE))
  expect_pkg_error_classes(
    stabilize("mean", mean, named = TRUE),
    "stbl",
    "bad_named"
  )
  expect_pkg_error_classes(
    stabilize(character(), mean, allow_null = FALSE),
    "stbl",
    "bad_null"
  )
  expect_pkg_error_snapshot(
    stabilize("mean", mean, max_size = 1),
    "stbl",
    "cant_check_size"
  )
  expect_pkg_error_snapshot(
    stabilize("mean", mean, unique = TRUE),
    "stbl",
    "cant_check_unique"
  )
})

test_that("stabilize() falls back to new to() methods without dots (#448)", {
  .S3method(
    "to",
    "stbl_test_class",
    function(x, .to, ..., x_arg, to_arg, call, x_class) {
      rlang::check_dots_empty()
      "converted"
    }
  )
  target <- structure(list(), class = "stbl_test_class")
  expect_identical(stabilize("a", target, max_size = 1), "converted")
})

test_that("stabilize() respects named, size, and unique arguments (#448)", {
  targets <- list(
    logical(),
    factor(),
    as.Date("2000-01-01"),
    hms::hms()
  )
  inputs <- list(
    c(TRUE, TRUE),
    c("a", "a"),
    rep("2024-01-01", 2),
    rep("13:02:00Z", 2)
  )
  for (i in seq_along(targets)) {
    expect_pkg_error_classes(
      stabilize(inputs[[i]], targets[[i]], unique = TRUE),
      "stbl",
      "duplicate_elements"
    )
  }
  expect_null(
    stabilize(
      NULL,
      NULL,
      allow_na = FALSE,
      named = TRUE,
      min_size = 1,
      max_size = 1,
      unique = TRUE
    )
  )
})

test_that("stabilize() checks names, size, and unique to stabilize_lst() (#448, #461)", {
  expect_identical(
    stabilize(list(a = 1), list(), named = TRUE, .extra_named = TRUE),
    list(a = 1)
  )
  expect_pkg_error_classes(
    stabilize(
      list(a = 1),
      list(),
      min_size = 2,
      named = TRUE,
      .extra_named = TRUE
    ),
    "stbl",
    "size_too_small"
  )
  expect_pkg_error_classes(
    stabilize(
      list(a = 1, b = 2),
      list(),
      max_size = 1,
      named = TRUE,
      .extra_named = TRUE
    ),
    "stbl",
    "size_too_large"
  )
  expect_pkg_error_classes(
    stabilize(
      list(a = 1, b = 1),
      list(),
      unique = TRUE,
      named = TRUE,
      .extra_named = TRUE
    ),
    "stbl",
    "duplicate_elements"
  )
  expect_identical(
    stabilize(list(a = 1), list(), .extra_named = TRUE, .max_size = 1),
    list(a = 1)
  )
})

test_that("stabilize() checks the names of list targets with named (#461)", {
  expect_identical(
    stabilize(list(a = 1), list(), named = TRUE, .extra_named = TRUE),
    list(a = 1)
  )
  expect_pkg_error_classes(
    stabilize(list(1, 2), list(), named = TRUE, .extra_unnamed = TRUE),
    "stbl",
    "bad_named"
  )
  expect_pkg_error_classes(
    stabilize(list(a = 1), list(), named = FALSE, .extra_named = TRUE),
    "stbl",
    "bad_named"
  )
  expect_pkg_error_classes(
    stabilize(
      list(a = 1, z = 2),
      list(),
      named = c("a", "b"),
      .extra_named = TRUE
    ),
    "stbl",
    "allowed_names"
  )
  expect_identical(
    stabilize(
      list(a = 1, b = 2),
      list(),
      named = c("a", "b"),
      .extra_named = TRUE
    ),
    list(a = 1, b = 2)
  )
})

test_that("stabilize() passes .extra_named and .extra_unnamed to stabilize_lst() (#461)", {
  expect_identical(
    stabilize(
      list(a = "1", b = 2),
      list(),
      .extra_named = stabilize_int_scalar
    ),
    list(a = 1L, b = 2L)
  )
  expect_identical(
    stabilize(list("1", 2), list(), .extra_unnamed = stabilize_int_scalar),
    list(1L, 2L)
  )
  expect_pkg_error_classes(
    stabilize(list(a = 1), list()),
    "stbl",
    "bad_extra_named"
  )
  expect_pkg_error_classes(
    stabilize(list(1), list()),
    "stbl",
    "bad_extra_unnamed"
  )
})

test_that("stabilize() passes named, size, and unique to stabilize_df() (#448)", {
  df <- data.frame(a = c(1, 1))
  expect_identical(
    stabilize(df, data.frame(), named = "a", .extra_cols = TRUE),
    df
  )
  expect_pkg_error_classes(
    stabilize(df, data.frame(), named = "b", .extra_cols = TRUE),
    "stbl",
    "allowed_names"
  )
  expect_pkg_error_classes(
    stabilize(df, data.frame(), min_size = 3, .extra_cols = TRUE),
    "stbl",
    "too_few_rows"
  )
  expect_pkg_error_classes(
    stabilize(df, data.frame(), max_size = 1, .extra_cols = TRUE),
    "stbl",
    "too_many_rows"
  )
  expect_pkg_error_classes(
    stabilize(df, data.frame(), unique = TRUE, .extra_cols = TRUE),
    "stbl",
    "duplicate_elements"
  )
  expect_identical(
    stabilize(df, data.frame(), .extra_cols = TRUE, .min_rows = 1),
    df
  )
})

test_that("stabilize() names both sides in list conversion errors (#459)", {
  proto <- list()
  expect_pkg_error_snapshot(
    stabilize(sum, proto, .coerce_function = TRUE),
    "stbl",
    "coerce",
    "list"
  )
  proto <- data.frame()
  expect_pkg_error_snapshot(
    stabilize(sum, proto),
    "stbl",
    "coerce",
    "data.frame"
  )
})

test_that("stabilize() converts named vectors to data frames (#462)", {
  chr <- c("a", "b")
  expect_identical(
    stabilize(chr, data.frame(), .extra_cols = TRUE),
    data.frame(chr = chr)
  )
  expect_pkg_error_classes(
    stabilize(c("a", "b"), data.frame(), .extra_cols = TRUE),
    "stbl",
    "coerce",
    "data.frame"
  )
})
