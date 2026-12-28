# .check_na() works (#95)

    Code
      .check_na(c(1, NA), allow_na = FALSE)
    Condition <stbl-error-bad_na>
      Error:
      ! `c(1, NA)` must not contain NA values.
      * NA locations: 2

# .check_size() works (#95)

    Code
      .check_size(1:5, 6, 10)
    Condition <stbl-error-size_too_small>
      Error:
      ! `1:5` must have size >= 6.
      x 5 is too small.

---

    Code
      .check_size(1:5, 1, 4)
    Condition <stbl-error-size_too_large>
      Error:
      ! `1:5` must have size <= 4.
      x 5 is too big.

# .check_allowed_values() works (#282)

    Code
      .check_allowed_values(c("a", "b", "z"), c("a", "b", "c"))
    Condition <stbl-error-allowed_values>
      Error:
      ! `c("a", "b", "z")` must be one of the allowed values.
      i Allowed values: "a", "b", and "c".
      x Unexpected location: 3
      x Unexpected value: "z".

# .check_scalar() works (#95, #422)

    Code
      .check_scalar(1:2)
    Condition <stbl-error-non_scalar>
      Error:
      ! `1:2` must be a single <integer>.
      x `1:2` has 2 values.

---

    Code
      .check_scalar(NULL, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error:
      ! `NULL` must not be <NULL>.

---

    Code
      .check_scalar(character(), allow_zero_length = FALSE)
    Condition <stbl-error-bad_empty>
      Error:
      ! `character()` must be a single <character (non-empty)>.
      x `character()` has no values.

# .check_x_no_more_than_y() works (#95)

    Code
      .check_x_no_more_than_y(2, 1)
    Condition <stbl-error-size_x_vs_y>
      Error:
      ! `2` can't be larger than `1`.
      * `2` = 2
      * `1` = 1

# .check_conversion_failures() works (#310, #332, #377)

    Code
      .check_conversion_failures(x = c("a", "b", "c", "d"), failures = failures,
      x_class = "character", to = logical(), due_to = "incompatible values", x_arg = "test_arg",
      call = rlang::current_env())
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! `test_arg` <character> must be convertible to <logical>
      x Can't convert some values due to incompatible values.
      * Locations: 2 and 4
      * Values: "b" and "d"

# .check_all_named() works (#203)

    Code
      .check_all_named(list(1, 2))
    Condition <stbl-error-bad_named>
      Error:
      ! `list(1, 2)` must have all elements named.

# .check_not_jagged() works (#203, #377)

    Code
      .check_not_jagged(list(a = 1:3, b = 1:2))
    Condition <stbl-error-jagged>
      Error:
      ! Can't convert `list(a = 1:3, b = 1:2)` <list> to <data.frame>.
      i All list elements must have length 3 or 1.
      x Short elements: b = 2.

# .check_multiple_of() works (#283)

    Code
      .check_multiple_of(c(2, 3, 6), 2)
    Condition <stbl-error-not_multiple>
      Error:
      ! `c(2, 3, 6)` must be a multiple of 2.
      x Unexpected location: 2
      x Unexpected value: "3".

# .check_multiple_of() rejects a non-positive multiple_of (#283)

    Code
      .check_multiple_of(c(2, 4), 0)
    Condition <stbl-error-bad_multiple_of>
      Error:
      ! `multiple_of` must be positive.
      x `multiple_of` = 0.

---

    Code
      .check_multiple_of(c(2, 4), -2)
    Condition <stbl-error-bad_multiple_of>
      Error:
      ! `multiple_of` must be positive.
      x `multiple_of` = -2.

# .check_named() handles TRUE and FALSE (#8)

    Code
      .check_named(1:2, TRUE)
    Condition <stbl-error-bad_named>
      Error:
      ! `1:2` must be named.
      x Every element must have a non-empty name.

---

    Code
      .check_named(c(a = 1, 2), TRUE)
    Condition <stbl-error-bad_named>
      Error:
      ! `c(a = 1, 2)` must be named.
      x Every element must have a non-empty name.

---

    Code
      .check_named(c(a = 1, 2), FALSE)
    Condition <stbl-error-bad_named>
      Error:
      ! `c(a = 1, 2)` must not be named.

# .check_named() checks names against a character vector (#8)

    Code
      .check_named(c(a = 1, c = 2), c("a", "b"))
    Condition <stbl-error-allowed_names>
      Error:
      ! `c(a = 1, c = 2)` must have names from the allowed set.
      i Allowed names: "a" and "b".
      x Unexpected location: 2
      x Unexpected name: "c".

---

    Code
      .check_named(1:2, c("a", "b"))
    Condition <stbl-error-bad_named>
      Error:
      ! `1:2` must be named.
      x Every element must have a non-empty name.

# .check_named() applies a spec to the names (#8)

    Code
      .check_named(c(a = 1, B = 2), spec)
    Condition <stbl-error-regex_mismatch>
      Error:
      ! `names(c(a = 1, B = 2))` must match the regex pattern "^[a-z]+$"
      x Some values fail the check.
      x Location: 2
      x Value: B

---

    Code
      .check_named(1:2, spec)
    Condition <stbl-error-bad_named>
      Error:
      ! `1:2` must be named.
      x Every element must have a non-empty name.

# .check_required_names() checks for required names (#26)

    Code
      .check_required_names(given, c("a", "c"))
    Condition <stbl-error-missing_element>
      Error:
      ! `given` must contain name "c".

# .check_na() reports data frame NA locations by column and row (#460)

    Code
      .check_na(df, allow_na = FALSE)
    Condition <stbl-error-bad_na>
      Error:
      ! `df` must not contain NA values.
      * Column "a": row 2 and 3
      * Column "b": row 3

