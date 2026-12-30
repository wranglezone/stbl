# Replace errors from outside stbl with a stbl error

Errors that are already stbl errors are left as they are.

## Usage

``` r
.replace_non_stbl_error(expr, .abort, ...)
```

## Arguments

- expr:

  An expression to evaluate.

- .abort:

  (`function`) The function that signals the replacement error, such as
  [`.stbl_abort()`](https://stbl.wrangle.zone/dev/reference/dot-stbl_abort.md)
  or a wrapper around it. It must accept `parent`.

- ...:

  Arguments passed to `.abort`. These are only evaluated if `expr`
  fails.

## Value

The value of `expr`, or an error with the original error as its parent.
