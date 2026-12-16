# The workhorse for .format_to_regex

The workhorse for .format_to_regex

## Usage

``` r
.fmt_token_to_regex(token)
```

## Arguments

- token:

  (`character(1)`) A
  [`strptime()`](https://rdrr.io/r/base/strptime.html)-style format
  string piece.

## Value

A `character(1)` regular expression (for `perl = TRUE`) for this piece.
