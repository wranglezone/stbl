# Check if an object can be safely converted to date-time

`are_dttm_ish()` is a vectorized predicate function that checks whether
each element of its input can be safely converted to a
[base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html) vector.
`are_datetime_ish()` is a synonym of `are_dttm_ish()`.

`is_dttm_ish()` is a scalar predicate function that checks if all
elements of its input can be safely converted to a
[base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html) vector.
`is_datetime_ish()` is a synonym of `is_dttm_ish()`.

## Usage

``` r
are_dttm_ish(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  tz = "UTC",
  accepted_datetime_formats = NULL,
  depth = 1
)

is_dttm_ish(x, ...)

are_datetime_ish(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  tz = "UTC",
  accepted_datetime_formats = NULL,
  depth = 1
)

is_datetime_ish(x, ...)

# S3 method for class 'numeric'
are_dttm_ish(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error")
)

# S3 method for class 'character'
are_dttm_ish(x, ..., tz = "UTC", accepted_datetime_formats = NULL)

# S3 method for class 'factor'
are_dttm_ish(x, ...)

# Default S3 method
are_dttm_ish(
  x,
  ...,
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  tz = "UTC",
  accepted_datetime_formats = NULL,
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

- tz:

  (`character(1)`) The time zone to normalize `x` to. Must be a value
  from [`OlsonNames()`](https://rdrr.io/r/base/timezones.html) or `""`,
  which is replaced by the name of your local time zone (as reported by
  [`Sys.timezone()`](https://rdrr.io/r/base/timezones.html)) so that the
  result always names its time zone. To use the time zone of an existing
  object, or your local time zone if it doesn't have one, use
  `tz = resolve_tz(x)` (see
  [`resolve_tz()`](https://stbl.wrangle.zone/dev/reference/resolve_tz.md)).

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

`are_dttm_ish()` returns a logical vector with the same length as the
input. `is_dttm_ish()` returns a `length-1 logical` (`TRUE` or `FALSE`)
for the entire vector.

## See also

Other datetime functions:
[`locale_datetime_formats()`](https://stbl.wrangle.zone/dev/reference/locale_datetime_formats.md),
[`resolve_tz()`](https://stbl.wrangle.zone/dev/reference/resolve_tz.md),
[`specify_dttm()`](https://stbl.wrangle.zone/dev/reference/specify_dttm.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
[`stabilize_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
[`to_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dttm_scalar.md)

Other check functions:
[`are_chr_ish()`](https://stbl.wrangle.zone/dev/reference/are_chr_ish.md),
[`are_date_ish()`](https://stbl.wrangle.zone/dev/reference/are_date_ish.md),
[`are_dbl_ish()`](https://stbl.wrangle.zone/dev/reference/are_dbl_ish.md),
[`are_dur_ish()`](https://stbl.wrangle.zone/dev/reference/are_dur_ish.md),
[`are_fct_ish()`](https://stbl.wrangle.zone/dev/reference/are_fct_ish.md),
[`are_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md),
[`are_int_ish()`](https://stbl.wrangle.zone/dev/reference/are_int_ish.md),
[`are_lgl_ish()`](https://stbl.wrangle.zone/dev/reference/are_lgl_ish.md),
[`are_time_ish()`](https://stbl.wrangle.zone/dev/reference/are_time_ish.md)

## Examples

``` r
are_dttm_ish(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
#> [1] TRUE
is_dttm_ish(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
#> [1] TRUE

are_dttm_ish(c("2024-01-01T12:00:00Z", "2024-01-01 12:00:00", NA))
#> [1]  TRUE FALSE  TRUE
is_dttm_ish(c("2024-01-01T12:00:00Z", "2024-01-01 12:00:00", NA))
#> [1] FALSE

are_dttm_ish(
  "11/13/2018 12:00:00",
  accepted_datetime_formats = "%m/%d/%Y %H:%M:%S"
)
#> [1] TRUE

are_dttm_ish(c(0, 1704110400))
#> [1] TRUE TRUE
are_dttm_ish(0, treat_number_as = "error")
#> [1] FALSE

are_dttm_ish(list("2024-01-01T12:00:00Z", 0, "a"))
#> [1]  TRUE  TRUE FALSE
is_dttm_ish(list("2024-01-01T12:00:00Z", 0, "a"))
#> [1] FALSE
```
