# .find_range_failures() errors for a bad direction (#440)

    Code
      check_it(1)
    Condition
      Error in `check_it()`:
      ! `direction` must be one of "low" or "high", not "middle".

# .check_range() errors for a value below the minimum (#441)

    Code
      check_it(1)
    Condition <stbl-error-outside_range>
      Error in `check_it()`:
      ! `x` must be >= 2.
      x 1 is too low.

---

    Code
      check_it(c(1, 5, 0))
    Condition <stbl-error-outside_range>
      Error in `check_it()`:
      ! `x` must be >= 2.
      i Some values are too low.
      x Locations: 1 and 3
      x Values: 1 and 0

# .check_range() errors for a value above the maximum (#441)

    Code
      check_it(3)
    Condition <stbl-error-outside_range>
      Error in `check_it()`:
      ! `x` must be <= 2.
      x 3 is too high.

# .check_range() errors for exclusive bounds (#441)

    Code
      check_it(c(2, 3, 4))
    Condition <stbl-error-outside_range>
      Error in `check_it()`:
      ! `x` must be > 2.
      i Some values are too low.
      x Location: 1
      x Value: 2
      `x` must be < 4.
      i Some values are too high.
      x Location: 3
      x Value: 4

# .check_range() uses format_value for date-times (#441)

    Code
      check_it(as.POSIXct("2024-01-01", tz = "UTC"))
    Condition <stbl-error-outside_range>
      Error in `check_it()`:
      ! `x` must be >= 2024-02-01 UTC.
      x "2024-01-01 UTC" is too low.

