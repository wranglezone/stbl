# Convert seconds to durations

A vectorized equivalent of
[`lubridate::seconds_to_period()`](https://lubridate.tidyverse.org/reference/period_to_seconds.html)
that builds the result directly, which is much faster than lubridate's
slot-by-slot approach. Seconds are broken into days, hours, minutes, and
seconds (never months or years), and the sign applies to every
component.

## Usage

``` r
.seconds_to_period(x)
```

## Arguments

- x:

  `(numeric)` Seconds.

## Value

A
[lubridate::Period](https://lubridate.tidyverse.org/reference/Period-class.html)
vector.
