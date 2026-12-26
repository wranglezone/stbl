# to_fct() throws errors for bad levels (#62, #67, #177)

    Code
      to_fct(letters[1:5], levels = c("a", "c"), to_na = "b")
    Condition <stbl-error-fct_levels>
      Error:
      ! Each value of `letters[1:5]` must be in the expected levels.
      i Allowed levels: "a" and "c".
      i Values that are converted to `NA`: "b".
      x Unexpected values: "d" and "e".

---

    Code
      wrapped_to_fct(letters[1:5], levels = c("a", "c"), to_na = "b")
    Condition <stbl-error-fct_levels>
      Error in `wrapped_to_fct()`:
      ! Each value of `val` must be in the expected levels.
      i Allowed levels: "a" and "c".
      i Values that are converted to `NA`: "b".
      x Unexpected values: "d" and "e".

# to_fct() respects allow_null (#62)

    Code
      to_fct(given, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error:
      ! `given` must not be <NULL>.

---

    Code
      wrapped_to_fct(given, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error in `wrapped_to_fct()`:
      ! `val` must not be <NULL>.

# to_fct() works for lists (#64, #273, #310, #377)

    Code
      to_fct(list("a", 1:5))
    Condition <stbl-error-incompatible_values-factor>
      Error:
      ! `list("a", 1:5)` <list> must be convertible to <factor>
      x Can't convert some values due to incompatible element types.
      * Locations: 2
      * Values: "1:5"

# to_fct() errors for things that can't be converted (#62, #273, #310, #377)

    Code
      to_fct(given)
    Condition <stbl-error-coerce-factor>
      Error:
      ! Can't convert `given` <function> to <factor>.
      Caused by error in `unique.default()`:
      ! unique() applies only to vectors

---

    Code
      wrapped_to_fct(given)
    Condition <stbl-error-coerce-factor>
      Error in `wrapped_to_fct()`:
      ! Can't convert `val` <function> to <factor>.
      Caused by error in `unique.default()`:
      ! unique() applies only to vectors

---

    Code
      to_fct(given)
    Condition <stbl-error-coerce-factor>
      Error:
      ! Can't convert `given` <data.frame> to <factor>.
      Caused by error in `xtfrm.data.frame()`:
      ! cannot xtfrm data frames

---

    Code
      wrapped_to_fct(given)
    Condition <stbl-error-coerce-factor>
      Error in `wrapped_to_fct()`:
      ! Can't convert `val` <data.frame> to <factor>.
      Caused by error in `xtfrm.data.frame()`:
      ! cannot xtfrm data frames

---

    Code
      to_fct(given)
    Condition <stbl-error-incompatible_values-factor>
      Error:
      ! `given` <list> must be convertible to <factor>
      x Can't convert some values due to incompatible element types.
      * Locations: 1 and 2
      * Values: "1" and "1:5"

---

    Code
      wrapped_to_fct(given)
    Condition <stbl-error-incompatible_values-factor>
      Error in `wrapped_to_fct()`:
      ! `val` <list> must be convertible to <factor>
      x Can't convert some values due to incompatible element types.
      * Locations: 1 and 2
      * Values: "1" and "1:5"

# to_fct_scalar() provides informative error messages (#62)

    Code
      to_fct_scalar(given)
    Condition <stbl-error-non_scalar>
      Error:
      ! `given` must be a single <factor>.
      x `given` has 26 values.

---

    Code
      wrapped_to_fct_scalar(given)
    Condition <stbl-error-non_scalar>
      Error in `wrapped_to_fct_scalar()`:
      ! `val` must be a single <factor>.
      x `val` has 26 values.

# to_fct_scalar respects allow_zero_length (#62, #43, #45, #189)

    Code
      to_fct_scalar(given)
    Condition <stbl-error-bad_empty>
      Error:
      ! `given` must be a single <factor (non-empty)>.
      x `given` has no values.

# to_fct() errors for ints with unexpected levels (#241)

    Code
      to_fct(given, levels = c("1", "2"))
    Condition <stbl-error-fct_levels>
      Error:
      ! Each value of `<chr>` must be in the expected levels.
      i Allowed levels: "1" and "2".
      x Unexpected values: "3".

---

    Code
      wrapped_to_fct(given, levels = c("1", "2"))
    Condition <stbl-error-fct_levels>
      Error in `wrapped_to_fct()`:
      ! Each value of `<chr>` must be in the expected levels.
      i Allowed levels: "1" and "2".
      x Unexpected values: "3".

