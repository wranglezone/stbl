# Get element expressions from a list call

Get element expressions from a list call

## Usage

``` r
.chr_list_exprs(x, x_expr)
```

## Arguments

- x:

  (`list`) The list to convert.

- x_expr:

  (`any`) The expression used to create `x`, or `NULL` if unknown.

## Value

(`list` or `NULL`) One expression per element of `x`, or `NULL` if
`x_expr` isn't a matching call to
[`list()`](https://rdrr.io/r/base/list.html).
