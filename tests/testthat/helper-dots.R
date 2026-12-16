expect_dots_not_empty_errors <- function(fn, xs) {
  # `xs` is a list of first arguments to try. Iterating by index keeps `NULL`
  # and classed elements (Date, factor, hms, ...) intact.
  # When `xs` is missing, `fn` takes no positional input (e.g., `specify_*()`).
  if (missing(xs)) {
    expect_error(fn(typo_arg = TRUE), class = "rlib_error_dots_nonempty")
    expect_error(fn(TRUE), class = "rlib_error_dots_nonempty")
    return(invisible())
  }
  stopifnot(is.list(xs))
  for (i in seq_along(xs)) {
    x <- xs[[i]]
    expect_error(fn(x, typo_arg = TRUE), class = "rlib_error_dots_nonempty")
    expect_error(fn(x, TRUE), class = "rlib_error_dots_nonempty")
  }
}

expect_unused_dots_errors <- function(fn, xs) {
  # A symbol, not a constant: byte-compiled callers (this loop, once
  # JIT-compiled after a few calls) pass constants in `...` as plain values
  # rather than promises, and rlang can't detect that those were never used.
  typo <- TRUE
  for (x in xs) {
    expect_error(fn(x, typo_arg = typo), class = "rlib_error_dots_unused")
  }
}
