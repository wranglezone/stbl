# Find the names bound to a function where it was defined

Only the function's own environment is searched, and active bindings are
never called. Lazy bindings are only forced in package namespaces, where
they are how installed functions are loaded. Elsewhere, forcing them
could run arbitrary user code.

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
