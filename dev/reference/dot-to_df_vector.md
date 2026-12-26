# Convert a vector to a one-column data frame

The column is named `x_arg`, which only works when `x_arg` is a plain
name. Using `x_arg` rather than the expression for `x` lets wrappers
pass along the name of the original variable.

## Usage

``` r
.to_df_vector(x, x_arg, to_arg, call, x_class, ...)
```

## Arguments

- x:

  The object to stabilize.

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

- x_class:

  (`character(1)`) The class name of the object being stabilized to use
  in error messages. Use this if you remove a special class from the
  object before checking its conversion, but want the error message to
  match the original class.

- ...:

  Arguments passed to methods.

## Value

A one-column data frame.
