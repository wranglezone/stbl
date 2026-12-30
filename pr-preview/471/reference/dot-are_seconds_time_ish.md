# Check whether seconds since midnight are a valid time-of-day

Check whether seconds since midnight are a valid time-of-day

## Usage

``` r
.are_seconds_time_ish(seconds)
```

## Arguments

- seconds:

  `(numeric)` Seconds since midnight.

## Value

A logical vector the same length as `seconds`. `NA` values pass, as in
[`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md).
