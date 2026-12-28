# Describe a range check failure

Describe a range check failure

## Usage

``` r
.describe_failure_range(
  x,
  failure_locations,
  direction,
  target_value,
  x_arg,
  exclusive = FALSE,
  format_value = identity
)
```

## Arguments

- x:

  The vector being checked.

- failure_locations:

  `(integer)` Indices where the check failed, or `NULL` if it didn't
  fail.

- direction:

  `(character(1))` One of `"low"` or `"high"`.

- target_value:

  The bound against which `x` is being compared.

- x_arg:

  (`character(1)`) The name of the object being stabilized to use in
  error messages. The automatic value will work in most cases, or pass
  it through from higher-level functions to make error messages clearer
  in unexported functions.

- exclusive:

  `(logical(1))` Is this an exclusive (strict) bound? When `TRUE`,
  values equal to `target_value` fail the check, and the comparison
  operator in the error message omits `=`.

- format_value:

  `(function)` Converts a vector of the class of `x` to the
  representation shown in the message. Use it so cli reports readable
  values rather than the underlying numbers of date-like classes.

## Value

A named character vector for
[`.stbl_abort()`](https://stbl.wrangle.zone/dev/reference/dot-stbl_abort.md),
or `NULL`.
