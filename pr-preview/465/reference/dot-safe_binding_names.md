# List the bindings that can be read without running user code

Active bindings are never called. Lazy bindings are only forced in
package namespaces, where they are how installed functions are loaded.

## Usage

``` r
.safe_binding_names(env)
```

## Arguments

- env:

  (`environment`) The environment to search.

## Value

(`character`) The binding names.
