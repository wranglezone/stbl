# Abort because a data frame contains NA values

Matrix indices are confusing for data frames, so locations are reported
by column and row.

## Usage

``` r
.abort_na_df(failures, x_arg, call)
```

## Arguments

- failures:

  `(logical matrix)` The result of
  [`is.na()`](https://rdrr.io/r/base/NA.html) on a data frame.

- x_arg:

  (`character(1)`) The name of the object being stabilized to use in
  error messages. The automatic value will work in most cases, or pass
  it through from higher-level functions to make error messages clearer
  in unexported functions.

- call:

  `(environment)` The execution environment to mention as the source of
  error messages.

## Value

Does not return; always signals an error.
