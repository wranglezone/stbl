# Check non-character, non-numeric input for the date/time `are_*_ish()` family

The date/time classes accept lists of scalars (checked element-wise, by
the type-specific method) and logical `NA`s (which
[`vctrs::vec_cast()`](https://vctrs.r-lib.org/reference/vec_cast.html)
converts to any type). Anything else is not convertible.

## Usage

``` r
.are_datetime_ish_default(
  x,
  are_cls_ish_fn,
  are_cls_ish_args = list(),
  depth = 1
)
```

## Arguments

- x:

  The object to check.

- are_cls_ish_fn:

  `(function)` The `are_*_ish()` function to apply to the elements of a
  list.

- are_cls_ish_args:

  `(list)` Named arguments to pass to `are_cls_ish_fn()` for each
  element.

## Value

A logical vector the same length as `x`, or `FALSE` for input that isn't
a vector (or a nested list).
