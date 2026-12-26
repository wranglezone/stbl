# Check if an object can be safely converted to date

`are_date_ish()` is a vectorized predicate function that checks whether
each element of its input can be safely converted to a
[base::Date](https://rdrr.io/r/base/Dates.html) vector.

`is_date_ish()` is a scalar predicate function that checks if all
elements of its input can be safely converted to a
[base::Date](https://rdrr.io/r/base/Dates.html) vector.

## Usage

``` r
are_date_ish(
  x,
  ...,
  treat_number_as = c("days", "seconds", "milliseconds", "error"),
  accepted_datetime_formats = "%Y-%m-%d",
  depth = 1
)

is_date_ish(x, ...)

# S3 method for class 'numeric'
are_date_ish(
  x,
  ...,
  treat_number_as = c("days", "seconds", "milliseconds", "error")
)

# S3 method for class 'character'
are_date_ish(x, ..., accepted_datetime_formats = "%Y-%m-%d")

# S3 method for class 'factor'
are_date_ish(x, ...)

# Default S3 method
are_date_ish(
  x,
  ...,
  treat_number_as = c("days", "seconds", "milliseconds", "error"),
  accepted_datetime_formats = "%Y-%m-%d",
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

- accepted_datetime_formats:

  (`character`)
  [`strptime()`](https://rdrr.io/r/base/strptime.html)-style format
  strings to try, in order, when parsing a character `x`. The first
  format that parses every non-`NA` element of `x` is used; if none do,
  the result (and any error) is based on the first format tried. The
  `stabilize_*()` functions default to
  [`locale_datetime_formats()`](https://stbl.wrangle.zone/dev/reference/locale_datetime_formats.md),
  which starts with the unambiguous RFC 3339 shape (`"%Y-%m-%d"`,
  optionally with a time-of-day component) before falling back to the
  current locale's conventional date order.
  [`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md)
  defaults to `"%Y-%m-%d"`, and
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md)
  defaults to `NULL` (strict RFC 3339 `date-time` parsing).

- depth:

  (`integer(1)`) Current recursion depth. Do not manually set this
  parameter.

## Value

`are_date_ish()` returns a logical vector with the same length as the
input. `is_date_ish()` returns a `length-1 logical` (`TRUE` or `FALSE`)
for the entire vector.

## See also

Other date functions:
[`locale_datetime_formats()`](https://stbl.wrangle.zone/dev/reference/locale_datetime_formats.md),
[`specify_date()`](https://stbl.wrangle.zone/dev/reference/specify_date.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_date()`](https://stbl.wrangle.zone/dev/reference/stabilize_date.md),
[`stabilize_date_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_date_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
[`to_date_scalar()`](https://stbl.wrangle.zone/dev/reference/to_date_scalar.md)

Other check functions:
[`are_chr_ish()`](https://stbl.wrangle.zone/dev/reference/are_chr_ish.md),
[`are_dbl_ish()`](https://stbl.wrangle.zone/dev/reference/are_dbl_ish.md),
[`are_dttm_ish()`](https://stbl.wrangle.zone/dev/reference/are_dttm_ish.md),
[`are_dur_ish()`](https://stbl.wrangle.zone/dev/reference/are_dur_ish.md),
[`are_fct_ish()`](https://stbl.wrangle.zone/dev/reference/are_fct_ish.md),
[`are_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md),
[`are_int_ish()`](https://stbl.wrangle.zone/dev/reference/are_int_ish.md),
[`are_lgl_ish()`](https://stbl.wrangle.zone/dev/reference/are_lgl_ish.md),
[`are_time_ish()`](https://stbl.wrangle.zone/dev/reference/are_time_ish.md)

## Examples

``` r
are_date_ish(as.Date("2024-01-01"))
#> [1] TRUE
is_date_ish(as.Date("2024-01-01"))
#> [1] TRUE

are_date_ish(c("2024-01-01", "11/13/2018", NA))
#> [1]  TRUE FALSE  TRUE
is_date_ish(c("2024-01-01", "11/13/2018", NA))
#> [1] FALSE

are_date_ish("11/13/2018", accepted_datetime_formats = "%m/%d/%Y")
#> [1] TRUE

are_date_ish(c(0, 19000))
#> [1] TRUE TRUE
are_date_ish(0, treat_number_as = "error")
#> [1] FALSE

are_date_ish(list("2024-01-01", 0, "a"))
#> [1]  TRUE  TRUE FALSE
is_date_ish(list("2024-01-01", 0, "a"))
#> [1] FALSE
```
