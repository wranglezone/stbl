# Convert character to date-time using `accepted_datetime_formats`

Convert character to date-time using `accepted_datetime_formats`

## Usage

``` r
.to_dttm_formats(
  x,
  accepted_datetime_formats,
  tz,
  x_arg,
  to_arg,
  call,
  x_class
)
```

## Arguments

- x:

  The object to stabilize.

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

- tz:

  `(character(1))` A validated time zone.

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

A [base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html) vector in
`tz`.
