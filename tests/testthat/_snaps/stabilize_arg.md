# stabilize_arg() complains about weird args (#11, #58, #99)

    Code
      stabilize_arg(1L, new_arg = "red")
    Condition
      Error:
      ! `...` must be empty.
      x Problematic argument:
      * new_arg = "red"

---

    Code
      wrapped_stabilize_arg(1L, new_arg = "red")
    Condition
      Error in `wrapped_stabilize_arg()`:
      ! `...` must be empty.
      x Problematic argument:
      * new_arg = "red"

# stabilize_arg() rejects NULLs when asked (#11, #58, #99)

    Code
      stabilize_arg(given, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error:
      ! `given` must not be <NULL>.

---

    Code
      wrapped_stabilize_arg(given, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error in `wrapped_stabilize_arg()`:
      ! `val` must not be <NULL>.

# stabilize_arg() checks NAs (#11, #58, #99)

    Code
      stabilize_arg(given, allow_na = FALSE)
    Condition <stbl-error-bad_na>
      Error:
      ! `given` must not contain NA values.
      * NA locations: 4 and 7

---

    Code
      wrapped_stabilize_arg(given, allow_na = FALSE)
    Condition <stbl-error-bad_na>
      Error in `wrapped_stabilize_arg()`:
      ! `val` must not contain NA values.
      * NA locations: 4 and 7

# stabilize_arg() checks size args (#11, #58, #99)

    Code
      stabilize_arg(given, min_size = 2, max_size = 1)
    Condition <stbl-error-size_x_vs_y>
      Error:
      ! `min_size` can't be larger than `max_size`.
      * `min_size` = 2
      * `max_size` = 1

---

    Code
      wrapped_stabilize_arg(given, min_size = 2, max_size = 1)
    Condition <stbl-error-size_x_vs_y>
      Error in `wrapped_stabilize_arg()`:
      ! `min_size` can't be larger than `max_size`.
      * `min_size` = 2
      * `max_size` = 1

# stabilize_arg() checks min_size (#11, #58, #99)

    Code
      stabilize_arg(given, min_size = 11)
    Condition <stbl-error-size_too_small>
      Error:
      ! `given` must have size >= 11.
      x 3 is too small.

---

    Code
      wrapped_stabilize_arg(given, min_size = 11)
    Condition <stbl-error-size_too_small>
      Error in `wrapped_stabilize_arg()`:
      ! `val` must have size >= 11.
      x 3 is too small.

# stabilize_arg() checks max_size (#11, #58)

    Code
      stabilize_arg(given, max_size = 2)
    Condition <stbl-error-size_too_large>
      Error:
      ! `given` must have size <= 2.
      x 3 is too big.

---

    Code
      wrapped_stabilize_arg(given, max_size = 2)
    Condition <stbl-error-size_too_large>
      Error in `wrapped_stabilize_arg()`:
      ! `val` must have size <= 2.
      x 3 is too big.

# stabilize_arg_scalar() errors for non-scalars (#12, #58)

    Code
      stabilize_arg_scalar(given)
    Condition <stbl-error-non_scalar>
      Error:
      ! `given` must be a single <integer>.
      x `given` has 10 values.

---

    Code
      wrapped_stabilize_arg_scalar(given)
    Condition <stbl-error-non_scalar>
      Error in `wrapped_stabilize_arg_scalar()`:
      ! `val` must be a single <integer>.
      x `val` has 10 values.

# stabilize_arg_scalar() respects allow_null (#12, #58, #422)

    Code
      stabilize_arg_scalar(given, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error:
      ! `given` must not be <NULL>.

---

    Code
      wrapped_stabilize_arg_scalar(given, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error in `wrapped_stabilize_arg_scalar()`:
      ! `val` must not be <NULL>.

# stabilize_arg_scalar() errors on weird internal arg values (#12, #58)

    Code
      stabilize_arg_scalar(given, allow_null = c(TRUE, FALSE))
    Condition <stbl-error-non_scalar>
      Error:
      ! `allow_null` must be a single <logical>.
      x `allow_null` has 2 values.

# stabilize_arg() rethrows errors from is.na() (#448)

    Code
      stabilize_arg(x, allow_na = FALSE)
    Condition <stbl-error-cant_check_na>
      Error:
      ! `x` must support checking for `NA` values.
      Caused by error in `is.na.stbl_test_bad_na()`:
      ! No NAs here.

# stabilize_arg() rethrows errors from vec_size() (#448)

    Code
      stabilize_arg(mean, max_size = 1)
    Condition <stbl-error-cant_check_size>
      Error:
      ! `mean` must have a size to check against `min_size` or `max_size`.
      Caused by error in `vctrs::vec_size()`:
      ! `x` must be a vector, not a function.
      i Read our FAQ about scalar types (`?vctrs::faq_error_scalar_type`) to learn more.

# stabilize_arg() rethrows errors from vec_duplicate_id() (#448)

    Code
      stabilize_arg(mean, unique = TRUE)
    Condition <stbl-error-cant_check_unique>
      Error:
      ! `mean` must support checking for duplicate elements.
      Caused by error in `vec_size()`:
      ! `x` must be a vector, not a function.
      i Read our FAQ about scalar types (`?vctrs::faq_error_scalar_type`) to learn more.

