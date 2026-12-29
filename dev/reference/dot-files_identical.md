# Check whether pairs of files have identical content

Check whether pairs of files have identical content

## Usage

``` r
.files_identical(a, b)
```

## Arguments

- a, b:

  (`character`) Paths of the same length. Elements of `b` that don't
  exist are never identical.

## Value

(`logical`) `TRUE` for each pair with identical content. Line endings
are ignored, because git may change them.
