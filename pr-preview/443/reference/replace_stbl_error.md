# Replace a stbl error with a custom message

Catches a `stbl` error with the specified `stbl_error_subclass` and
replaces its message with a new one. Use this to provide more
context-specific error messages when calling `stbl` functions inside
your own functions. See the documentation of each `stabilize_*()` or
`to_*()` function for the types of errors it throws.

## Usage

``` r
replace_stbl_error(
  expr,
  message,
  stbl_error_subclass = character(),
  new_error_class = character(),
  message_env = caller_env(),
  subclass = lifecycle::deprecated(),
  additional_class = lifecycle::deprecated()
)
```

## Arguments

- expr:

  An expression to evaluate.

- message:

  (`character`) The replacement error message. Formatted with
  [`cli::cli_bullets()`](https://cli.r-lib.org/reference/cli_bullets.html).

- stbl_error_subclass:

  (`character`) The subclass(es) of the `stbl` error to ignore or
  replace. Combined with `"stbl-error"` to form the class name to
  intercept. For example, `c("coerce", "character")` catches errors of
  class `stbl-error-coerce-character`
  ([`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md)),
  `c("coerce")` catches any `stbl-error-coerce` error, and
  [`character()`](https://rdrr.io/r/base/character.html) (the default)
  catches any `stbl` error.

- new_error_class:

  (`character`) Class(es) for the replacement error, from most to least
  specific. When using this in a package, we recommend building these
  classes with
  [`compile_pkg_error_classes()`](https://stbl.wrangle.zone/dev/reference/compile_pkg_error_classes.md).
  The replacement error also keeps the `stbl` classes of the original
  error, so calls to `replace_stbl_error()` can be chained.

- message_env:

  (`environment`) The execution environment to use to evaluate variables
  in error messages.

- subclass:

  **\[deprecated\]** Use `stbl_error_subclass`.

- additional_class:

  **\[deprecated\]** Use `new_error_class`.

## Value

The result of `expr`, or an error with the replacement message if a
matching `{stbl}` error is thrown. The replacement error has the classes
in `new_error_class`, followed by any remaining `stbl` classes of the
original error, `<rlang_error>`, `<error>`, and `<condition>`.

## Examples

``` r
my_fn <- function(x) {
  x <- to_chr(x) |>
    replace_stbl_error(
      message = "{.arg x} must be a character vector of widgets",
      stbl_error_subclass = c("coerce", "character")
    )
}
try(my_fn(data.frame()))
#> Error in my_fn(data.frame()) : 
#>   `x` must be a character vector of widgets

# Specify a class to check for expected errors with
# expect_pkg_error_classes().
my_fn2 <- function(x) {
  x <- to_chr(x) |>
    replace_stbl_error(
      message = "{.arg x} must be a character vector of widgets",
      stbl_error_subclass = c("coerce", "character"),
      new_error_class = compile_pkg_error_classes("mypkg", "bad_widget")
    )
}
try(my_fn2(data.frame()))
#> Error in my_fn2(data.frame()) : 
#>   `x` must be a character vector of widgets

# Omit stbl_error_subclass to catch any stbl error
my_fn3 <- function(x) {
  x <- to_chr(x) |>
    replace_stbl_error(message = "{.arg x} must be a character vector of widgets")
}
try(my_fn3(data.frame()))
#> Error in my_fn3(data.frame()) : 
#>   `x` must be a character vector of widgets
```
