# Check whether a function matches an environment binding

Check whether a function matches an environment binding

## Usage

``` r
.fn_binding_matches(fn_name, fn_env, fn)
```

## Arguments

- fn_name:

  (`character(1)`) The binding name.

- fn_env:

  (`environment`) The function environment.

- fn:

  (`function`) The function to match.

## Value

`TRUE` if the binding refers to `fn`.
