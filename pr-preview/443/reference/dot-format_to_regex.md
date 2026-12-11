# Convert a strptime()-style format string to a shape-checking regex

Used to verify that a character vector's *shape* matches a candidate
format before handing it to
[`as.Date()`](https://rdrr.io/r/base/as.Date.html), since that function
silently ignores unmatched trailing characters rather than failing. The
regex only checks the general shape; base R decides whether the values
are valid, so locale-dependent names (`%b`, `%B`, `%a`, `%A`) stay
correct.

## Usage

``` r
.format_to_regex(fmt, suffix = "")
```

## Arguments

- fmt:

  (`character(1)`) A
  [`strptime()`](https://rdrr.io/r/base/strptime.html)-style format
  string.

- suffix:

  (`character(1)`) A regex fragment to place between the pattern for
  `fmt` and the end anchor.

## Value

A `character(1)` regular expression (for `perl = TRUE`), anchored with
`^` and `$`, that matches strings shaped like `fmt`.
