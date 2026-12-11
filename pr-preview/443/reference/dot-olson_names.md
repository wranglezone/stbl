# Cached time zone names

[`OlsonNames()`](https://rdrr.io/r/base/timezones.html) reads the time
zone database from disk on every call, which takes tens of milliseconds,
so the result is computed once per session.

## Usage

``` r
.olson_names()
```

## Value

A character vector of time zone names.
