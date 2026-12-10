# Check that values are within numeric-like bounds

Finds the elements of `x` that fall outside any of the supplied bounds
and, if there are any, aborts with an `outside_range` error that
describes every failing bound. Date, POSIXct, and hms vectors are
compared as doubles through
[`.find_range_failures()`](https://stbl.wrangle.zone/dev/reference/dot-find_range_failures.md).
Callers are responsible for converting the bounds to the class of `x`
first.

## Usage

``` r
.check_range(
  x,
  min_value = NULL,
  max_value = NULL,
  exclusive_min_value = NULL,
  exclusive_max_value = NULL,
  format_value = identity,
  x_arg = caller_arg(x),
  call = caller_env()
)
```

## Arguments

- x:

  A numeric, [base::Date](https://rdrr.io/r/base/Dates.html),
  [base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html), or
  [`hms::hms()`](https://hms.tidyverse.org/reference/hms.html) vector.

- min_value, max_value:

  Length-1 inclusive bounds of the same class as `x`, or `NULL` to skip
  that bound.

- exclusive_min_value, exclusive_max_value:

  Length-1 exclusive bounds of the same class as `x`, or `NULL` to skip
  that bound.

- format_value:

  `(function)` Converts a vector of the class of `x` to the
  representation shown in error messages (for example,
  [`base::as.character()`](https://rdrr.io/r/base/character.html)). The
  default shows values as they are.

- x_arg:

  (`character(1)`) The name of the object being stabilized to use in
  error messages. The automatic value will work in most cases, or pass
  it through from higher-level functions to make error messages clearer
  in unexported functions.

- call:

  `(environment)` The execution environment to mention as the source of
  error messages.

## Value

`NULL`, invisibly, if `x` is within every bound.
