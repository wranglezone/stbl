test_that(".to_cls_scalar() works", {
  expect_equal(
    .to_cls_scalar(
      "1",
      is_rlang_cls_scalar = rlang::is_scalar_integer,
      to_cls_fn = as.integer
    ),
    1L
  )

  expect_equal(
    .to_cls_scalar(
      1L,
      is_rlang_cls_scalar = rlang::is_scalar_integer,
      to_cls_fn = as.integer
    ),
    1L
  )

  expect_pkg_error_classes(
    .to_cls_scalar(
      c("1", "2"),
      is_rlang_cls_scalar = rlang::is_scalar_integer,
      to_cls_fn = as.integer
    ),
    "stbl",
    "non_scalar"
  )
})

test_that(".stabilize_cls() calls to_cls_fn with to_cls_args", {
  to_fn <- function(x, ..., my_arg = "default") {
    if (my_arg != "success") {
      .stbl_abort("wrong arg", "fail")
    }
    as.integer(x)
  }

  expect_equal(
    .stabilize_cls(
      1:5,
      to_cls_fn = to_fn,
      to_cls_args = list(my_arg = "success")
    ),
    1:5
  )

  expect_pkg_error_classes(
    .stabilize_cls(1:5, to_cls_fn = to_fn),
    "stbl",
    "fail"
  )
})

test_that(".stabilize_cls() returns NULL if allowed (#353)", {
  to_fn <- function(x, ..., allow_null = TRUE) {
    if (is.null(x) && allow_null) {
      return(NULL)
    }
    as.integer(x)
  }
  expect_null(
    .stabilize_cls(
      NULL,
      to_cls_fn = to_fn,
      allow_null = TRUE
    )
  )
  expect_equal(
    .stabilize_cls(
      1:5,
      to_cls_fn = to_fn,
      allow_null = TRUE
    ),
    1:5
  )
})

test_that(".stabilize_cls() calls check_cls_value_fn", {
  check_fn <- function(x, ..., my_arg = "default") {
    if (my_arg != "success") {
      .stbl_abort("wrong arg", "fail")
    }
    if (any(x > 3)) {
      .stbl_abort("too high", "custom")
    }
    NULL
  }

  expect_equal(
    .stabilize_cls(1:3, to_cls_fn = as.integer, check_cls_value_fn = NULL),
    1:3
  )

  expect_pkg_error_classes(
    .stabilize_cls(
      1:5,
      to_cls_fn = as.integer,
      check_cls_value_fn = check_fn,
      check_cls_value_fn_args = list(my_arg = "success")
    ),
    "stbl",
    "custom"
  )

  expect_pkg_error_classes(
    .stabilize_cls(
      1:3,
      to_cls_fn = as.integer,
      check_cls_value_fn = check_fn
    ),
    "stbl",
    "fail"
  )
})

test_that(".stabilize_cls() calls stabilize_arg", {
  expect_equal(
    .stabilize_cls(1:5, to_cls_fn = as.integer, min_size = 5, max_size = 5),
    1:5
  )

  expect_pkg_error_classes(
    .stabilize_cls(1:5, to_cls_fn = as.integer, min_size = 6),
    "stbl",
    "size_too_small"
  )

  expect_pkg_error_classes(
    .stabilize_cls(1:5, to_cls_fn = as.integer, max_size = 4),
    "stbl",
    "size_too_large"
  )
})

test_that(".stabilize_cls_scalar() calls to_cls_scalar_fn with args", {
  to_fn_scalar <- function(x, ..., my_arg = "default") {
    if (my_arg != "success") {
      .stbl_abort("wrong arg", "fail")
    }
    if (length(x) > 1) {
      .stbl_abort("must be scalar", "non_scalar")
    }
    as.integer(x)
  }

  expect_equal(
    .stabilize_cls_scalar(
      "1",
      to_cls_scalar_fn = to_fn_scalar,
      to_cls_scalar_args = list(my_arg = "success")
    ),
    1L
  )

  expect_pkg_error_classes(
    .stabilize_cls_scalar("1", to_cls_scalar_fn = to_fn_scalar),
    "stbl",
    "fail"
  )
})

test_that(".stabilize_cls_scalar() calls check_cls_value_fn", {
  to_fn_scalar <- function(x, ...) as.integer(x)

  check_fn <- function(x, ..., my_arg = "default") {
    if (my_arg != "success") {
      .stbl_abort("wrong arg", "fail")
    }
    if (x > 3) {
      .stbl_abort("too high", "custom")
    }
    NULL
  }

  expect_equal(
    .stabilize_cls_scalar(
      "1",
      to_cls_scalar_fn = to_fn_scalar,
      check_cls_value_fn = NULL
    ),
    1L
  )

  expect_pkg_error_classes(
    .stabilize_cls_scalar(
      "5",
      to_cls_scalar_fn = to_fn_scalar,
      check_cls_value_fn = check_fn,
      check_cls_value_fn_args = list(my_arg = "success")
    ),
    "stbl",
    "custom"
  )

  expect_pkg_error_classes(
    .stabilize_cls_scalar(
      "1",
      to_cls_scalar_fn = to_fn_scalar,
      check_cls_value_fn = check_fn
    ),
    "stbl",
    "fail"
  )
})

test_that(".stabilize_cls_scalar() checks for NA and empty dots", {
  to_fn_scalar <- function(x, ...) as.integer(x)
  expect_pkg_error_classes(
    .stabilize_cls_scalar(
      NA_integer_,
      to_cls_scalar_fn = to_fn_scalar,
      allow_na = FALSE
    ),
    "stbl",
    "bad_na"
  )

  expect_error(
    .stabilize_cls_scalar(1L, to_cls_scalar_fn = to_fn_scalar, blah = "argh"),
    class = "rlib_error_dots_nonempty"
  )
})

test_that(".elements_are_cls_ish() works (#93)", {
  # A simple, non-S3 predicate function for testing.
  # The helper will call this function on scalar elements.
  # For our test, something is "ish" if it is an integer.
  are_test_ish <- function(x, ...) {
    is.integer(x)
  }

  expect_identical(
    .elements_are_cls_ish(list(1L, 2L), are_test_ish),
    c(TRUE, TRUE)
  )
  expect_identical(
    .elements_are_cls_ish(list(1L, "a", list(3L)), are_test_ish),
    c(TRUE, FALSE, TRUE)
  )
  expect_identical(
    .elements_are_cls_ish(list(1L, "a", list(2L, 3L)), are_test_ish),
    c(TRUE, FALSE, FALSE)
  )
})

test_that(".to_cls_from_fct() works (#23)", {
  to_fn <- function(x, ...) as.integer(x)

  # Happy path
  expect_equal(
    .to_cls_from_fct(
      x = factor(1:3),
      to_cls_fn = to_fn,
      to_cls_args = list(),
      to_class = "integer"
    ),
    1:3
  )

  # coerce_factor = FALSE
  expect_pkg_error_classes(
    .to_cls_from_fct(
      x = factor(1:3),
      to_cls_fn = to_fn,
      to_cls_args = list(),
      to_class = "integer",
      coerce_factor = FALSE
    ),
    "stbl",
    "coerce",
    "integer"
  )
})

test_that(".check_lst_failures() returns NULL when all elements are valid (#273)", {
  result <- .check_lst_failures(
    list(1, 2, 3),
    c(TRUE, TRUE, TRUE),
    to = character(),
    x_class = "list",
    x_arg = "x",
    call = rlang::current_env()
  )
  expect_null(result)
})

test_that(".check_lst_failures() errors when any element is invalid (#273, #310, #332)", {
  cnd <- rlang::catch_cnd(
    .check_lst_failures(
      list(1, "bad"),
      c(TRUE, FALSE),
      to = character(),
      x_class = "list",
      x_arg = "x",
      call = rlang::current_env()
    )
  )
  expect_pkg_error_classes(cnd, "stbl", "incompatible_values", "character")
  expect_identical(cnd$values, list("bad"))
})

test_that(".to_num_from_complex() works (#23, #310)", {
  # Happy path
  expect_equal(
    .to_num_from_complex(
      x = as.complex(1:3),
      convert_fn = as.integer,
      to_type_obj = integer()
    ),
    1:3
  )

  # Failure path
  expect_pkg_error_classes(
    .to_num_from_complex(
      x = c(1 + 1i, 2),
      convert_fn = as.integer,
      to_type_obj = integer()
    ),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that(".is_empty_list() identifies empty unclassed lists (#392)", {
  expect_true(.is_empty_list(list()))
  expect_false(.is_empty_list(list(1)))
  expect_false(.is_empty_list(NULL))
  expect_false(.is_empty_list(character()))
  expect_false(.is_empty_list(data.frame()))
  expect_false(.is_empty_list(structure(list(), class = "my_class")))
})

test_that(".are_datetime_ish_default() handles non-vectors, lists, and NAs (#439)", {
  expect_false(.are_datetime_ish_default(mean, are_date_ish))
  expect_false(.are_datetime_ish_default(list("a"), are_date_ish, depth = 2))
  expect_identical(
    .are_datetime_ish_default(list("2024-01-01", "a"), are_date_ish),
    c(TRUE, FALSE)
  )
  expect_identical(
    .are_datetime_ish_default(c(NA, TRUE), are_date_ish),
    c(TRUE, FALSE)
  )
})
