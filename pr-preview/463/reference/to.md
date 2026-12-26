# Convert a value to a target type

`to()` converts `x` to the type of `.to`, dispatching on the class of
`.to` to the appropriate `to_*()` function.

## Usage

``` r
to(
  x,
  .to,
  ...,
  allow_null = TRUE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'character'
to(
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
to(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'Date'
to(
  x,
  .to,
  ...,
  tz = resolve_tz(.to),
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'data.frame'
to(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'factor'
to(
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

# S3 method for class '`function`'
to(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'integer'
to(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'logical'
to(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'list'
to(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'array'
to(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class '`NULL`'
to(
  x,
  .to,
  ...,
  allow_null = TRUE,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'hms'
to(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'Period'
to(
  x,
  .to,
  ...,
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# S3 method for class 'POSIXct'
to(
  x,
  .to,
  ...,
  tz = resolve_tz(.to),
  x_arg = caller_arg(x),
  to_arg = caller_arg(.to),
  call = caller_env(),
  x_class = object_type(x)
)

# Default S3 method
to(
  x,
  .to,
  ...,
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

  Arguments passed to methods and on to `to_*()` functions.

- allow_null:

  (`logical(1)`) Is NULL an acceptable value?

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

- tz:

  (`character(1)`) The time zone to use when `.to` is a
  [base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html) or
  [base::Date](https://rdrr.io/r/base/Dates.html). Must be a value from
  [`OlsonNames()`](https://rdrr.io/r/base/timezones.html) or `""` (your
  local time zone). Defaults to the time zone of `.to`, or your local
  time zone if `.to` doesn't name one (see
  [`resolve_tz()`](https://stbl.wrangle.zone/dev/reference/resolve_tz.md)).

- levels:

  `(character)` The desired factor levels. For factors, a vector's
  `levels` play the same role that `allowed_values` plays for other
  types: they restrict `x` to a fixed set of permitted values.

- ordered:

  (`logical(1)`) Should the result be an ordered factor?

## Value

`x` converted to the type of `.to`, or an error condition with classes

`<stbl-error>`, `<stbl-condition>`, `<rlang_error>`, `<error>`,
`<condition>`, and a specific class by failure mode:

- `<stbl-error-bad_null>` when `.to` is `NULL` and `allow_null = FALSE`.

- `<stbl-error-bad_tz>` when `.to` is a
  [base::Date](https://rdrr.io/r/base/Dates.html) or
  [base::POSIXct](https://rdrr.io/r/base/DateTimeClasses.html) and `tz`
  is not `""` or a value from
  [`OlsonNames()`](https://rdrr.io/r/base/timezones.html), or is `""`
  and your local time zone can't be determined.

- `<stbl-error-coerce-*>` (where `*` is the class of `.to`) when the
  class of `.to` has no corresponding `to_*()` function and
  [`vctrs::vec_cast()`](https://vctrs.r-lib.org/reference/vec_cast.html)
  cannot convert `x` to `.to`.

- The failure classes documented for the `to_*()` function corresponding
  to the class of `.to` (for example
  [`to_int()`](https://stbl.wrangle.zone/dev/reference/to_int.md) for
  `.to = integer()`).

## Details

When the class of `.to` does not have a corresponding `to_*()` function,
`to()` falls back to
[`vctrs::vec_cast()`](https://vctrs.r-lib.org/reference/vec_cast.html).
Arguments in `...` are passed to `to_*()` functions but are ignored by
the
[`vctrs::vec_cast()`](https://vctrs.r-lib.org/reference/vec_cast.html)
fallback.

## See also

Other character functions:
[`are_chr_ish()`](https://stbl.wrangle.zone/dev/reference/are_chr_ish.md),
[`specify_chr()`](https://stbl.wrangle.zone/dev/reference/specify_chr.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md),
[`stabilize_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr_scalar.md),
[`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md),
[`to_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/to_chr_scalar.md)

Other double functions:
[`are_dbl_ish()`](https://stbl.wrangle.zone/dev/reference/are_dbl_ish.md),
[`specify_dbl()`](https://stbl.wrangle.zone/dev/reference/specify_dbl.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_dbl()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl.md),
[`stabilize_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl_scalar.md),
[`to_dbl()`](https://stbl.wrangle.zone/dev/reference/to_dbl.md),
[`to_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dbl_scalar.md)

Other integer functions:
[`are_int_ish()`](https://stbl.wrangle.zone/dev/reference/are_int_ish.md),
[`specify_int()`](https://stbl.wrangle.zone/dev/reference/specify_int.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_int()`](https://stbl.wrangle.zone/dev/reference/stabilize_int.md),
[`stabilize_int_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_int_scalar.md),
[`to_int()`](https://stbl.wrangle.zone/dev/reference/to_int.md),
[`to_int_scalar()`](https://stbl.wrangle.zone/dev/reference/to_int_scalar.md)

Other logical functions:
[`are_lgl_ish()`](https://stbl.wrangle.zone/dev/reference/are_lgl_ish.md),
[`specify_lgl()`](https://stbl.wrangle.zone/dev/reference/specify_lgl.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_lgl()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl.md),
[`stabilize_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl_scalar.md),
[`to_lgl()`](https://stbl.wrangle.zone/dev/reference/to_lgl.md),
[`to_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_lgl_scalar.md)

Other factor functions:
[`are_fct_ish()`](https://stbl.wrangle.zone/dev/reference/are_fct_ish.md),
[`specify_fct()`](https://stbl.wrangle.zone/dev/reference/specify_fct.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_fct()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct.md),
[`stabilize_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct_scalar.md),
[`to_fct()`](https://stbl.wrangle.zone/dev/reference/to_fct.md),
[`to_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/to_fct_scalar.md)

Other function functions:
[`are_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`to_fn()`](https://stbl.wrangle.zone/dev/reference/to_fn.md)

Other list functions:
[`assert_present()`](https://stbl.wrangle.zone/dev/reference/assert_present.md),
[`specify_lst()`](https://stbl.wrangle.zone/dev/reference/specify_lst.md),
[`specify_lst_positional()`](https://stbl.wrangle.zone/dev/reference/specify_lst_positional.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md),
[`stabilize_lst_positional()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst_positional.md),
[`to_lst()`](https://stbl.wrangle.zone/dev/reference/to_lst.md)

Other data frame functions:
[`specify_df()`](https://stbl.wrangle.zone/dev/reference/specify_df.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md),
[`to_df()`](https://stbl.wrangle.zone/dev/reference/to_df.md)

Other date functions:
[`are_date_ish()`](https://stbl.wrangle.zone/dev/reference/are_date_ish.md),
[`locale_datetime_formats()`](https://stbl.wrangle.zone/dev/reference/locale_datetime_formats.md),
[`specify_date()`](https://stbl.wrangle.zone/dev/reference/specify_date.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_date()`](https://stbl.wrangle.zone/dev/reference/stabilize_date.md),
[`stabilize_date_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_date_scalar.md),
[`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
[`to_date_scalar()`](https://stbl.wrangle.zone/dev/reference/to_date_scalar.md)

Other datetime functions:
[`are_dttm_ish()`](https://stbl.wrangle.zone/dev/reference/are_dttm_ish.md),
[`locale_datetime_formats()`](https://stbl.wrangle.zone/dev/reference/locale_datetime_formats.md),
[`resolve_tz()`](https://stbl.wrangle.zone/dev/reference/resolve_tz.md),
[`specify_dttm()`](https://stbl.wrangle.zone/dev/reference/specify_dttm.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
[`stabilize_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm_scalar.md),
[`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
[`to_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dttm_scalar.md)

Other time functions:
[`are_time_ish()`](https://stbl.wrangle.zone/dev/reference/are_time_ish.md),
[`specify_time()`](https://stbl.wrangle.zone/dev/reference/specify_time.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_time()`](https://stbl.wrangle.zone/dev/reference/stabilize_time.md),
[`stabilize_time_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_time_scalar.md),
[`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md),
[`to_time_scalar()`](https://stbl.wrangle.zone/dev/reference/to_time_scalar.md)

Other duration functions:
[`are_dur_ish()`](https://stbl.wrangle.zone/dev/reference/are_dur_ish.md),
[`specify_dur()`](https://stbl.wrangle.zone/dev/reference/specify_dur.md),
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
[`stabilize_dur()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur.md),
[`stabilize_dur_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur_scalar.md),
[`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md),
[`to_dur_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dur_scalar.md)

## Examples

``` r
to(1L, double())
#> [1] 1
to(1.0, integer())
#> [1] 1
to(TRUE, character())
#> [1] "TRUE"
to("1", integer())
#> [1] 1
to(c("a", "b"), factor(levels = c("a", "b", "c")))
#> [1] a b
#> Levels: a b c
to("mean", mean)
#> function (x, ...) 
#> UseMethod("mean")
#> <bytecode: 0x56215b6e3990>
#> <environment: namespace:base>
to("2024-01-01", as.Date("2024-01-01"))
#> [1] "2024-01-01"
to("2024-01-01T12:00:00Z", as.POSIXct("2024-01-01", tz = "UTC"))
#> [1] "2024-01-01 12:00:00 UTC"
```
