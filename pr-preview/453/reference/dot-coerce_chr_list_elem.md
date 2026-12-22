# Coerce a function or quosure element in a list

Coerce a function or quosure element in a list

## Usage

``` r
.coerce_chr_list_elem(
  elem,
  elem_expr = NULL,
  expr_env = rlang::empty_env(),
  x_arg = caller_arg(elem),
  to_arg = NULL,
  call = caller_env()
)
```

## Arguments

- elem:

  The list element.

- elem_expr:

  The expression used to create `elem`.

- expr_env:

  (`environment`) The environment for `elem_expr`.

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

The element, with functions or quosures converted to character.
