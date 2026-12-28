# Check numbers for the date/time `are_*_ish()` family

Numbers convert to dates, date-times, and durations unless
`treat_number_as = "error"`.

## Usage

``` r
.are_number_datetime_ish(x, treat_number_as, call = caller_env())
```

## Arguments

- x:

  The object to stabilize.

- treat_number_as:

  (`character(1)`) How to interpret numeric input: `"seconds"` or
  `"milliseconds"` since the Unix epoch, `"days"` since the Unix epoch,
  or `"error"` to reject numbers. Ignored for non-numeric input.

- call:

  `(environment)` The execution environment to mention as the source of
  error messages.

## Value

A logical vector the same length as `x`.
