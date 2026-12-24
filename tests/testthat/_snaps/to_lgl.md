# to_lgl() respects allow_null (#21)

    Code
      to_lgl(given, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error:
      ! `given` must not be <NULL>.

---

    Code
      wrapped_to_lgl(given, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error in `wrapped_to_lgl()`:
      ! `val` must not be <NULL>.

# to_lgl() errors for bad characters (#21, #310, #335, #377)

    Code
      to_lgl(letters)
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! `letters` <character> must be convertible to <logical>
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, ..., 25, and 26
      * Values: "a", "b", "c", "d", "e", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", ..., "y", and "z"

---

    Code
      wrapped_to_lgl(letters)
    Condition <stbl-error-incompatible_values-logical>
      Error in `wrapped_to_lgl()`:
      ! `val` <character> must be convertible to <logical>
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, ..., 25, and 26
      * Values: "a", "b", "c", "d", "e", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", ..., "y", and "z"

# to_lgl errors for bad factors (#21, #310, #335, #377)

    Code
      to_lgl(given)
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! `given` <factor> must be convertible to <logical>
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, ..., 25, and 26
      * Values: "a", "b", "c", "d", "e", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", ..., "y", and "z"

---

    Code
      wrapped_to_lgl(given)
    Condition <stbl-error-incompatible_values-logical>
      Error in `wrapped_to_lgl()`:
      ! `val` <factor> must be convertible to <logical>
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, ..., 25, and 26
      * Values: "a", "b", "c", "d", "e", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", ..., "y", and "z"

# to_lgl() works for lists (#21, #273, #310, #377)

    Code
      to_lgl(list(TRUE, 1:5))
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! `list(TRUE, 1:5)` <list> must be convertible to <logical>
      x Can't convert some values due to incompatible element types.
      * Locations: 2
      * Values: "1:5"

# to_lgl() errors for other types (#21, #273, #310, #377)

    Code
      to_lgl(given)
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! `given` <list> must be convertible to <logical>
      x Can't convert some values due to incompatible element types.
      * Locations: 2
      * Values: "1:10"

---

    Code
      wrapped_to_lgl(given)
    Condition <stbl-error-incompatible_values-logical>
      Error in `wrapped_to_lgl()`:
      ! `val` <list> must be convertible to <logical>
      x Can't convert some values due to incompatible element types.
      * Locations: 2
      * Values: "1:10"

---

    Code
      to_lgl(given)
    Condition <stbl-error-coerce-logical>
      Error:
      ! Can't convert `given` <function> to <logical>.

---

    Code
      wrapped_to_lgl(given)
    Condition <stbl-error-coerce-logical>
      Error in `wrapped_to_lgl()`:
      ! Can't convert `val` <function> to <logical>.

# to_lgl_scalar() errors for non-scalars (#32)

    Code
      to_lgl_scalar(given)
    Condition <stbl-error-non_scalar>
      Error:
      ! `given` must be a single <logical>.
      x `given` has 3 values.

---

    Code
      wrapped_to_lgl_scalar(given)
    Condition <stbl-error-non_scalar>
      Error in `wrapped_to_lgl_scalar()`:
      ! `val` must be a single <logical>.
      x `val` has 3 values.

# to_lgl_scalar() errors for bad characters (#32, #310, #335, #377)

    Code
      to_lgl_scalar(given)
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! `given` <character> must be convertible to <logical>
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1
      * Values: "a"

---

    Code
      wrapped_to_lgl_scalar(given)
    Condition <stbl-error-incompatible_values-logical>
      Error in `wrapped_to_lgl_scalar()`:
      ! `val` <character> must be convertible to <logical>
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1
      * Values: "a"

# to_lgl_scalar() respects allow_null (#32, #189)

    Code
      to_lgl_scalar(given)
    Condition <stbl-error-bad_null>
      Error:
      ! `given` must not be <NULL>.

---

    Code
      wrapped_to_lgl_scalar(given)
    Condition <stbl-error-bad_null>
      Error in `wrapped_to_lgl_scalar()`:
      ! `val` must not be <NULL>.

# to_lgl() converts complex with zero imaginary part (#450)

    Code
      to_lgl(given)
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! `given` <complex> must be convertible to <logical>
      x Can't convert some values due to non-zero complex components.
      * Locations: 1
      * Values: "1+1i"

