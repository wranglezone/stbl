# Convert to date-time

Checks whether a vector can be converted to a
[base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html) without
losing information, returning it silently if so. Otherwise an
informative error message is signaled. `to_datetime()` is a synonym of
`to_dttm()`.

## Usage

``` r
to_dttm(
  x,
  ...,
  allow_null = TRUE,
  tz = "UTC",
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  accepted_datetime_formats = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
)

to_datetime(
  x,
  ...,
  allow_null = TRUE,
  tz = "UTC",
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  accepted_datetime_formats = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'POSIXct'
to_dttm(x, ..., tz = "UTC", call = caller_env())

# S3 method for class '`NULL`'
to_dttm(
  x,
  ...,
  allow_null = TRUE,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env()
)

# S3 method for class 'character'
to_dttm(
  x,
  ...,
  tz = "UTC",
  accepted_datetime_formats = NULL,
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'factor'
to_dttm(
  x,
  ...,
  tz = "UTC",
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'POSIXlt'
to_dttm(x, ..., tz = "UTC", call = caller_env())

# S3 method for class 'Date'
to_dttm(x, ..., tz = "UTC", call = caller_env())

# S3 method for class 'numeric'
to_dttm(
  x,
  ...,
  tz = "UTC",
  treat_number_as = c("seconds", "milliseconds", "days", "error"),
  x_arg = caller_arg(x),
  to_arg = NULL,
  call = caller_env(),
  x_class = object_type(x)
)
```

## Arguments

- x:

  The object to stabilize.

- ...:

  These dots are for future extensions and must be empty.

- allow_null:

  (`logical(1)`) Is NULL an acceptable value?

- tz:

  (`character(1)`) The time zone to normalize `x` to. Must be a value
  from [`OlsonNames()`](https://rdrr.io/r/base/timezones.html) or `""`,
  which is replaced by the name of your local time zone (as reported by
  [`Sys.timezone()`](https://rdrr.io/r/base/timezones.html)) so that the
  result always names its time zone. To use the time zone of an existing
  object, or your local time zone if it doesn't have one, use
  `tz = resolve_tz(x)` (see
  [`resolve_tz()`](https://stbl.wrangle.zone/dev/reference/resolve_tz.md)).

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
  defaults to `"%Y-%m-%d"`, and `to_dttm()` defaults to `NULL` (strict
  RFC 3339 `date-time` parsing).

- x_arg:

  (`character(1)`) The name of the object being stabilized to use in
  error messages. The automatic value will work in most cases, or pass
  it through from higher-level functions to make error messages clearer
  in unexported functions.

- to_arg:

  (`character(1)` or `NULL`) The name of the object that `x` is being
  converted to match, for use in error messages. When `NULL`, error
  messages describe only `x`. When supplied, conversion failure messages
  name both `x_arg` and `to_arg`.

- call:

  `(environment)` The execution environment to mention as the source of
  error messages.

- x_class:

  (`character(1)`) The class name of the object being stabilized to use
  in error messages. Use this if you remove a special class from the
  object before checking its conversion, but want the error message to
  match the original class.

## Value

The input as a
[base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html) vector, or
an error condition with classes

`<stbl-error>`, `<stbl-condition>`, `<rlang_error>`, `<error>`,
`<condition>`, and a specific class by failure mode:

- `<stbl-error-bad_null>` for `NULL` values when `allow_null = FALSE`.

- `<stbl-error-bad_tz>` when `tz` is not `""` or a value from
  [`OlsonNames()`](https://rdrr.io/r/base/timezones.html), or is `""`
  and your local time zone can't be determined.

- `<stbl-error-coerce-datetime>` when `x` cannot be converted to
  datetime, including numbers when `treat_number_as = "error"`.

- `<stbl-error-incompatible_values-datetime>` when some values cannot be
  safely converted to datetime.

## Details

Character vectors must use the [RFC
3339](https://datatracker.ietf.org/doc/html/rfc3339) `date-time` format
(`"YYYY-MM-DDTHH:MM:SS"`, optionally followed by fractional seconds and
either `"Z"` or a numeric offset such as `"+05:00"`); any other shape is
rejected unless `accepted_datetime_formats` is supplied (see below). A
space may be used instead of `"T"` to separate the date and time. All
values are normalized to the time zone named by `tz` (`"UTC"` by
default); the underlying instant in time is preserved, only its display
time zone changes.

Numeric and integer values are interpreted according to
`treat_number_as`, by default as the number of seconds since the Unix
epoch (`"1970-01-01 00:00:00 UTC"`). Milliseconds are converted to
seconds by dividing by 1000, which preserves whole milliseconds for
realistic dates. Doubles can't represent whole milliseconds beyond
roughly the year 287,000, so values that large have already lost
precision before conversion. Note that
[`format()`](https://rdrr.io/r/base/format.html) truncates rather than
rounds fractional seconds, so a value such as `12:00:00.1228` may
display as `12:00:00.122`; the stored value is not affected. With
`treat_number_as = "days"`, numbers are days since the epoch, giving
midnight UTC. `treat_number_as` is ignored for other types of input.

If `accepted_datetime_formats` is not `NULL`, character vectors are
tried against each
[`strptime()`](https://rdrr.io/r/base/strptime.html)-style format in
turn (with an optional trailing `"Z"` or numeric UTC offset), and the
first format that parses every non-`NA` element is used. Values without
an offset are interpreted as wall-clock time in `tz`.

[base::Date](https://rdrr.io/r/base/Dates.html) values are treated as
midnight UTC on that date.

## See also

Other datetime functions:
[`are_dttm_ish()`](https://stbl.wrangle.zone/dev/reference/are_dttm_ish.md),
[`locale_datetime_formats()`](https://stbl.wrangle.zone/dev/reference/locale_datetime_formats.md),
[`resolve_tz()`](https://stbl.wrangle.zone/dev/reference/resolve_tz.md),
[`specify_dttm()`](https://stbl.wrangle.zone/dev/reference/specify_dttm.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
[`stabilize_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dttm_scalar.md)

Other stabilization functions:
[`assert_contains()`](https://stbl.wrangle.zone/dev/reference/assert_contains.md),
[`assert_not()`](https://stbl.wrangle.zone/dev/reference/assert_not.md),
[`assert_present()`](https://stbl.wrangle.zone/dev/reference/assert_present.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_all_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_all_of.md),
[`stabilize_any_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_any_of.md),
[`stabilize_arg()`](https://stbl.wrangle.zone/dev/reference/stabilize_arg.md),
[`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md),
[`stabilize_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr_scalar.md),
[`stabilize_date()`](https://stbl.wrangle.zone/dev/reference/stabilize_date.md),
[`stabilize_date_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_date_scalar.md),
[`stabilize_dbl()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl.md),
[`stabilize_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl_scalar.md),
[`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md),
[`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
[`stabilize_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm_scalar.md),
[`stabilize_dur()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur.md),
[`stabilize_dur_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur_scalar.md),
[`stabilize_each()`](https://stbl.wrangle.zone/dev/reference/stabilize_each.md),
[`stabilize_fct()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct.md),
[`stabilize_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct_scalar.md),
[`stabilize_int()`](https://stbl.wrangle.zone/dev/reference/stabilize_int.md),
[`stabilize_int_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_int_scalar.md),
[`stabilize_lgl()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl.md),
[`stabilize_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl_scalar.md),
[`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md),
[`stabilize_lst_positional()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst_positional.md),
[`stabilize_names()`](https://stbl.wrangle.zone/dev/reference/stabilize_names.md),
[`stabilize_one_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_one_of.md),
[`stabilize_time()`](https://stbl.wrangle.zone/dev/reference/stabilize_time.md),
[`stabilize_time_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_time_scalar.md),
[`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md),
[`to_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/to_chr_scalar.md),
[`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
[`to_date_scalar()`](https://stbl.wrangle.zone/dev/reference/to_date_scalar.md),
[`to_dbl()`](https://stbl.wrangle.zone/dev/reference/to_dbl.md),
[`to_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dbl_scalar.md),
[`to_df()`](https://stbl.wrangle.zone/dev/reference/to_df.md),
[`to_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dttm_scalar.md),
[`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md),
[`to_dur_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dur_scalar.md),
[`to_each()`](https://stbl.wrangle.zone/dev/reference/to_each.md),
[`to_fct()`](https://stbl.wrangle.zone/dev/reference/to_fct.md),
[`to_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/to_fct_scalar.md),
[`to_fn()`](https://stbl.wrangle.zone/dev/reference/to_fn.md),
[`to_int()`](https://stbl.wrangle.zone/dev/reference/to_int.md),
[`to_int_scalar()`](https://stbl.wrangle.zone/dev/reference/to_int_scalar.md),
[`to_lgl()`](https://stbl.wrangle.zone/dev/reference/to_lgl.md),
[`to_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_lgl_scalar.md),
[`to_lst()`](https://stbl.wrangle.zone/dev/reference/to_lst.md),
[`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md),
[`to_time_scalar()`](https://stbl.wrangle.zone/dev/reference/to_time_scalar.md)

## Examples

``` r
to_dttm(as.POSIXct("2024-01-01 12:00:00", tz = "UTC"))
#> [1] "2024-01-01 12:00:00 UTC"
to_dttm("2024-01-01T12:00:00Z")
#> [1] "2024-01-01 12:00:00 UTC"
to_dttm("2024-01-01T12:00:00-05:00")
#> [1] "2024-01-01 17:00:00 UTC"
to_dttm(c("2024-01-01T12:00:00Z", NA))
#> [1] "2024-01-01 12:00:00 UTC" NA                       
to_dttm(0L)
#> [1] "1970-01-01 UTC"
to_dttm(1704110400000, treat_number_as = "milliseconds")
#> [1] "2024-01-01 12:00:00 UTC"
try(to_dttm(0, treat_number_as = "error"))
#> Error in eval(expr, envir) : 
#>   Can't convert `0` <double> to <datetime>.
to_dttm(as.Date("2024-01-01"))
#> [1] "2024-01-01 UTC"
to_dttm(NULL)
#> NULL
try(to_dttm("2024-01-01 12:00:00"))
#> Error in eval(expr, envir) : 
#>   `"2024-01-01 12:00:00"` <character> must be convertible to <datetime>
#> ✖ Can't convert some values due to invalid or ambiguous date-time format.
#> • Locations: 1
#> • Values: "2024-01-01 12:00:00"
to_dttm("11/13/2018 12:00:00", accepted_datetime_formats = "%m/%d/%Y %H:%M:%S")
#> [1] "2018-11-13 12:00:00 UTC"
try(to_dttm(c("2024-01-01T12:00:00Z", "not-a-datetime")))
#> Error in eval(expr, envir) : 
#>   `c("2024-01-01T12:00:00Z", "not-a-datetime")` <character> must be
#> convertible to <datetime>
#> ✖ Can't convert some values due to invalid or ambiguous date-time format.
#> • Locations: 2
#> • Values: "not-a-datetime"
```
