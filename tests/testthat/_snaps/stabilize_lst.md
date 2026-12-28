# stabilize_lst() respects .allow_null (#110)

    Code
      stabilize_lst(NULL, .allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error:
      ! `NULL` must not be <NULL>.

---

    Code
      wrapped_stabilize_lst(NULL, .allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error in `wrapped_stabilize_lst()`:
      ! `val` must not be <NULL>.

# stabilize_lst() errors when required named element is missing (#110)

    Code
      stabilize_lst(list(foo = "a"), name = stabilize_chr_scalar)
    Condition <stbl-error-missing_element>
      Error:
      ! `list(foo = "a")` must contain element "name".

---

    Code
      wrapped_stabilize_lst(list(foo = "a"), name = stabilize_chr_scalar)
    Condition <stbl-error-missing_element>
      Error in `wrapped_stabilize_lst()`:
      ! `val` must contain element "name".

# stabilize_lst() errors informatively when element fails validation (#110, #310, #335, #377)

    Code
      stabilize_lst(list(count = "not-an-int"), count = stabilize_int_scalar)
    Condition <stbl-error-incompatible_values-integer>
      Error:
      ! `list(count = "not-an-int")[["count"]]` <character> must be convertible to <integer>
      x Can't convert some values due to non-numeric strings.
      * Locations: 1
      * Values: "not-an-int"

# stabilize_lst() errors on extra named elements by default (#110, #461)

    Code
      stabilize_lst(list(a = 1L, b = 2L))
    Condition <stbl-error-bad_extra_named>
      Error:
      ! `list(a = 1L, b = 2L)` must not contain extra named elements.
      x Extra elements: "a" and "b"

---

    Code
      wrapped_stabilize_lst(list(a = 1L, b = 2L))
    Condition <stbl-error-bad_extra_named>
      Error in `wrapped_stabilize_lst()`:
      ! `val` must not contain extra named elements.
      x Extra elements: "a" and "b"

# stabilize_lst() treats .extra_named = FALSE like the default (forbid) (#281, #461)

    Code
      stabilize_lst(list(a = 1L, b = 2L), .extra_named = FALSE)
    Condition <stbl-error-bad_extra_named>
      Error:
      ! `list(a = 1L, b = 2L)` must not contain extra named elements.
      x Extra elements: "a" and "b"

# stabilize_lst() errors informatively when .extra_named isn't NULL/logical/function (#281, #335, #377, #461)

    Code
      stabilize_lst(list(a = 1L, b = 2L), .extra_named = "yes")
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! `.extra_named` <character> must be convertible to <logical>
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1
      * Values: "yes"

# stabilize_lst() errors on unnamed elements by default (#110, #461)

    Code
      stabilize_lst(list(1L, 2L))
    Condition <stbl-error-bad_extra_unnamed>
      Error:
      ! `list(1L, 2L)` must not contain unnamed elements.
      x Unnamed positions: 1 and 2

---

    Code
      wrapped_stabilize_lst(list(1L, 2L))
    Condition <stbl-error-bad_extra_unnamed>
      Error in `wrapped_stabilize_lst()`:
      ! `val` must not contain unnamed elements.
      x Unnamed positions: 1 and 2

# stabilize_lst() treats .extra_unnamed = FALSE like the default (forbid) (#281, #461)

    Code
      stabilize_lst(list(1L, 2L), .extra_unnamed = FALSE)
    Condition <stbl-error-bad_extra_unnamed>
      Error:
      ! `list(1L, 2L)` must not contain unnamed elements.
      x Unnamed positions: 1 and 2

# stabilize_lst() errors informatively when .extra_unnamed isn't NULL/logical/function (#281, #335, #377)

    Code
      stabilize_lst(list(1L, 2L), .extra_unnamed = "yes")
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! `.extra_unnamed` <character> must be convertible to <logical>
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1
      * Values: "yes"

# stabilize_lst() enforces .min_size (#110, #461)

    Code
      stabilize_lst(list(a = 1L), .extra_named = stabilize_int_scalar, .min_size = 2)
    Condition <stbl-error-size_too_small>
      Error:
      ! `list(a = 1L)` must have size >= 2.
      x 1 is too small.

# stabilize_lst() validates nested lists (#110, #377)

    Code
      stabilize_lst(list(aes = list(x = mtcars, y = "hp")), aes = spec_aes)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `list(aes = list(x = mtcars, y = "hp"))[["aes"]][["x"]]` <data.frame> to <character>.

# stabilize_lst() requires all named specs by default (#279)

    Code
      stabilize_lst(list(a = 1L), a = stabilize_int_scalar, b = stabilize_int_scalar)
    Condition <stbl-error-missing_element>
      Error:
      ! `list(a = 1L)` must contain element "b".

# stabilize_lst() still errors on required elements not in .required (#279, #461)

    Code
      stabilize_lst(list(z = 1L), a = stabilize_int_scalar, b = stabilize_int_scalar,
      .extra_named = TRUE, .required = "a")
    Condition <stbl-error-missing_element>
      Error:
      ! `list(z = 1L)` must contain element "a".

# stabilize_lst() errors on missing required element in unnamed non-empty list (#344)

    Code
      stabilize_lst(list(1L, 2L), a = stabilize_int_scalar)
    Condition <stbl-error-missing_element>
      Error:
      ! `list(1L, 2L)` must contain element "a".

# stabilize_lst() still enforces .min_size on empty .x when .allow_zero_length = TRUE (#344)

    Code
      stabilize_lst(list(), .min_size = 2)
    Condition <stbl-error-size_too_small>
      Error:
      ! `list()` must have size >= 2.
      x 0 is too small.

# stabilize_lst() checks required elements for empty .x when .allow_zero_length = FALSE (#344)

    Code
      stabilize_lst(list(), a = stabilize_int_scalar, .allow_zero_length = FALSE)
    Condition <stbl-error-missing_element>
      Error:
      ! `list()` must contain element "a".

# .check_duplicate_names(): errors on duplicate names by default (#110, #461)

    Code
      stabilize_lst(list(a = 1L, a = 2L), .extra_named = stabilize_int_scalar)
    Condition <stbl-error-duplicate_names>
      Error:
      ! `list(a = 1L, a = 2L)` must not contain duplicate names.
      x Duplicate name: "a"

---

    Code
      wrapped_stabilize_lst(list(a = 1L, a = 2L), .extra_named = stabilize_int_scalar)
    Condition <stbl-error-duplicate_names>
      Error in `wrapped_stabilize_lst()`:
      ! `val` must not contain duplicate names.
      x Duplicate name: "a"

# .check_duplicate_names(): reports all duplicate name groups (#110, #461)

    Code
      stabilize_lst(list(a = 1L, b = 2L, a = 3L, b = 4L), .extra_named = stabilize_int_scalar)
    Condition
      Error:
      ! `list(a = 1L, b = 2L, a = 3L, b = 4L)` must not contain duplicate names.
      x Duplicate names: "a" and "b"

# stabilize_lst() resolves unconditional and conditional .required (#291)

    Code
      spec(list(name = "A", card = 1L), .required = req)
    Condition <stbl-error-missing_element>
      Error in `spec()`:
      ! `x` must contain element "address" when "card" is present.

# stabilize_lst() errors early for unspecced .required with .extra_named = FALSE (#291, #461)

    Code
      stabilize_lst(list(a = 1L), .required = "a", .extra_named = FALSE)
    Condition <stbl-error-bad_required>
      Error:
      ! Every name in the requirements must have a spec in `...` when `.extra_named` is `FALSE`.
      x Missing spec for: "a"
      i Use `NULL` to allow required names without specs.

# stabilize_lst() treats pattern-matched names as known (#292, #461)

    Code
      stabilize_lst(list(S_a = 1L, b = 1L), .patterns = patterns)
    Condition <stbl-error-bad_extra_named>
      Error:
      ! `list(S_a = 1L, b = 1L)` must not contain extra named elements.
      x Extra element: "b"

# stabilize_lst() accepts .to_arg (#459)

    Code
      stabilize_lst(sum, .coerce_function = TRUE, .to_arg = "target")
    Condition <stbl-error-coerce-list>
      Error:
      ! Can't convert `sum` <primitive function> to match `target` <list>.

# stabilize_lst() rejects NA elements with .allow_na = FALSE (#460, #461)

    Code
      stabilize_lst(list(a = NA, b = 1L, c = NA), .extra_named = TRUE, .allow_na = FALSE)
    Condition <stbl-error-bad_na>
      Error:
      ! `list(a = NA, b = 1L, c = NA)` must not contain NA values.
      * NA locations: 1 and 3

