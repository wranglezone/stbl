# Convert a value to a target type with additional checks

`stabilize()` converts `x` to the type of `.to` and checks the result,
dispatching on the class of `.to` to the appropriate `stabilize_*()`
function. Compared to
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md), it checks more
details, but is slower. `stabilise()` is a synonym of `stabilize()`.

## Usage

``` r
stabilize(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

stabilise(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'character'
stabilize(
  x,
  .to,
  ...,
  coerce_function = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'double'
stabilize(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'integer'
stabilize(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'logical'
stabilize(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'factor'
stabilize(
  x,
  .to,
  ...,
  levels = NULL,
  ordered = is.ordered(x) || is.ordered(.to),
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'Date'
stabilize(
  x,
  .to,
  ...,
  tz = resolve_tz(.to),
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'POSIXct'
stabilize(
  x,
  .to,
  ...,
  tz = resolve_tz(.to),
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'hms'
stabilize(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'Period'
stabilize(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'list'
stabilize(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'data.frame'
stabilize(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'array'
stabilize(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class '`NULL`'
stabilize(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# Default S3 method
stabilize(
  x,
  .to,
  ...,
  allow_null = TRUE,
  allow_na = TRUE,
  named = NULL,
  min_size = NULL,
  max_size = NULL,
  unique = FALSE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)
```

## Arguments

- x:

  The object to stabilize.

- .to:

  A prototype that determines the target type (e.g.,
  [`integer()`](https://rdrr.io/r/base/integer.html),
  `factor(levels = c("a", "b"))`).

- ...:

  Arguments for converting and checking `x`, which depend on `.to`. See
  Details.

- allow_null:

  (`logical(1)`) Is NULL an acceptable value?

- allow_na:

  (`logical(1)`) Are NA values ok? Ignored when `.to` is `NULL`.

- named:

  Controls the names of `x`, as in
  [`stabilize_arg()`](https://stbl.wrangle.zone/dev/reference/stabilize_arg.md).
  For data frame targets, these are the column names. For list targets,
  it is instead passed to the `.named` argument of
  [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md),
  which controls which elements without their own specification are
  allowed (for example, `TRUE` allows any, rather than requiring names).

- min_size:

  (`integer(1)`) The minimum size of `x`, as measured by
  [`vctrs::vec_size()`](https://vctrs.r-lib.org/reference/vec_size.html).

- max_size:

  (`integer(1)`) The maximum size of `x`, as measured by
  [`vctrs::vec_size()`](https://vctrs.r-lib.org/reference/vec_size.html).

- unique:

  (`logical(1)`) Should all elements in `x` be distinct? For data frame
  targets, rows must be distinct.

- x_arg:

  (`character(1)`) The name of the object being stabilized to use in
  error messages. The automatic value will work in most cases, or pass
  it through from higher-level functions to make error messages clearer
  in unexported functions.

- to_arg:

  (`character(1)` or `NULL`) The name of the object that `x` is being
  converted to match, for use in error messages. When `NULL`, error
  messages describe only `x`. When supplied, conversion failure messages
  name both `x_arg` and `to_arg`.

- call:

  `(environment)` The execution environment to mention as the source of
  error messages.

- x_class:

  (`character(1)`) The class name of the object being stabilized to use
  in error messages. Use this if you remove a special class from the
  object before checking its conversion, but want the error message to
  match the original class.

- coerce_function:

  (`logical(1)`) Should functions be converted?

- levels:

  `(character)` The desired factor levels. For factors, a vector's
  `levels` play the same role that `allowed_values` plays for other
  types: they restrict `x` to a fixed set of permitted values.

- ordered:

  (`logical(1)`) Should the result be an ordered factor?

- tz:

  (`character(1)`) The time zone to use when `.to` is a
  [base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html) or
  [base::Date](https://rdrr.io/r/base/Dates.html). Must be a value from
  [`OlsonNames()`](https://rdrr.io/r/base/timezones.html) or `""` (your
  local time zone). Defaults to the time zone of `.to`, or your local
  time zone if `.to` doesn't name one (see
  [`resolve_tz()`](https://stbl.wrangle.zone/dev/reference/resolve_tz.md)).

## Value

`x` converted to the type of `.to`, or an error condition with classes

`<stbl-error>`, `<stbl-condition>`, `<rlang_error>`, `<error>`,
`<condition>`, and a specific class by failure mode:

- `<stbl-error-allowed_names>` when names are not in `named`.

- `<stbl-error-bad_na>` when `allow_na = FALSE` and `.to` is a list or
  data frame.

- `<stbl-error-bad_named>` when the presence of names doesn't match
  `named`.

- `<stbl-error-bad_null>` when `x` is `NULL` and `allow_null = FALSE`.

- `<stbl-error-bad_tz>` when `.to` is a
  [base::Date](https://rdrr.io/r/base/Dates.html) or
  [base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html) and `tz`
  is not `""` or a value from
  [`OlsonNames()`](https://rdrr.io/r/base/timezones.html), or is `""`
  and your local time zone can't be determined.

- `<stbl-error-cant_check_na>` when `allow_na = FALSE` and `x` can't be
  checked for `NA` values.

- `<stbl-error-cant_check_size>` when `min_size` or `max_size` is
  supplied and `x` has no size (for example, a function).

- `<stbl-error-cant_check_unique>` when `unique = TRUE` and `x` can't be
  checked for duplicates (for example, a function).

- `<stbl-error-coerce-*>` (where `*` is the class of `.to`) when the
  class of `.to` has no corresponding `to_*()` function and
  [`vctrs::vec_cast()`](https://vctrs.r-lib.org/reference/vec_cast.html)
  cannot convert `x` to `.to`.

- `<stbl-error-duplicate_elements>` when `unique = TRUE` and duplicates
  are present.

- `<stbl-error-size_too_large>` when the vector is longer than
  `max_size`.

- `<stbl-error-size_too_small>` when the vector is shorter than
  `min_size`.

- `<stbl-error-size_x_vs_y>` when `min_size` is larger than `max_size`.

- `<stbl-error-too_few_rows>` when `.to` is a data frame and `x` has
  fewer than `min_size` rows.

- `<stbl-error-too_many_rows>` when `.to` is a data frame and `x` has
  more than `max_size` rows.

- Errors from `named` when it is a function and a name does not satisfy
  it.

- The failure classes documented for the `stabilize_*()` function
  corresponding to the class of `.to` (for example
  [`stabilize_int()`](https://stbl.wrangle.zone/dev/reference/stabilize_int.md)
  for `.to = integer()`), or for
  [`to_fn()`](https://stbl.wrangle.zone/dev/reference/to_fn.md) when
  `.to` is a function and
  [`stabilize_arg()`](https://stbl.wrangle.zone/dev/reference/stabilize_arg.md)
  when the class of `.to` has no corresponding `stabilize_*()` function.

## Details

The arguments you can supply in `...` depend on the class of `.to`. For
most targets, they are the other arguments of the corresponding
`stabilize_*()` function (for example,
[`stabilize_int()`](https://stbl.wrangle.zone/dev/reference/stabilize_int.md)
for `.to = integer()`). For any other target (including functions,
matrices, and tibbles), you can use the arguments that
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md) accepts for that
target (for example, `definition_env` from
[`to_fn()`](https://stbl.wrangle.zone/dev/reference/to_fn.md) when `.to`
is a function).

For list and data frame targets, named arguments that aren't otherwise
recognized are treated as element or column specifications. To specify
an element or column that shares its name with an argument of
`stabilize()` (such as `unique`), use
[`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md)
or
[`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md)
directly. For other targets, arguments that can't be used are an error.
When `.to` is `NULL`, `...` must be empty.

## See also

Other character functions:
[`are_chr_ish()`](https://stbl.wrangle.zone/dev/reference/are_chr_ish.md),
[`specify_chr()`](https://stbl.wrangle.zone/dev/reference/specify_chr.md),
[`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md),
[`stabilize_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md),
[`to_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/to_chr_scalar.md)

Other double functions:
[`are_dbl_ish()`](https://stbl.wrangle.zone/dev/reference/are_dbl_ish.md),
[`specify_dbl()`](https://stbl.wrangle.zone/dev/reference/specify_dbl.md),
[`stabilize_dbl()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl.md),
[`stabilize_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_dbl()`](https://stbl.wrangle.zone/dev/reference/to_dbl.md),
[`to_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dbl_scalar.md)

Other integer functions:
[`are_int_ish()`](https://stbl.wrangle.zone/dev/reference/are_int_ish.md),
[`specify_int()`](https://stbl.wrangle.zone/dev/reference/specify_int.md),
[`stabilize_int()`](https://stbl.wrangle.zone/dev/reference/stabilize_int.md),
[`stabilize_int_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_int_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_int()`](https://stbl.wrangle.zone/dev/reference/to_int.md),
[`to_int_scalar()`](https://stbl.wrangle.zone/dev/reference/to_int_scalar.md)

Other logical functions:
[`are_lgl_ish()`](https://stbl.wrangle.zone/dev/reference/are_lgl_ish.md),
[`specify_lgl()`](https://stbl.wrangle.zone/dev/reference/specify_lgl.md),
[`stabilize_lgl()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl.md),
[`stabilize_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_lgl()`](https://stbl.wrangle.zone/dev/reference/to_lgl.md),
[`to_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_lgl_scalar.md)

Other factor functions:
[`are_fct_ish()`](https://stbl.wrangle.zone/dev/reference/are_fct_ish.md),
[`specify_fct()`](https://stbl.wrangle.zone/dev/reference/specify_fct.md),
[`stabilize_fct()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct.md),
[`stabilize_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_fct()`](https://stbl.wrangle.zone/dev/reference/to_fct.md),
[`to_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/to_fct_scalar.md)

Other function functions:
[`are_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_fn()`](https://stbl.wrangle.zone/dev/reference/to_fn.md)

Other list functions:
[`assert_present()`](https://stbl.wrangle.zone/dev/reference/assert_present.md),
[`specify_lst()`](https://stbl.wrangle.zone/dev/reference/specify_lst.md),
[`specify_lst_positional()`](https://stbl.wrangle.zone/dev/reference/specify_lst_positional.md),
[`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md),
[`stabilize_lst_positional()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst_positional.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_lst()`](https://stbl.wrangle.zone/dev/reference/to_lst.md)

Other data frame functions:
[`specify_df()`](https://stbl.wrangle.zone/dev/reference/specify_df.md),
[`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_df()`](https://stbl.wrangle.zone/dev/reference/to_df.md)

Other date functions:
[`are_date_ish()`](https://stbl.wrangle.zone/dev/reference/are_date_ish.md),
[`locale_datetime_formats()`](https://stbl.wrangle.zone/dev/reference/locale_datetime_formats.md),
[`specify_date()`](https://stbl.wrangle.zone/dev/reference/specify_date.md),
[`stabilize_date()`](https://stbl.wrangle.zone/dev/reference/stabilize_date.md),
[`stabilize_date_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_date_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
[`to_date_scalar()`](https://stbl.wrangle.zone/dev/reference/to_date_scalar.md)

Other datetime functions:
[`are_dttm_ish()`](https://stbl.wrangle.zone/dev/reference/are_dttm_ish.md),
[`locale_datetime_formats()`](https://stbl.wrangle.zone/dev/reference/locale_datetime_formats.md),
[`resolve_tz()`](https://stbl.wrangle.zone/dev/reference/resolve_tz.md),
[`specify_dttm()`](https://stbl.wrangle.zone/dev/reference/specify_dttm.md),
[`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
[`stabilize_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
[`to_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dttm_scalar.md)

Other time functions:
[`are_time_ish()`](https://stbl.wrangle.zone/dev/reference/are_time_ish.md),
[`specify_time()`](https://stbl.wrangle.zone/dev/reference/specify_time.md),
[`stabilize_time()`](https://stbl.wrangle.zone/dev/reference/stabilize_time.md),
[`stabilize_time_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_time_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md),
[`to_time_scalar()`](https://stbl.wrangle.zone/dev/reference/to_time_scalar.md)

Other duration functions:
[`are_dur_ish()`](https://stbl.wrangle.zone/dev/reference/are_dur_ish.md),
[`specify_dur()`](https://stbl.wrangle.zone/dev/reference/specify_dur.md),
[`stabilize_dur()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur.md),
[`stabilize_dur_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur_scalar.md),
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
[`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md),
[`to_dur_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dur_scalar.md)

Other stabilization functions:
[`assert_contains()`](https://stbl.wrangle.zone/dev/reference/assert_contains.md),
[`assert_not()`](https://stbl.wrangle.zone/dev/reference/assert_not.md),
[`assert_present()`](https://stbl.wrangle.zone/dev/reference/assert_present.md),
[`stabilize_all_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_all_of.md),
[`stabilize_any_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_any_of.md),
[`stabilize_arg()`](https://stbl.wrangle.zone/dev/reference/stabilize_arg.md),
[`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md),
[`stabilize_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr_scalar.md),
[`stabilize_date()`](https://stbl.wrangle.zone/dev/reference/stabilize_date.md),
[`stabilize_date_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_date_scalar.md),
[`stabilize_dbl()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl.md),
[`stabilize_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl_scalar.md),
[`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md),
[`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
[`stabilize_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm_scalar.md),
[`stabilize_dur()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur.md),
[`stabilize_dur_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur_scalar.md),
[`stabilize_each()`](https://stbl.wrangle.zone/dev/reference/stabilize_each.md),
[`stabilize_fct()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct.md),
[`stabilize_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct_scalar.md),
[`stabilize_int()`](https://stbl.wrangle.zone/dev/reference/stabilize_int.md),
[`stabilize_int_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_int_scalar.md),
[`stabilize_lgl()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl.md),
[`stabilize_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl_scalar.md),
[`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md),
[`stabilize_lst_positional()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst_positional.md),
[`stabilize_names()`](https://stbl.wrangle.zone/dev/reference/stabilize_names.md),
[`stabilize_one_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_one_of.md),
[`stabilize_time()`](https://stbl.wrangle.zone/dev/reference/stabilize_time.md),
[`stabilize_time_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_time_scalar.md),
[`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md),
[`to_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/to_chr_scalar.md),
[`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
[`to_date_scalar()`](https://stbl.wrangle.zone/dev/reference/to_date_scalar.md),
[`to_dbl()`](https://stbl.wrangle.zone/dev/reference/to_dbl.md),
[`to_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dbl_scalar.md),
[`to_df()`](https://stbl.wrangle.zone/dev/reference/to_df.md),
[`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
[`to_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dttm_scalar.md),
[`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md),
[`to_dur_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dur_scalar.md),
[`to_each()`](https://stbl.wrangle.zone/dev/reference/to_each.md),
[`to_fct()`](https://stbl.wrangle.zone/dev/reference/to_fct.md),
[`to_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/to_fct_scalar.md),
[`to_fn()`](https://stbl.wrangle.zone/dev/reference/to_fn.md),
[`to_int()`](https://stbl.wrangle.zone/dev/reference/to_int.md),
[`to_int_scalar()`](https://stbl.wrangle.zone/dev/reference/to_int_scalar.md),
[`to_lgl()`](https://stbl.wrangle.zone/dev/reference/to_lgl.md),
[`to_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_lgl_scalar.md),
[`to_lst()`](https://stbl.wrangle.zone/dev/reference/to_lst.md),
[`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md),
[`to_time_scalar()`](https://stbl.wrangle.zone/dev/reference/to_time_scalar.md)

## Examples

``` r
stabilize("1", integer(), min_value = 0)
#> [1] 1
stabilize(c("a", "b"), factor(levels = c("a", "b", "c")))
#> [1] a b
#> Levels: a b c
stabilize("2024-01-01", as.Date("2024-01-01"))
#> [1] "2024-01-01"
try(stabilize("abc", character(), max_characters = 2))
#> Error in eval(expr, envir) : 
#>   Each element of `"abc"` must have <= 2 characters.
#> ✖ "abc" has 3 characters.
try(stabilize(c(1, NA), double(), allow_na = FALSE))
#> Error in eval(expr, envir) : 
#>   `c(1, NA)` must not contain NA values.
#> • NA locations: 2
```
