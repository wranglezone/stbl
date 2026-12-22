# to_chr() respects allow_null (#22)

    Code
      to_chr(given, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error:
      ! `given` must not be <NULL>.

---

    Code
      wrapped_to_chr(given, allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error in `wrapped_to_chr()`:
      ! `val` must not be <NULL>.

# to_chr() evaluates non-function quosures before conversion (#451)

    Code
      to_chr(rlang::quo(NULL), allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error:
      ! `rlang::quo(NULL)` must not be <NULL>.

# to_chr() rejects NULL list elements without dropping them (#451)

    Code
      to_chr(list(NULL, "a"), coerce_function = TRUE)
    Condition <stbl-error-incompatible_values-character>
      Error:
      ! `list(NULL, "a")` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 1
      * Values: "NULL"

---

    Code
      to_chr(list(rlang::quo(NULL), "a"), coerce_function = TRUE)
    Condition <stbl-error-incompatible_values-character>
      Error:
      ! `list(rlang::quo(NULL), "a")` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 1
      * Values: "NULL"

# to_chr() rejects functions by default (#393)

    Code
      to_chr(mean)
    Condition <stbl-error-bad_function>
      Error:
      ! `mean` must not be a <function>.

---

    Code
      to_chr_scalar(mean)
    Condition <stbl-error-bad_function>
      Error:
      ! `mean` must not be a <function>.

---

    Code
      stabilize_chr(mean)
    Condition <stbl-error-bad_function>
      Error:
      ! `mean` must not be a <function>.

---

    Code
      stabilize_chr_scalar(mean)
    Condition <stbl-error-bad_function>
      Error:
      ! `mean` must not be a <function>.

---

    Code
      wrapped_to_chr(mean)
    Condition <stbl-error-bad_function>
      Error in `wrapped_to_chr()`:
      ! `val` must not be a <function>.

---

    Code
      to_chr(function(x) x)
    Condition <stbl-error-bad_function>
      Error:
      ! `function(x) x` must not be a <function>.

# to_chr() converts functions inside lists when allowed (#451)

    Code
      to_chr(list(function(x) x), coerce_function = TRUE)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `list(function(x) x)` <function> to <character>.
      i Anonymous functions can't be converted to a string name.

# to_chr() errors for anonymous functions (#251, #377, #393)

    Code
      to_chr(function(x) x, coerce_function = TRUE)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `function(x) x` <function> to <character>.
      i Anonymous functions can't be converted to a string name.

# to_chr() fails gracefully for weird cases (#22, #273, #310, #377)

    Code
      to_chr(given)
    Condition <stbl-error-incompatible_values-character>
      Error:
      ! `given` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 1
      * Values: "function (x, ...) UseMethod(\"mean\")"

---

    Code
      wrapped_to_chr(given)
    Condition <stbl-error-incompatible_values-character>
      Error in `wrapped_to_chr()`:
      ! `val` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 1
      * Values: "function (x, ...) UseMethod(\"mean\")"

---

    Code
      to_chr(given)
    Condition <stbl-error-incompatible_values-character>
      Error:
      ! `given` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 2
      * Values: "function (x, ...) UseMethod(\"mean\")"

---

    Code
      wrapped_to_chr(given)
    Condition <stbl-error-incompatible_values-character>
      Error in `wrapped_to_chr()`:
      ! `val` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 2
      * Values: "function (x, ...) UseMethod(\"mean\")"

---

    Code
      to_chr(given)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `given` <data.frame> to <character>.

---

    Code
      wrapped_to_chr(given)
    Condition <stbl-error-coerce-character>
      Error in `wrapped_to_chr()`:
      ! Can't convert `val` <data.frame> to <character>.

---

    Code
      to_chr(given)
    Condition <stbl-error-incompatible_values-character>
      Error:
      ! `given` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 2
      * Values: "1:5"

---

    Code
      wrapped_to_chr(given)
    Condition <stbl-error-incompatible_values-character>
      Error in `wrapped_to_chr()`:
      ! `val` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 2
      * Values: "1:5"

# to_chr_scalar() errors for non-scalars (#22)

    Code
      to_chr_scalar(given)
    Condition <stbl-error-non_scalar>
      Error:
      ! `given` must be a single <character>.
      x `given` has 26 values.

---

    Code
      wrapped_to_chr_scalar(given)
    Condition <stbl-error-non_scalar>
      Error in `wrapped_to_chr_scalar()`:
      ! `val` must be a single <character>.
      x `val` has 26 values.

# to_chr_scalar() errors for unconvertible types (#22, #273, #310, #377)

    Code
      to_chr_scalar(given)
    Condition <stbl-error-incompatible_values-character>
      Error:
      ! `given` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 1
      * Values: "1:10"

---

    Code
      wrapped_to_chr_scalar(given)
    Condition <stbl-error-incompatible_values-character>
      Error in `wrapped_to_chr_scalar()`:
      ! `val` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 1
      * Values: "1:10"

# to_chr_scalar() respects allow_null (#22, #189)

    Code
      to_chr_scalar(given)
    Condition <stbl-error-bad_null>
      Error:
      ! `given` must not be <NULL>.

---

    Code
      wrapped_to_chr_scalar(given)
    Condition <stbl-error-bad_null>
      Error in `wrapped_to_chr_scalar()`:
      ! `val` must not be <NULL>.

# to_chr_scalar respects allow_zero_length (#22, #43, #45, #189)

    Code
      to_chr_scalar(given)
    Condition <stbl-error-bad_empty>
      Error:
      ! `given` must be a single <character (non-empty)>.
      x `given` has no values.

# to_chr() formats conditions with full class hierarchy (#258, #377)

    Code
      cat(to_chr(stbl_abort_cnd), "\n", sep = "")
    Output
      <stbl-error-a_subclass/stbl-error/stbl-condition/rlang_error/error/condition>
      A message.
    Code
      cat(to_chr(cant_convert_cnd), "\n", sep = "")
    Output
      <stbl-error-coerce-integer/stbl-error-coerce/stbl-error/stbl-condition/rlang_error/error/condition>
      Can't convert `x` <character> to <integer>.
    Code
      cat(to_chr(warning_cnd), "\n", sep = "")
    Output
      <simpleWarning/warning/condition>
      heads up

# to_chr() errors for types that can't be converted (#377)

    Code
      to_chr(given)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `given` <environment> to <character>.

---

    Code
      wrapped_to_chr(given)
    Condition <stbl-error-coerce-character>
      Error in `wrapped_to_chr()`:
      ! Can't convert `val` <environment> to <character>.

