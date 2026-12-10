# Try candidate date-time formats against a character vector, in base R

The general (slower) implementation of
[`.try_dttm_formats()`](https://stbl.wrangle.zone/dev/reference/dot-try_dttm_formats.md),
used for formats that the C parser doesn't support.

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
