# Check whether a binding holds a specific function

Check whether a binding holds a specific function

## Usage

``` r
.binding_holds_fn(name, env, fn)
```

## Arguments

- name:

  (`character(1)`) The binding name.

- env:

  (`environment`) The environment that holds the binding.

- fn:

  (`function`) The function to match.

## Value

(`logical(1)`) `TRUE` if the binding refers to `fn`. Bindings that can't
be read return `FALSE`.
