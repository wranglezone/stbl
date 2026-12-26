# Check if an object can be safely converted to integer

`are_int_ish()` is a vectorized predicate function that checks whether
each element of its input can be safely converted to an integer vector.
`are_integer_ish()` is a synonym of `are_int_ish()`.

`is_int_ish()` is a scalar predicate function that checks if all
elements of its input can be safely converted to an integer vector.
`is_integer_ish()` is a synonym of `is_int_ish()`.

## Usage

``` r
are_int_ish(x, ..., coerce_character = TRUE, coerce_factor = TRUE, depth = 1)

is_int_ish(x, ...)

are_integer_ish(
  x,
  ...,
  coerce_character = TRUE,
  coerce_factor = TRUE,
  depth = 1
)

is_integer_ish(x, ...)

# S3 method for class 'character'
are_int_ish(x, ..., coerce_character = TRUE)

# S3 method for class 'factor'
are_int_ish(x, ..., coerce_factor = TRUE)

# Default S3 method
are_int_ish(x, ..., coerce_character = TRUE, coerce_factor = TRUE, depth = 1)
```

## Arguments

- x:

  The object to check.

- ...:

  These dots are for future extensions and must be empty.

- coerce_character:

  (`logical(1)`) Should character vectors such as "1" and "2.0" be
  considered numeric-ish?

- coerce_factor:

  (`logical(1)`) Should factors with values such as "1" and "2.0" be
  considered numeric-ish? Note that this package uses the character
  value from the factor, while
  [`as.integer()`](https://rdrr.io/r/base/integer.html) and
  [`as.double()`](https://rdrr.io/r/base/double.html) use the integer
  index of the factor.

- depth:

  (`integer(1)`) Current recursion depth. Do not manually set this
  parameter.

## Value

`are_int_ish()` returns a logical vector with the same length as the
input. `is_int_ish()` returns a `length-1 logical` (`TRUE` or `FALSE`)
for the entire vector.

## See also

Other integer functions:
[`specify_int()`](https://stbl.wrangle.zone/dev/reference/specify_int.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_int()`](https://stbl.wrangle.zone/dev/reference/stabilize_int.md),
[`stabilize_int_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_int_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_int()`](https://stbl.wrangle.zone/dev/reference/to_int.md),
[`to_int_scalar()`](https://stbl.wrangle.zone/dev/reference/to_int_scalar.md)

Other check functions:
[`are_chr_ish()`](https://stbl.wrangle.zone/dev/reference/are_chr_ish.md),
[`are_date_ish()`](https://stbl.wrangle.zone/dev/reference/are_date_ish.md),
[`are_dbl_ish()`](https://stbl.wrangle.zone/dev/reference/are_dbl_ish.md),
[`are_dttm_ish()`](https://stbl.wrangle.zone/dev/reference/are_dttm_ish.md),
[`are_dur_ish()`](https://stbl.wrangle.zone/dev/reference/are_dur_ish.md),
[`are_fct_ish()`](https://stbl.wrangle.zone/dev/reference/are_fct_ish.md),
[`are_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md),
[`are_lgl_ish()`](https://stbl.wrangle.zone/dev/reference/are_lgl_ish.md),
[`are_time_ish()`](https://stbl.wrangle.zone/dev/reference/are_time_ish.md)

## Examples

``` r
are_int_ish(1:4)
#> [1] TRUE TRUE TRUE TRUE
is_int_ish(1:4)
#> [1] TRUE

are_int_ish(c(1.0, 2.0, 3.00000))
#> [1] TRUE TRUE TRUE
is_int_ish(c(1.0, 2.0, 3.00000))
#> [1] TRUE

are_int_ish(c("1.0", "2.0", "3.00000"))
#> [1] TRUE TRUE TRUE
is_int_ish(c("1.0", "2.0", "3.00000"))
#> [1] TRUE

are_int_ish(c(1, 2.2, NA))
#> [1]  TRUE FALSE  TRUE
is_int_ish(c(1, 2.2, NA))
#> [1] FALSE

are_int_ish(c("1", "1.0", "1.1", "a"))
#> [1]  TRUE  TRUE FALSE FALSE
is_int_ish(c("1", "1.0", "1.1", "a"))
#> [1] FALSE

are_int_ish(factor(c("1", "a")))
#> [1]  TRUE FALSE
is_int_ish(factor(c("1", "a")))
#> [1] FALSE
```
