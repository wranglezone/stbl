test_that(".stbl_abort() throws the expected error (#95)", {
  expect_pkg_error_snapshot(
    .stbl_abort("A message.", "a_subclass"),
    "stbl",
    "a_subclass"
  )
})

test_that(".stbl_warn() throws the expected warning (#213)", {
  expect_pkg_warning_classes(
    .stbl_warn("A message.", "a_subclass"),
    "stbl",
    "a_subclass"
  )
  expect_snapshot(
    .stbl_warn("A message.", "a_subclass")
  )
})

test_that(".stbl_inform() throws the expected message (#213)", {
  expect_pkg_message_classes(
    .stbl_inform("A message.", "a_subclass"),
    "stbl",
    "a_subclass"
  )
  expect_snapshot(
    .stbl_inform("A message.", "a_subclass")
  )
})

test_that(".stop_cant_convert() throws the expected error (#95, #377)", {
  expect_pkg_error_snapshot(
    .stop_cant_convert("character", "integer", "my_arg", rlang::current_env()),
    "stbl",
    "coerce",
    "integer"
  )
})

test_that(".stop_cant_convert() uses additional_msg when provided (#95, #377)", {
  expect_snapshot(
    .stop_cant_convert(
      "character",
      "integer",
      "my_arg",
      rlang::current_env(),
      additional_msg = c(x = "An extra message.")
    ),
    error = TRUE
  )
})

test_that(".stop_must() throws the expected error (#95)", {
  expect_pkg_error_snapshot(
    .stop_must("must be a foo.", "my_arg", rlang::current_env()),
    "stbl",
    "must"
  )
})

test_that(".stop_must() handles subclasses (#95)", {
  expect_pkg_error_snapshot(
    .stop_must(
      "must be a foo.",
      "my_arg",
      rlang::current_env(),
      subclass = "my_custom_class"
    ),
    "stbl",
    "my_custom_class"
  )
})

test_that(".stop_must() uses additional_msg when provided (#95)", {
  expect_snapshot(
    .stop_must(
      "must be a foo.",
      "my_arg",
      rlang::current_env(),
      additional_msg = c("*" = "Some details.")
    ),
    error = TRUE
  )
})

test_that(".define_main_msg() works (#95)", {
  expect_equal(
    .define_main_msg("my_arg", "must be a foo."),
    "{.arg my_arg} must be a foo."
  )
})

test_that(".stop_null() throws the expected error (#95)", {
  expect_pkg_error_snapshot(
    .stop_null("my_arg", rlang::current_env()),
    "stbl",
    "bad_null"
  )
})

test_that(".stop_null() passes dots (#95)", {
  expect_pkg_error_classes(
    .stop_null("my_arg", rlang::current_env(), .internal = TRUE),
    "stbl",
    "bad_null"
  )
  # The snapshot for this can change based on where/when it runs, so don't worry
  # about the messaging.
})

test_that(".stop_incompatible() throws the expected error (#95, #310, #332, #377)", {
  expect_pkg_error_snapshot(
    .stop_incompatible(
      c("a", "b", "c", "d"),
      "character",
      integer(),
      c(FALSE, TRUE, FALSE, TRUE),
      "some reason",
      "my_arg",
      rlang::current_env()
    ),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that(".stop_incompatible() passes dots (#95, #310, #332, #377)", {
  expect_pkg_error_snapshot(
    .stop_incompatible(
      c("a", "b", "c", "d"),
      "character",
      integer(),
      c(FALSE, TRUE, FALSE, TRUE),
      "some reason",
      "my_arg",
      rlang::current_env(),
      .internal = TRUE
    ),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that(".stop_incompatible() attaches failure values (#332)", {
  cnd <- rlang::catch_cnd(
    .stop_incompatible(
      c("a", "b", "c", "d"),
      "character",
      integer(),
      c(FALSE, TRUE, FALSE, TRUE),
      "some reason",
      "my_arg",
      rlang::current_env()
    )
  )
  expect_identical(cnd$locations, c(2L, 4L))
  expect_identical(cnd$values, c("b", "d"))
})

test_that(".replace_non_stbl_error() rethrows only non-stbl errors (#448)", {
  replace <- function(expr) {
    .replace_non_stbl_error(
      expr,
      .stbl_abort,
      message = "New message.",
      subclass = "replaced",
      call = rlang::current_env()
    )
  }
  expect_identical(replace(1), 1)
  err <- rlang::catch_cnd(replace(stop("Original.")), "error")
  expect_s3_class(err, "stbl-error-replaced")
  expect_identical(conditionMessage(err$parent), "Original.")
  expect_pkg_error_classes(
    replace(.stbl_abort("Kept.", "original")),
    "stbl",
    "original"
  )
})

test_that(".stop_cant_convert() names the target when to_arg is supplied (#377)", {
  expect_pkg_error_snapshot(
    .stop_cant_convert(
      "character",
      "integer",
      "my_arg",
      rlang::current_env(),
      to_arg = "my_to"
    ),
    "stbl",
    "coerce",
    "integer"
  )
})

test_that(".stop_incompatible() names the target when to_arg is supplied (#377)", {
  expect_pkg_error_snapshot(
    .stop_incompatible(
      c("a", "b"),
      "character",
      integer(),
      c(FALSE, TRUE),
      "some reason",
      "my_arg",
      rlang::current_env(),
      to_arg = "my_to"
    ),
    "stbl",
    "incompatible_values",
    "integer"
  )
})

test_that(".check_to_arg() returns NULL or a string, and errors otherwise (#377)", {
  expect_null(.check_to_arg(NULL))
  expect_identical(.check_to_arg("my_to"), "my_to")
  expect_pkg_error_classes(.check_to_arg(1:2), "stbl", "non_scalar")
})
