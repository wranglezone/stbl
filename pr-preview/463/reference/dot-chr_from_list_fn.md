# Convert a function in a list to its name

The expression used to create the function is preferred. The function's
value is only used when that expression doesn't name it.

## Usage

``` r
.chr_from_list_fn(fn, fn_expr, x_arg, to_arg = NULL, call = caller_env())
```

## Arguments

- fn:

  (`function`) The list element.

- fn_expr:

  (`any`) The expression used to create `fn`, or `NULL` if unknown.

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

(`character(1)`) The function name.
