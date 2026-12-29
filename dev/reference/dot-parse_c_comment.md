# Parse one doxygen-style comment

Parse one doxygen-style comment

## Usage

``` r
.parse_c_comment(comment)
```

## Arguments

- comment:

  (`character`) The lines of the comment, from `/**` to `*/`.

## Value

(`list`) `brief`, `details` (one element per paragraph), `params` (a
named character vector), and `return`.
