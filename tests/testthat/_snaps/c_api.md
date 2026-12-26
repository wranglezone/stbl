# .stbl_to() uses x_arg and call when supplied (#369, #377)

    Code
      .stbl_to("a", logical(), x_arg = "my_arg", call = quote(my_fn()))
    Condition <stbl-error-incompatible_values-logical>
      Error in `my_fn()`:
      ! `my_arg` <character> must be convertible to <logical>
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1
      * Values: "a"

# .stbl_to() uses to_arg when supplied (#371, #377)

    Code
      .stbl_to("a", logical(), x_arg = "my_arg", to_arg = "my_to")
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! Can't convert `my_arg` <character> to match `my_to` <logical>.
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1
      * Values: "a"

# .stbl_to() doesn't derive a to_arg when it is NULL (#371, #377)

    Code
      .stbl_to("a", logical(), x_arg = "my_arg")
    Condition <stbl-error-incompatible_values-logical>
      Error:
      ! `my_arg` <character> must be convertible to <logical>
      x Can't convert some values due to unexpected strings (should be 'TRUE', 'FALSE', 'T', 'F', or an integer).
      * Locations: 1
      * Values: "a"

# .stbl_to() rejects a bare function with coerce_function = TRUE (#447)

    Code
      .stbl_to(mean, "", args = list(coerce_function = TRUE))
    Condition <stbl-error-coerce-character>
      Error:
      ! Can't convert `x` <function> to <character>.
      i The C API can't determine the name of a function.
      i Pass a quosure wrapping the function instead.

# .stbl_stabilize() uses x_arg, to_arg, and call when supplied (#458)

    Code
      .stbl_stabilize("a", integer(), x_arg = "my_arg", to_arg = "my_to", call = quote(
        my_fn()))
    Condition <stbl-error-incompatible_values-integer>
      Error in `my_fn()`:
      ! Can't convert `my_arg` <character> to match `my_to` <integer>.
      x Can't convert some values due to non-numeric strings.
      * Locations: 1
      * Values: "a"

