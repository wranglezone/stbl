test_that("replace_stbl_error() replaces the message of a matching stbl error (#178, #430)", {
  result_fn <- function(x) {
    replace_stbl_error(
      to_chr(x),
      stbl_error_subclass = c("coerce", "character"),
      message = "Custom message."
    )
  }
  expect_pkg_error_snapshot(
    result_fn(data.frame()),
    "stbl",
    c("coerce", "character")
  )
})

test_that("replace_stbl_error() preserves the original call (#178, #430)", {
  my_fn <- function(x) {
    replace_stbl_error(
      to_chr(x),
      stbl_error_subclass = c("coerce", "character"),
      message = "Custom message."
    )
  }
  err <- rlang::catch_cnd(my_fn(data.frame()), "error")
  expect_equal(
    rlang::call_name(err$call),
    "my_fn"
  )
})

test_that("replace_stbl_error() preserves the original class hierarchy (#178, #430)", {
  my_fn <- function(x) {
    replace_stbl_error(
      to_chr(x),
      stbl_error_subclass = c("coerce", "character"),
      message = "Custom message."
    )
  }
  expect_pkg_error_classes(
    my_fn(data.frame()),
    "stbl",
    "coerce",
    "character"
  )
})

test_that("replace_stbl_error() prepends new_error_class and keeps stbl classes (#178, #430)", {
  my_fn <- function(x) {
    replace_stbl_error(
      to_chr(x),
      stbl_error_subclass = c("coerce", "character"),
      message = "Custom message.",
      new_error_class = compile_pkg_error_classes("mypkg", "bad_chr")
    )
  }
  err <- rlang::catch_cnd(my_fn(data.frame()), "error")
  expect_equal(class(err)[[1L]], "mypkg-error-bad_chr")
  expect_contains(
    class(err),
    compile_pkg_error_classes("stbl", "coerce", "character")
  )
})

test_that("replace_stbl_error() works with expect_pkg_error_classes() (#430)", {
  my_fn <- function(x) {
    replace_stbl_error(
      to_chr(x),
      stbl_error_subclass = c("coerce", "character"),
      message = "Custom message.",
      new_error_class = compile_pkg_error_classes("mypkg", "bad_chr")
    )
  }
  expect_pkg_error_classes(my_fn(data.frame()), "mypkg", "bad_chr")
})

test_that("replace_stbl_error() calls can be chained (#430)", {
  my_fn <- function(x) {
    to_chr(x) |>
      replace_stbl_error(
        message = "Inner.",
        stbl_error_subclass = c("coerce", "character"),
        new_error_class = "mypkg-error-inner"
      ) |>
      replace_stbl_error(
        message = "Outer.",
        stbl_error_subclass = "coerce",
        new_error_class = compile_pkg_error_classes("mypkg", "outer")
      )
  }
  expect_pkg_error_classes(my_fn(data.frame()), "mypkg", "outer")
})

test_that("replace_stbl_error() soft-deprecates subclass and additional_class (#430)", {
  withr::local_options(lifecycle_verbosity = "warning")
  my_fn <- function(x) {
    replace_stbl_error(
      to_chr(x),
      message = "Custom message.",
      subclass = c("coerce", "character"),
      additional_class = "mypkg-error-bad_chr"
    )
  }
  lifecycle::expect_deprecated(
    lifecycle::expect_deprecated(
      err <- rlang::catch_cnd(my_fn(data.frame()), "error"),
      "subclass"
    ),
    "additional_class"
  )
  expect_equal(class(err)[[1L]], "mypkg-error-bad_chr")
})

test_that("replace_stbl_error() returns value when no error is thrown (#178, #430)", {
  result <- replace_stbl_error(
    to_chr("hello"),
    stbl_error_subclass = c("coerce", "character"),
    message = "Custom message."
  )
  expect_equal(result, "hello")
})

test_that("replace_stbl_error() does not catch non-matching stbl errors (#178, #430)", {
  expect_pkg_error_classes(
    replace_stbl_error(
      stabilize_chr(NULL, allow_null = FALSE),
      stbl_error_subclass = c("coerce", "character"),
      message = "Custom message."
    ),
    "stbl",
    "bad_null"
  )
})

test_that("replace_stbl_error() catches any stbl error by default (#334)", {
  my_fn <- function(x) {
    replace_stbl_error(
      to_chr(x),
      message = "Custom message."
    )
  }
  expect_error(
    my_fn(data.frame()),
    "Custom message.",
    class = "stbl-error-coerce-character"
  )

  my_fn2 <- function(x) {
    replace_stbl_error(
      stabilize_chr(x, allow_null = FALSE),
      message = "Custom message."
    )
  }
  expect_error(
    my_fn2(NULL),
    "Custom message.",
    class = "stbl-error-bad_null"
  )
})

test_that("replace_stbl_error() catches broad subclass (#178, #430)", {
  my_fn <- function(x) {
    replace_stbl_error(
      to_chr(x),
      stbl_error_subclass = c("coerce"),
      message = "Custom convert message."
    )
  }
  err <- rlang::catch_cnd(my_fn(data.frame()), "error")
  expect_equal(conditionMessage(err), "Custom convert message.")
})

test_that("replace_stbl_error() formats message with cli markup (#178, #430)", {
  my_fn <- function(x) {
    replace_stbl_error(
      to_chr(x),
      stbl_error_subclass = c("coerce", "character"),
      message = "{.arg x} must be a character string."
    )
  }
  expect_snapshot(my_fn(data.frame()), error = TRUE)
})
