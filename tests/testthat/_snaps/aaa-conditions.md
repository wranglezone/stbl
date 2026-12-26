# .stbl_abort() throws the expected error (#95)

    Code
      .stbl_abort("A message.", "a_subclass")
    Condition <stbl-error-a_subclass>
      Error:
      ! A message.

# .stbl_warn() throws the expected warning (#213)

    Code
      .stbl_warn("A message.", "a_subclass")
    Condition
      Warning:
      A message.

# .stbl_inform() throws the expected message (#213)

    Code
      .stbl_inform("A message.", "a_subclass")
    Message
      A message.

# .stop_cant_convert() throws the expected error (#95, #377)

    Code
      .stop_cant_convert("character", "integer", "my_arg", rlang::current_env())
    Condition <stbl-error-coerce-integer>
      Error:
      ! Can't convert `my_arg` <character> to <integer>.

# .stop_cant_convert() uses additional_msg when provided (#95, #377)

    Code
      .stop_cant_convert("character", "integer", "my_arg", rlang::current_env(),
      additional_msg = c(x = "An extra message."))
    Condition
      Error:
      ! Can't convert `my_arg` <character> to <integer>.
      x An extra message.

# .stop_must() throws the expected error (#95)

    Code
      .stop_must("must be a foo.", "my_arg", rlang::current_env())
    Condition <stbl-error-must>
      Error:
      ! `my_arg` must be a foo.

# .stop_must() handles subclasses (#95)

    Code
      .stop_must("must be a foo.", "my_arg", rlang::current_env(), subclass = "my_custom_class")
    Condition <stbl-error-my_custom_class>
      Error:
      ! `my_arg` must be a foo.

# .stop_must() uses additional_msg when provided (#95)

    Code
      .stop_must("must be a foo.", "my_arg", rlang::current_env(), additional_msg = c(
        `*` = "Some details."))
    Condition
      Error:
      ! `my_arg` must be a foo.
      * Some details.

# .stop_null() throws the expected error (#95)

    Code
      .stop_null("my_arg", rlang::current_env())
    Condition <stbl-error-bad_null>
      Error:
      ! `my_arg` must not be <NULL>.

# .stop_incompatible() throws the expected error (#95, #310, #332, #377)

    Code
      .stop_incompatible(c("a", "b", "c", "d"), "character", integer(), c(FALSE, TRUE,
        FALSE, TRUE), "some reason", "my_arg", rlang::current_env())
    Condition <stbl-error-incompatible_values-integer>
      Error:
      ! `my_arg` <character> must be convertible to <integer>
      x Can't convert some values due to some reason.
      * Locations: 2 and 4
      * Values: "b" and "d"

# .stop_incompatible() passes dots (#95, #310, #332, #377)

    Code
      .stop_incompatible(c("a", "b", "c", "d"), "character", integer(), c(FALSE, TRUE,
        FALSE, TRUE), "some reason", "my_arg", rlang::current_env(), .internal = TRUE)
    Condition <stbl-error-incompatible_values-integer>
      Error:
      ! `my_arg` <character> must be convertible to <integer>
      x Can't convert some values due to some reason.
      * Locations: 2 and 4
      * Values: "b" and "d"
      i This is an internal error that was detected in the stbl package.
        Please report it at <https://github.com/wranglezone/stbl/issues> with a reprex (<https://tidyverse.org/help/>) and the full backtrace.

# .stop_cant_convert() names the target when to_arg is supplied (#377)

    Code
      .stop_cant_convert("character", "integer", "my_arg", rlang::current_env(),
      to_arg = "my_to")
    Condition <stbl-error-coerce-integer>
      Error:
      ! Can't convert `my_arg` <character> to match `my_to` <integer>.

# .stop_incompatible() names the target when to_arg is supplied (#377)

    Code
      .stop_incompatible(c("a", "b"), "character", integer(), c(FALSE, TRUE),
      "some reason", "my_arg", rlang::current_env(), to_arg = "my_to")
    Condition <stbl-error-incompatible_values-integer>
      Error:
      ! Can't convert `my_arg` <character> to match `my_to` <integer>.
      x Can't convert some values due to some reason.
      * Locations: 2
      * Values: "b"

