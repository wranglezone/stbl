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

# to_chr() rejects NULL list elements without dropping them (#451)

    Code
      to_chr(list(NULL, "a"), coerce_function = TRUE)
    Condition <stbl-error-incompatible_values-character>
      Error:
      ! `list(NULL, "a")` <list> must be convertible to <character>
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
      wrapped_to_chr(mean)
    Condition <stbl-error-bad_function>
      Error in `wrapped_to_chr()`:
      ! `val` must not be a <function>.

# to_chr() errors for functions with several names (#451)

    Code
      to_chr(given, coerce_function = TRUE)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `given[[1]]` <builtin> to <character>.
      x The function has more than one name: "base::as.double" and "base::as.numeric".
      i Supply a quosure to choose one, such as `rlang::quo(base::as.double)`.

# to_chr() errors when no name can be found (#451)

    Code
      to_chr(given, coerce_function = TRUE)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `given[[1]]` <function> to <character>.
      i Anonymous functions can't be converted to a string name.
      i No name is bound to this function where it was defined.

# to_chr() rejects quosured functions in lists by default (#451)

    Code
      to_chr(given)
    Condition <stbl-error-incompatible_values-character>
      Error:
      ! `given` <list> must be convertible to <character>
      x Can't convert some values due to incompatible element types.
      * Locations: 1
      * Values: "~mean"

# to_chr() errors for anonymous functions (#251, #377, #393)

    Code
      to_chr(function(x) x, coerce_function = TRUE)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `function(x) x` <function> to <character>.
      i Anonymous functions can't be converted to a string name.

---

    Code
      to_chr(list(function(x) x), coerce_function = TRUE)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `list(function(x) x)[[1]]` <function> to <character>.
      i Anonymous functions can't be converted to a string name.

# to_chr() fails gracefully for weird cases (#22, #273, #310, #377)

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
      to_chr(given)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `given` <data.frame> to <character>.

---

    Code
      to_chr(given)
    Condition <stbl-error-incompatible_values-character>
      Error:
      ! `given` <list> must be convertible to <character>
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

# to_chr_scalar() respects allow_null (#22, #189)

    Code
      to_chr_scalar(given)
    Condition <stbl-error-bad_null>
      Error:
      ! `given` must not be <NULL>.

# to_chr_scalar respects allow_zero_length (#22, #43, #45, #189)

    Code
      to_chr_scalar(given)
    Condition <stbl-error-bad_empty>
      Error:
      ! `given` must be a single <character (non-empty)>.
      x `given` has no values.

# to_chr() errors for types that can't be converted (#377)

    Code
      to_chr(given)
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `given` <environment> to <character>.
      Caused by error in `as.character()`:
      ! cannot coerce type 'environment' to vector of type 'character'

# to_chr() can't name a bare function passed from C (#451)

    Code
      .stbl_to(mean, "", args = list(coerce_function = TRUE))
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `x` <function> to <character>.
      i The C API can't determine the name of a function.
      i Pass a quosure wrapping the function instead.

