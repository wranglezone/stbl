# Try candidate date-time formats against a character vector, in base R

The general (slower) implementation of
[`.try_dttm_formats()`](https://stbl.wrangle.zone/dev/reference/dot-try_dttm_formats.md),
used for formats that the C parser doesn't support. Shapes are checked
with
[`.format_to_regex()`](https://stbl.wrangle.zone/dev/reference/dot-format_to_regex.md)
and values are parsed by
[`as.POSIXct()`](https://rdrr.io/r/base/as.POSIXlt.html), so any
[`strptime()`](https://rdrr.io/r/base/strptime.html) specifier works. As
in the C parser, a format with no date specifiers reads as 1970-01-01.

## Usage

``` r
.try_dttm_formats_r(x, formats, tz)
```

## Arguments

- x:

  `(character)` The vector to parse.

- formats:

  `(character)` Candidate
  [`strptime()`](https://rdrr.io/r/base/strptime.html)-style format
  strings, tried in order.

- tz:

  `(character(1))` The time zone to assume for date-times with no
  explicit offset, and to attach to the result.

## Value

A list with `parsed` and `failures`, as for
[`.try_dttm_formats()`](https://stbl.wrangle.zone/dev/reference/dot-try_dttm_formats.md).
