# Check if an object can be safely converted to time-of-day

`are_time_ish()` is a vectorized predicate function that checks whether
each element of its input can be safely converted to an
[`hms::hms()`](https://hms.tidyverse.org/reference/hms.html) time-of-day
vector.

`is_time_ish()` is a scalar predicate function that checks if all
elements of its input can be safely converted to an
[`hms::hms()`](https://hms.tidyverse.org/reference/hms.html) vector.

These functions don't require the hms package, because they don't
construct the result.

## Usage

``` r
are_time_ish(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  depth = 1
)

is_time_ish(x, ...)

# S3 method for class 'character'
are_time_ish(x, ...)

# S3 method for class 'factor'
are_time_ish(x, ...)

# S3 method for class 'numeric'
are_time_ish(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error")
)

# S3 method for class 'difftime'
are_time_ish(x, ...)

# Default S3 method
are_time_ish(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  depth = 1
)
```

## Arguments

- x:

  The object to check.

- ...:

  These dots are for future extensions and must be empty.

- treat_number_as:

  (`character(1)`) How to interpret numeric input: `"seconds"` or
  `"milliseconds"` since the Unix epoch, `"days"` since the Unix epoch,
  or `"error"` to reject numbers. Ignored for non-numeric input.

- depth:

  (`integer(1)`) Current recursion depth. Do not manually set this
  parameter.

## Value

`are_time_ish()` returns a logical vector with the same length as the
input. `is_time_ish()` returns a `length-1 logical` (`TRUE` or `FALSE`)
for the entire vector.

## See also

Other time functions:
[`specify_time()`](https://stbl.wrangle.zone/dev/reference/specify_time.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_time()`](https://stbl.wrangle.zone/dev/reference/stabilize_time.md),
[`stabilize_time_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_time_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md),
[`to_time_scalar()`](https://stbl.wrangle.zone/dev/reference/to_time_scalar.md)

Other check functions:
[`are_chr_ish()`](https://stbl.wrangle.zone/dev/reference/are_chr_ish.md),
[`are_date_ish()`](https://stbl.wrangle.zone/dev/reference/are_date_ish.md),
[`are_dbl_ish()`](https://stbl.wrangle.zone/dev/reference/are_dbl_ish.md),
[`are_dttm_ish()`](https://stbl.wrangle.zone/dev/reference/are_dttm_ish.md),
[`are_dur_ish()`](https://stbl.wrangle.zone/dev/reference/are_dur_ish.md),
[`are_fct_ish()`](https://stbl.wrangle.zone/dev/reference/are_fct_ish.md),
[`are_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md),
[`are_int_ish()`](https://stbl.wrangle.zone/dev/reference/are_int_ish.md),
[`are_lgl_ish()`](https://stbl.wrangle.zone/dev/reference/are_lgl_ish.md)

## Examples

``` r
are_time_ish(c("13:20:00Z", "13:20:00", NA))
#> [1]  TRUE FALSE  TRUE
is_time_ish(c("13:20:00Z", "13:20:00", NA))
#> [1] FALSE

are_time_ish(c(3600, 86400))
#> [1]  TRUE FALSE
are_time_ish(c(0.5, 1.5), treat_number_as = "days")
#> [1]  TRUE FALSE
are_time_ish(3600, treat_number_as = "error")
#> [1] FALSE

are_time_ish(as.POSIXct("2024-01-01 13:20:00", tz = "UTC"))
#> [1] TRUE

are_time_ish(list("13:20:00Z", 0, "a"))
#> [1]  TRUE  TRUE FALSE
is_time_ish(list("13:20:00Z", 0, "a"))
#> [1] FALSE
```
