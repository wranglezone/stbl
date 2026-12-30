# Build the C API section of the `use_stbl_c()` documentation

The documentation of each routine comes from the doxygen-style comments
in `inst/include/stbl.h`, so the documentation and the header can't
drift apart. This function is evaluated by roxygen2 (with `@eval`) when
the documentation is built.

## Usage

``` r
.c_api_docs()
```

## Value

(`character`) Roxygen lines.
