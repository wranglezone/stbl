# Prepare `x` for conversion to character

Functions that wrap
[`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md) must
call this before they pass `x` along, because the expression used to
create `x` is lost after that.

## Usage

``` r
.prepare_chr_input(
  x,
  x_quo,
  coerce_function,
  x_arg,
  to_arg = NULL,
  call = caller_env()
)
```

## Arguments

- x:

  (`any`) The object to convert.

- x_quo:

  (`quosure`) The quosure captured from the user's call.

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

`x_quo` if `x` is a function. If `x` is a list and `coerce_function` is
`TRUE`, `x` with its function and quosure elements converted. Otherwise
`x`, unchanged.
