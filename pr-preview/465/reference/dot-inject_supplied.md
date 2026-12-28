# Call a function, adding only the arguments that were supplied

Omitting `NULL` values lets the same argument still arrive through `...`
under its dot-prefixed name.

## Usage

``` r
.inject_supplied(fn, ..., .supplied)
```

## Arguments

- fn:

  `(function)` The function to call.

- ...:

  Arguments that are always passed to `fn`.

- .supplied:

  `(list)` Named arguments to pass to `fn` if not `NULL`.

## Value

The result of `fn`.
