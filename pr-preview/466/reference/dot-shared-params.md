# Shared parameters

These parameters are used in multiple functions. They are defined here
to make them easier to import and to find.

## Arguments

- ...:

  Arguments passed to methods.

- accepted_datetime_formats:

  (`character`)
  [`strptime()`](https://rdrr.io/r/base/strptime.html)-style format
  strings to try, in order, when parsing a character `x`. The first
  format that parses every non-`NA` element of `x` is used; if none do,
  the result (and any error) is based on the first format tried. The
  `stabilize_*()` functions default to
  [`locale_datetime_formats()`](https://stbl.wrangle.zone/dev/reference/locale_datetime_formats.md),
  which starts with the unambiguous RFC 3339 shape (`"%Y-%m-%d"`,
  optionally with a time-of-day component) before falling back to the
  current locale's conventional date order.
  [`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md)
  defaults to `"%Y-%m-%d"`, and
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md)
  defaults to `NULL` (strict RFC 3339 `date-time` parsing).

- additional_class:

  (`character`) Additional classes to prepend to the error class list.
  Useful for the `class` argument of
  [`testthat::expect_error()`](https://testthat.r-lib.org/reference/expect_error.html).

- allow_duplicate_names:

  (`logical(1)`) Should `x` be allowed to have duplicate names?

- allow_na:

  (`logical(1)`) Are NA values ok?

- allowed_values:

  A vector of permitted values (converted to the target type). `NULL`
  (default) skips the check. `NA` values in `x` are permitted
  independently of `allowed_values`, subject to `allow_na`.

- allow_null:

  (`logical(1)`) Is NULL an acceptable value?

- allow_zero_length:

  (`logical(1)`) Are zero-length vectors acceptable?

- are_cls_ish_fn:

  The `are_*_ish` function to apply to each element.

- call:

  `(environment)` The execution environment to mention as the source of
  error messages.

- convert_fn:

  `(function)` The `as.*()` function to use for conversion.

- check_cls_value_fn:

  `(function)` A function to check the values of `x` after conversion.

- check_cls_value_fn_args:

  `(list)` A list of additional arguments to pass to
  `check_cls_value_fn()`.

- coerce_character:

  (`logical(1)`) Should character vectors such as "1" and "2.0" be
  considered numeric-ish?

- coerce_factor:

  (`logical(1)`) Should factors with values such as "1" and "2.0" be
  considered numeric-ish? Note that this package uses the character
  value from the factor, while
  [`as.integer()`](https://rdrr.io/r/base/integer.html) and
  [`as.double()`](https://rdrr.io/r/base/double.html) use the integer
  index of the factor.

- coerce_function:

  (`logical(1)`) Should functions be converted?

- depth:

  (`integer(1)`) Current recursion depth. Do not manually set this
  parameter.

- due_to:

  (`character(1)`) A string describing the reason for the failure.

- exclusive_max_value:

  (`numeric(1)`) Similar to `max_value`, but `x` must be strictly less
  than this value (`<`, not `<=`). `NULL` (default) values are not
  checked.

- exclusive_min_value:

  (`numeric(1)`) Similar to `max_value`, but `x` must be strictly
  greater than this value (`>`, not `>=`). `NULL` (default) values are
  not checked.

- failures:

  `(logical)` A logical vector indicating which elements failed.

- is_rlang_cls_scalar:

  `(function)` An `is_scalar_*()` function from rlang, used for a fast
  path if `x` is already the right type.

- levels:

  `(character)` The desired factor levels. For factors, a vector's
  `levels` play the same role that `allowed_values` plays for other
  types: they restrict `x` to a fixed set of permitted values.

- max_characters:

  (`integer(1)`) Maximum number of characters allowed in each element.

- max_levels:

  (`numeric(1)`) Maximum number of distinct non-`NA` values allowed
  across the whole vector after applying `to_na`.

- max_size:

  (`integer(1)`) The maximum size of the object. Object size will be
  tested using
  [`vctrs::vec_size()`](https://vctrs.r-lib.org/reference/vec_size.html).

- max_value:

  (`numeric(1)`) The highest allowed value for `x`. If `NULL` (default)
  values are not checked.

- message_env:

  (`environment`) The execution environment to use to evaluate variables
  in error messages.

- min_characters:

  (`integer(1)`) Minimum number of characters allowed in each element.

- min_size:

  (`integer(1)`) The minimum size of the object. Object size will be
  tested using
  [`vctrs::vec_size()`](https://vctrs.r-lib.org/reference/vec_size.html).

- min_value:

  (`numeric(1)`) The lowest allowed value for `x`. If `NULL` (default)
  values are not checked.

- multiple_of:

  (`numeric(1)`, positive) `x` must be an integer multiple of this
  value. `NULL` (default) skips the check. For doubles, a small relative
  tolerance is applied to avoid floating-point false negatives.

- package:

  (`character(1)`) The name of the package to use in classes.

- named:

  Controls the names of `x`. `NULL` (default), `NA`, or `character(0)`
  skip the check. `TRUE` requires every element to have a non-empty
  name; `FALSE` requires that no elements are named. A character vector
  (or factor) requires `x` to be named, with every name in the vector. A
  single stabilizer or conversion function (such as
  [`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md),
  a `to_*` function, or the result of
  [`specify_chr()`](https://stbl.wrangle.zone/dev/reference/specify_chr.md))
  requires `x` to be named and is applied to `names(x)`, so every name
  must satisfy it.

- ordered:

  (`logical(1)`) Should the result be an ordered factor?

- parent:

  A parent condition, as you might create during a
  [`rlang::try_fetch()`](https://rlang.r-lib.org/reference/try_fetch.html).
  See [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html)
  for additional information.

- regex:

  `(character, list, or stringr_pattern)` One or more optional regular
  expressions to test against the values of `x`. This can be a character
  vector, a list of character vectors, or a pattern object from the
  {stringr} package (e.g., `stringr::fixed("a.b")`). The default error
  message for non-matching values will include the pattern itself (see
  [`regex_must_match()`](https://stbl.wrangle.zone/dev/reference/regex_must_match.md)).
  To provide a custom message, supply a named character vector where the
  value is the regex pattern and the name is the message that should be
  displayed. To check that a pattern is *not* matched, attach a `negate`
  attribute set to `TRUE`. If a complex regex pattern throws an error,
  try installing the stringi package.

- simplify:

  (`logical(1)`) Should per-element results be combined into a single
  atomic vector when possible (every result has size 1 and shares a
  common type)? If `FALSE`, a list is always returned.

- required:

  `(character or list)` Names that must be present in `x`. A list can
  express conditional requirements (see
  [`stabilize_names()`](https://stbl.wrangle.zone/dev/reference/stabilize_names.md)).

- spec:

  `(function)` A single stabilizer or conversion function, such as a
  `to_*` function
  ([`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md),
  etc.), a `stabilize_*` function
  ([`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md),
  etc.), or a function produced by a `specify_*()` call
  ([`specify_chr()`](https://stbl.wrangle.zone/dev/reference/specify_chr.md),
  etc.). Applied independently to each element of `x`.

- to:

  The target object for the conversion.

- to_arg:

  (`character(1)` or `NULL`) The name of the object that `x` is being
  converted to match, for use in error messages. When `NULL`, error
  messages describe only `x`. When supplied, conversion failure messages
  name both `x_arg` and `to_arg`.

- to_class:

  (`character(1)`) The name of the class to convert to.

- to_cls_args:

  `(list)` A list of additional arguments to pass to `to_cls_fn()`.

- to_cls_fn:

  `(function)` The `to_*()` function to use for conversion.

- to_cls_scalar_args:

  `(list)` A list of additional arguments to pass to
  `to_cls_scalar_fn()`.

- to_cls_scalar_fn:

  `(function)` The `to_*_scalar()` function to use for conversion.

- to_na:

  `(character)` Values to convert to `NA`.

- to_type_obj:

  An empty object of the target type (e.g.,
  [`integer()`](https://rdrr.io/r/base/integer.html)).

- treat_number_as:

  (`character(1)`) How to interpret numeric input: `"seconds"` or
  `"milliseconds"` since the Unix epoch, `"days"` since the Unix epoch,
  or `"error"` to reject numbers. Ignored for non-numeric input.

- tz:

  (`character(1)`) The time zone to normalize `x` to. Must be a value
  from [`OlsonNames()`](https://rdrr.io/r/base/timezones.html) or `""`,
  which is replaced by the name of your local time zone (as reported by
  [`Sys.timezone()`](https://rdrr.io/r/base/timezones.html)) so that the
  result always names its time zone. To use the time zone of an existing
  object, or your local time zone if it doesn't have one, use
  `tz = resolve_tz(x)` (see
  [`resolve_tz()`](https://stbl.wrangle.zone/dev/reference/resolve_tz.md)).

- unique:

  (`logical(1)`) Should all elements in `x` be distinct?

- x:

  The object to stabilize.

- x_arg:

  (`character(1)`) The name of the object being stabilized to use in
  error messages. The automatic value will work in most cases, or pass
  it through from higher-level functions to make error messages clearer
  in unexported functions.

- x_class:

  (`character(1)`) The class name of the object being stabilized to use
  in error messages. Use this if you remove a special class from the
  object before checking its conversion, but want the error message to
  match the original class.
