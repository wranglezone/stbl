# Coerce a quosure element of a list

Coerce a quosure element of a list

## Usage

``` r
.coerce_chr_list_quo(
  elem,
  coerce_function,
  x_arg,
  to_arg = NULL,
  call = caller_env()
)
```

## Arguments

- elem:

  (`any`) The list element.

- coerce_function:

  (`logical(1)`) Should functions be converted?

- x_arg:

  (`character(1)`) The name of the object being stabilized to use in
  error messages. The automatic value will work in most cases, or pass
  it through from higher-level functions to make error messages clearer
  in unexported functions.

- to_arg:

  (`character(1)` or `NULL`) The name of the object that `x` is being
  converted to match, for use in error messages. When `NULL`, error
  messages describe only `x`. When supplied, conversion failure messages
  name both `x_arg` and `to_arg`.

- call:

  `(environment)` The execution environment to mention as the source of
  error messages.

## Value

The converted value of the quosure, or `elem` unchanged if it wraps a
function and `coerce_function` is `FALSE`.
