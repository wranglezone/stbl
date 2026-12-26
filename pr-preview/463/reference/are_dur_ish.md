# Check if an object can be safely converted to duration

`are_dur_ish()` is a vectorized predicate function that checks whether
each element of its input can be safely converted to a
[lubridate::Period](https://lubridate.tidyverse.org/reference/Period-class.html)
vector. `are_duration_ish()` is a synonym of `are_dur_ish()`.

`is_dur_ish()` is a scalar predicate function that checks if all
elements of its input can be safely converted to a
[lubridate::Period](https://lubridate.tidyverse.org/reference/Period-class.html)
vector. `is_duration_ish()` is a synonym of `is_dur_ish()`.

These functions don't require the lubridate package, because they don't
construct the result.

## Usage

``` r
are_dur_ish(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  depth = 1
)

is_dur_ish(x, ...)

are_duration_ish(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  depth = 1
)

is_duration_ish(x, ...)

# S3 method for class 'numeric'
are_dur_ish(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error")
)

# S3 method for class 'character'
are_dur_ish(x, ...)

# S3 method for class 'factor'
are_dur_ish(x, ...)

# Default S3 method
are_dur_ish(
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

`are_dur_ish()` returns a logical vector with the same length as the
input. `is_dur_ish()` returns a `length-1 logical` (`TRUE` or `FALSE`)
for the entire vector.

## See also

Other duration functions:
[`specify_dur()`](https://stbl.wrangle.zone/dev/reference/specify_dur.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_dur()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur.md),
[`stabilize_dur_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md),
[`to_dur_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dur_scalar.md)

Other check functions:
[`are_chr_ish()`](https://stbl.wrangle.zone/dev/reference/are_chr_ish.md),
[`are_date_ish()`](https://stbl.wrangle.zone/dev/reference/are_date_ish.md),
[`are_dbl_ish()`](https://stbl.wrangle.zone/dev/reference/are_dbl_ish.md),
[`are_dttm_ish()`](https://stbl.wrangle.zone/dev/reference/are_dttm_ish.md),
[`are_fct_ish()`](https://stbl.wrangle.zone/dev/reference/are_fct_ish.md),
[`are_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md),
[`are_int_ish()`](https://stbl.wrangle.zone/dev/reference/are_int_ish.md),
[`are_lgl_ish()`](https://stbl.wrangle.zone/dev/reference/are_lgl_ish.md),
[`are_time_ish()`](https://stbl.wrangle.zone/dev/reference/are_time_ish.md)

## Examples

``` r
are_dur_ish(c("P1Y2M3DT4H5M6S", "P2W", "1 day", NA))
#> [1]  TRUE  TRUE FALSE  TRUE
is_dur_ish(c("P1Y2M3DT4H5M6S", "P2W", "1 day", NA))
#> [1] FALSE

are_dur_ish(c(3600, 90))
#> [1] TRUE TRUE
are_dur_ish(3600, treat_number_as = "error")
#> [1] FALSE

are_dur_ish(as.difftime(5, units = "mins"))
#> [1] TRUE

are_dur_ish(list("P1D", 60, "a"))
#> [1]  TRUE  TRUE FALSE
is_dur_ish(list("P1D", 60, "a"))
#> [1] FALSE
```
