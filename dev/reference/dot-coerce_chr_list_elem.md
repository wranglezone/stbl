# Coerce one element of a list

Singly nested lists are searched too, since they can be flattened.

## Usage

``` r
.coerce_chr_list_elem(
  elem,
  elem_expr,
  coerce_function,
  x_arg,
  to_arg = NULL,
  call = caller_env()
)
```

## Arguments

- elem:

  (`any`) The list element.

- elem_expr:

  (`any`) The expression used to create `elem`, or `NULL` if unknown.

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

The element, with functions or quosures converted when possible.
