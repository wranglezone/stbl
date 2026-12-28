# stabilize_df() respects .allow_null (#142)

    Code
      stabilize_df(NULL, .allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error:
      ! `NULL` must not be <NULL>.

---

    Code
      wrapped_stabilize_df(NULL, .allow_null = FALSE)
    Condition <stbl-error-bad_null>
      Error in `wrapped_stabilize_df()`:
      ! `val` must not be <NULL>.

# stabilize_df() errors for non-convertible input (#142, #377)

    Code
      stabilize_df("not a data frame")
    Condition <stbl-error-coerce-data.frame>
      Error:
      ! Can't convert `"not a data frame"` <character> to <data.frame>.

---

    Code
      wrapped_stabilize_df(mean)
    Condition <stbl-error-coerce-data.frame>
      Error in `wrapped_stabilize_df()`:
      ! Can't convert `val` <function> to <data.frame>.

# stabilize_df() errors when required column is missing (#142)

    Code
      stabilize_df(data.frame(foo = "a"), name = stabilize_chr)
    Condition <stbl-error-missing_element>
      Error:
      ! `data.frame(foo = "a")` must contain column "name".

# stabilize_df() checks required columns for zero-column .x when .allow_zero_length = FALSE (#344)

    Code
      stabilize_df(data.frame(), name = stabilize_chr, .allow_zero_length = FALSE)
    Condition <stbl-error-missing_element>
      Error:
      ! `data.frame()` must contain column "name".

# stabilize_df() errors informatively when column fails validation (#142, #310, #335, #377)

    Code
      stabilize_df(data.frame(count = "not-an-int"), count = stabilize_int)
    Condition <stbl-error-incompatible_values-integer>
      Error:
      ! `data.frame(count = "not-an-int")[["count"]]` <character> must be convertible to <integer>
      x Can't convert some values due to non-numeric strings.
      * Locations: 1
      * Values: "not-an-int"

# stabilize_df() errors on extra columns by default (#142, #461)

    Code
      stabilize_df(data.frame(a = 1L, b = 2L), a = stabilize_int)
    Condition <stbl-error-bad_extra_named>
      Error:
      ! `data.frame(a = 1L, b = 2L)` must not contain extra named elements.
      x Extra element: "b"

# stabilize_df() validates extra columns with .extra_cols (#142, #310, #335, #377)

    Code
      stabilize_df(data.frame(a = 1L, b = "not-int"), a = stabilize_int, .extra_cols = stabilize_int)
    Condition <stbl-error-incompatible_values-integer>
      Error:
      ! `data.frame(a = 1L, b = "not-int")[["b"]]` <character> must be convertible to <integer>
      x Can't convert some values due to non-numeric strings.
      * Locations: 1
      * Values: "not-int"

# stabilize_df() enforces .min_rows (snapshot) (#142)

    Code
      stabilize_df(mtcars[0, ], .min_rows = 1, .extra_cols = assert_present)
    Condition <stbl-error-too_few_rows>
      Error:
      ! `mtcars[0, ]` must have at least 1 row.
      x 0 is too few.

# stabilize_df() enforces .max_rows (snapshot) (#142)

    Code
      stabilize_df(mtcars, .max_rows = 5, .extra_cols = assert_present)
    Condition <stbl-error-too_many_rows>
      Error:
      ! `mtcars` must have at most 5 rows.
      x 32 is too many.

# stabilize_df() enforces .col_names (snapshot) (#142)

    Code
      stabilize_df(data.frame(a = 1L), .col_names = c("a", "b"), .extra_cols = assert_present)
    Condition <stbl-error-missing_cols>
      Error:
      ! `data.frame(a = 1L)` must contain column "b".

# stabilize_df() with unnamed specs errors informatively (#142)

    Code
      stabilize_df(data.frame(a = 1L), stabilize_int)
    Condition <stbl-error-unnamed_spec>
      Error:
      ! All elements passed via `...` must be named.
      i Each name corresponds to a required element in the list.

# stabilize_df() supports conditional .required (#291)

    Code
      stabilize_df(given, name = stabilize_chr, card = stabilize_int, address = stabilize_chr,
        .required = list("name", card = "address"))
    Condition <stbl-error-missing_element>
      Error:
      ! `given` must contain column "address" when "card" is present.

# stabilize_df() accepts .to_arg (#459)

    Code
      stabilize_df(sum, .to_arg = "target")
    Condition <stbl-error-coerce-data.frame>
      Error:
      ! Can't convert `sum` <builtin> to match `target` <data.frame>.

# stabilize_df() checks for distinct rows with .unique (#448)

    Code
      stabilize_df(data.frame(a = c("1", "01")), a = stabilize_int, .unique = TRUE)
    Condition <stbl-error-duplicate_elements>
      Error:
      ! `data.frame(a = c("1", "01"))` must contain unique elements.
      x Duplicate location: 2

