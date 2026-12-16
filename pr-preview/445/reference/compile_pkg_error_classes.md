# Compile an error class chain

Builds the class vector for an error from a package name and a series of
subclass components. This is the vector that
[`pkg_abort()`](https://stbl.wrangle.zone/dev/reference/pkg_abort.md)
uses, and that
[`expect_pkg_error_classes()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_error_classes.md)
expects.

## Usage

``` r
compile_pkg_error_classes(package, ...)
```

## Arguments

- package:

  (`character(1)`) The name of the package to use in classes.

- ...:

  `(character)` Components of the class name, from least-specific to
  most.

## Value

A character vector of classes, from most to least specific.

## Examples

``` r
compile_pkg_error_classes("mypkg", "bad_widget")
#> [1] "mypkg-error-bad_widget" "mypkg-error"            "mypkg-condition"       
compile_pkg_error_classes("mypkg", "bad_widget", "too_big")
#> [1] "mypkg-error-bad_widget-too_big" "mypkg-error-bad_widget"        
#> [3] "mypkg-error"                    "mypkg-condition"               
```
