# Reinterpret wall-clock readings as local time in a time zone

Reinterpret wall-clock readings as local time in a time zone

## Usage

``` r
.wall_clock_to_instant(secs, tz)
```

## Arguments

- secs:

  `(numeric)` Seconds since the epoch, where each value is the
  wall-clock reading (date and time of day) to interpret as if it were
  in UTC.

- tz:

  `(character(1))` A validated time zone.

## Value

A numeric vector of seconds since the epoch for the same wall-clock
readings in `tz`; `NA` for readings that don't exist in `tz`.
