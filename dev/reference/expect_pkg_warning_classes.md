# Test package warning classes

When you use
[`pkg_warn()`](https://stbl.wrangle.zone/dev/reference/pkg_warn.md) to
signal warnings, you can use this function to test that those warnings
are generated as expected.

## Usage

``` r
expect_pkg_warning_classes(object, package, ...)
```

## Arguments

- object:

  An expression that is expected to throw a warning.

- package:

  (`character(1)`) The name of the package to use in classes.

- ...:

  `(character)` Components of the class name, from least-specific to
  most.

## Value

The warning condition invisibly. Assignments made inside `object` (e.g.
`result <- fn_that_warns()`) are visible to the caller after this
function returns.

## Details

Only the first warning signaled by `object` is checked, and it is
muffled. To check several warnings in order, chain the expectations with
`|>`: each expectation checks and muffles one warning, and passes the
remaining warnings on to the next.

## Examples

``` r
expect_pkg_warning_classes(
  pkg_warn("stbl", "This is a test warning", "test_subclass"),
  "stbl",
  "test_subclass"
)
try(
  expect_pkg_warning_classes(
    pkg_warn("stbl", "This is a test warning", "test_subclass"),
    "stbl",
    "different_subclass"
  )
)
#> Error : Expected `captured` to have class "stbl-warning-different_subclass"/"stbl-warning"/"stbl-condition"/"rlang_warning"/"warning"/"condition".
#> Actual class: "stbl-warning-test_subclass"/"stbl-warning"/"stbl-condition"/"rlang_warning"/"warning"/"condition".

# Check several warnings, in order, by chaining the expectations.
{
  pkg_warn("stbl", "First warning", "first_subclass")
  pkg_warn("stbl", "Second warning", "second_subclass")
} |>
  expect_pkg_warning_classes("stbl", "first_subclass") |>
  expect_pkg_warning_classes("stbl", "second_subclass")
```
