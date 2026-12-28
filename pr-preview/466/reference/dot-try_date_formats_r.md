# Try candidate date formats against a character vector, in base R

The general (slower) implementation of
[`.try_date_formats()`](https://stbl.wrangle.zone/dev/reference/dot-try_date_formats.md),
used for formats that the C parser doesn't support.

## Usage

``` r
.try_date_formats_r(x, formats)
```

## Arguments

- x:

  `(character)` The vector to parse.

- formats:

  `(character)` Candidate
  [`strptime()`](https://rdrr.io/r/base/strptime.html)-style format
  strings, tried in order.

## Value

A list with `parsed` and `failures`, as for
[`.try_date_formats()`](https://stbl.wrangle.zone/dev/reference/dot-try_date_formats.md).
