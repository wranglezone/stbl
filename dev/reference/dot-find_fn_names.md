# Find the names bound to a function where it was defined

Only the function's own environment is searched.

## Usage

``` r
.find_fn_names(fn)
```

## Arguments

- fn:

  (`function`) The function to look up.

## Value

(`character`) The matching names. In a namespace, exported names take
priority over internal ones.
