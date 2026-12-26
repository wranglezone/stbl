# Convert a function to its name based on its value

Convert a function to its name based on its value

## Usage

``` r
.chr_from_fn_value(fn, x_arg, to_arg = NULL, call = caller_env())
```

## Arguments

- fn:

  (`function`) The function to convert.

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

(`character(1)`) The name of `fn`, or an error if there isn't exactly
one.
