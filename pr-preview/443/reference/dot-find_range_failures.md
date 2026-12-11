# Find out-of-range elements of a numeric-like vector

Date, POSIXct, and hms vectors are doubles (or integers) underneath, so
the C range checks used for doubles can be reused. This avoids S3 `Ops`
dispatch on every comparison. As in
[`.check_value_dbl()`](https://stbl.wrangle.zone/dev/reference/dot-check_value_dbl.md),
`NA` values and an `NA` bound never fail.

## Usage

``` r
.find_range_failures(
  x,
  bound,
  direction = c("low", "high"),
  exclusive = FALSE,
  call = caller_env()
)
```

## Arguments

- x:

  A numeric, [base::Date](https://rdrr.io/r/base/Dates.html),
  [base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html), or
  [`hms::hms()`](https://hms.tidyverse.org/reference/hms.html) vector.

- bound:

  A length-1 vector of the same class as `x`, or `NULL`. If `NULL`, the
  check is skipped.

- direction:

  `(character(1))` Either `"low"` (fail when `x < bound`) or `"high"`
  (fail when `x > bound`).

- exclusive:

  `(logical(1))` Does `bound` itself also fail?

- call:

  `(environment)` The execution environment to mention as the source of
  error messages.

## Value

An integer vector of failure locations, or `NULL` if there are no
failures or the check is skipped.
