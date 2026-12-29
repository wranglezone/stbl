# Error because a function's name isn't available from the C API

Called by `stbl_to()` when a bare function is converted with
`coerce_function = TRUE`. The C code has no call-site symbol to deparse,
so the caller must wrap the function in a quosure.

## Usage

``` r
.stop_c_fn_name(
  x,
  .to,
  ...,
  x_arg = "x",
  to_arg = NULL,
  call = rlang::caller_env()
)
```

## Arguments

- x:

  The function.

- .to:

  The target prototype.

- ...:

  Ignored.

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
