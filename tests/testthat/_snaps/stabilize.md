# stabilize() names both sides in conversion errors (#448)

    Code
      stabilize("a", proto)
    Condition <stbl-error-incompatible_values-integer>
      Error:
      ! Can't convert `"a"` <character> to match `proto` <integer>.
      x Can't convert some values due to non-numeric strings.
      * Locations: 1
      * Values: "a"

# stabilize_*() functions accept to_arg (#448)

    Code
      stabilize_int("a", to_arg = "target")
    Condition <stbl-error-incompatible_values-integer>
      Error:
      ! Can't convert `"a"` <character> to match `target` <integer>.
      x Can't convert some values due to non-numeric strings.
      * Locations: 1
      * Values: "a"

---

    Code
      stabilize_chr(mean, to_arg = "target")
    Condition <stbl-error-bad_function>
      Error:
      ! `mean` must not be a <function>.

# stabilize() checks function targets with stabilize_arg() (#448)

    Code
      stabilize("mean", mean, max_size = 1)
    Condition <stbl-error-cant_check_size>
      Error:
      ! `"mean"` must have a size to check against `min_size` or `max_size`.
      Caused by error in `vctrs::vec_size()`:
      ! `x` must be a vector, not a function.
      i Read our FAQ about scalar types (`?vctrs::faq_error_scalar_type`) to learn more.

---

    Code
      stabilize("mean", mean, unique = TRUE)
    Condition <stbl-error-cant_check_unique>
      Error:
      ! `"mean"` must support checking for duplicate elements.
      Caused by error in `vec_size()`:
      ! `x` must be a vector, not a function.
      i Read our FAQ about scalar types (`?vctrs::faq_error_scalar_type`) to learn more.

# stabilize() names both sides in list conversion errors (#459)

    Code
      stabilize(sum, proto, .coerce_function = TRUE)
    Condition <stbl-error-coerce-list>
      Error:
      ! Can't convert `sum` <primitive function> to match `proto` <list>.

---

    Code
      stabilize(sum, proto)
    Condition <stbl-error-coerce-data.frame>
      Error:
      ! Can't convert `sum` <builtin> to match `proto` <data.frame>.

