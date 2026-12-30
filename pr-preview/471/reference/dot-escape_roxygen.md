# Escape text for roxygen2 markdown

Text inside backticks is left alone. Elsewhere, `@` would start a
roxygen2 tag. (roxygen2 escapes `%` itself.)

## Usage

``` r
.escape_roxygen(x)
```

## Arguments

- x:

  (`character(1)`) Text.

## Value

(`character(1)`) Escaped text.
