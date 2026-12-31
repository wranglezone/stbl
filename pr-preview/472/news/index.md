# Changelog

## stbl (development version)

### Breaking changes

- Names on an atomic `.required` in
  [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md),
  [`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md),
  and their `specify_*()` versions are now significant: a named element
  is a conditional requirement. If you generate `.required`
  programmatically in a way that produces names (e.g., with
  [`sapply()`](https://rdrr.io/r/base/lapply.html) over a character
  vector), wrap it in [`unname()`](https://rdrr.io/r/base/unname.html)
  ([\#291](https://github.com/wranglezone/stbl/issues/291)).
- `specify_<vector>()` (and their scalar variants and synonyms),
  [`specify_names()`](https://stbl.wrangle.zone/dev/reference/specify_names.md),
  and
  [`specify_each()`](https://stbl.wrangle.zone/dev/reference/specify_each.md)
  (other than the `spec` argument) now require named arguments
  ([\#402](https://github.com/wranglezone/stbl/issues/402)).
- [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md)
  and
  [`specify_lst()`](https://stbl.wrangle.zone/dev/reference/specify_lst.md)
  (and their synonyms) rename `.named` to `.extra_named` and `.unnamed`
  to `.extra_unnamed`. The error classes for extra elements are now
  `<stbl-error-bad_extra_named>` and `<stbl-error-bad_extra_unnamed>`
  ([\#461](https://github.com/wranglezone/stbl/issues/461)).
- [`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md),
  [`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md),
  [`specify_chr()`](https://stbl.wrangle.zone/dev/reference/specify_chr.md)
  (and their scalar variants, synonyms, and so
  [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) with a
  character target) gain a `coerce_function` argument, defaulting to
  `FALSE`. Use `coerce_function = TRUE` to restore the previous behavior
  of converting functions to their names. It returns the function’s name
  (e.g., `"base::mean"`), including for functions in lists
  ([\#393](https://github.com/wranglezone/stbl/issues/393),
  [\#394](https://github.com/wranglezone/stbl/issues/394),
  [\#395](https://github.com/wranglezone/stbl/issues/395),
  [\#451](https://github.com/wranglezone/stbl/issues/451)).
- `stbl_to()` (C API) gains an `args` argument for extra arguments such
  as `coerce_function`. Update existing C callers to pass `R_NilValue`
  for none. A bare function with `coerce_function = TRUE` can’t be
  converted to its name from C and raises a
  `<stbl-error-coerce-character>` error; pass a quosure wrapping the
  function instead
  ([\#447](https://github.com/wranglezone/stbl/issues/447)).
- [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) with a data
  frame target now names the column after the variable (rather than
  `x`). [`to_df()`](https://stbl.wrangle.zone/dev/reference/to_df.md)
  and
  [`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md)
  follow the same rule, so
  [`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md)
  now accepts a vector passed as a variable
  ([\#462](https://github.com/wranglezone/stbl/issues/462)).

### New features

- New
  [`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md)
  function (and its synonym
  [`stabilise()`](https://stbl.wrangle.zone/dev/reference/stabilize.md))
  converts `x` to the type of its `.to` argument and checks the result
  with the matching `stabilize_*()` function. The new `stbl_stabilize()`
  C callable is the C API equivalent
  ([\#448](https://github.com/wranglezone/stbl/issues/448),
  [\#458](https://github.com/wranglezone/stbl/issues/458),
  [\#461](https://github.com/wranglezone/stbl/issues/461)).
- New
  [`reconcile()`](https://stbl.wrangle.zone/dev/reference/reconcile.md)
  returns the narrowest common representation of equivalent values, or
  errors if they are not equivalent.
  [`stabilize_all_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_all_of.md)
  now accepts specs whose results are equivalent but differ in type
  (such as integer and double), and returns the same result regardless
  of spec order. Comparisons are done in C, which makes them much faster
  for large inputs. `stbl_reconcile()` is also available in the C API
  ([\#408](https://github.com/wranglezone/stbl/issues/408),
  [\#414](https://github.com/wranglezone/stbl/issues/414)).
- New
  [`stabilize_names()`](https://stbl.wrangle.zone/dev/reference/stabilize_names.md)
  (and its synonym
  [`stabilise_names()`](https://stbl.wrangle.zone/dev/reference/stabilize_names.md))
  and
  [`specify_names()`](https://stbl.wrangle.zone/dev/reference/specify_names.md)
  validate and optionally convert only the names of an object.
  `required` accepts a list to express conditional requirements, like
  `.required` in
  [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md)
  ([\#26](https://github.com/wranglezone/stbl/issues/26),
  [\#291](https://github.com/wranglezone/stbl/issues/291)).
- New
  [`stabilize_lst_positional()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst_positional.md)
  (with synonyms including
  [`stabilize_tuple()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst_positional.md))
  and
  [`specify_lst_positional()`](https://stbl.wrangle.zone/dev/reference/specify_lst_positional.md)
  (with synonyms including
  [`specify_tuple()`](https://stbl.wrangle.zone/dev/reference/specify_lst_positional.md))
  validate a list positionally, applying a different spec to each
  element ([\#284](https://github.com/wranglezone/stbl/issues/284)).
- [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md),
  [`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md),
  and their `specify_*()` versions (and synonyms) gain new arguments:
  `.patterns` applies specs to every element or column whose name
  matches a regular expression
  ([\#292](https://github.com/wranglezone/stbl/issues/292)); `.allow_na`
  (also in
  [`stabilize_lst_positional()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst_positional.md))
  rejects `NA` elements or values, and `bad_na` errors for data frames
  report the column and row of each `NA`
  ([\#460](https://github.com/wranglezone/stbl/issues/460)); `.to_arg`
  names the conversion target in error messages
  ([\#459](https://github.com/wranglezone/stbl/issues/459)); and
  `.required` accepts a list to express conditional requirements
  ([\#291](https://github.com/wranglezone/stbl/issues/291)).
  [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md)
  and
  [`specify_lst()`](https://stbl.wrangle.zone/dev/reference/specify_lst.md)
  also gain `.simplify` to combine a list of scalars with a common type
  into an atomic vector
  ([\#407](https://github.com/wranglezone/stbl/issues/407)), and
  [`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md)
  and
  [`specify_df()`](https://stbl.wrangle.zone/dev/reference/specify_df.md)
  gain `.named` to check column names and `.unique` to require distinct
  rows ([\#448](https://github.com/wranglezone/stbl/issues/448)).
- [`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md),
  [`stabilize_date()`](https://stbl.wrangle.zone/dev/reference/stabilize_date.md),
  [`stabilize_dbl()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl.md),
  [`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
  [`stabilize_dur()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur.md),
  [`stabilize_fct()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct.md),
  [`stabilize_int()`](https://stbl.wrangle.zone/dev/reference/stabilize_int.md),
  [`stabilize_lgl()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl.md),
  and
  [`stabilize_time()`](https://stbl.wrangle.zone/dev/reference/stabilize_time.md)
  (and their scalar variants and synonyms) gain a `to_arg` argument to
  name the conversion target in error messages
  ([\#448](https://github.com/wranglezone/stbl/issues/448)).
- [`stabilize_arg()`](https://stbl.wrangle.zone/dev/reference/stabilize_arg.md)
  with `unique = TRUE` now compares the rows of a data frame. It now
  throws classed stbl errors when `x` can’t be checked for `NA` values,
  size, or uniqueness, and no longer warns when checking a function for
  `NA` values. Conversion errors from
  [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) and the
  `to_*()` functions now include the underlying error as their parent
  ([\#448](https://github.com/wranglezone/stbl/issues/448)).
- [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) gains an
  explicit `allow_null` argument.
  [`to_each()`](https://stbl.wrangle.zone/dev/reference/to_each.md)
  gains `to_arg` and `x_class` arguments, and
  [`to_one_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_one_of.md)
  and
  [`to_any_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_any_of.md)
  gain a `to_arg` argument.
  [`to_lst()`](https://stbl.wrangle.zone/dev/reference/to_lst.md) and
  the [`to_df()`](https://stbl.wrangle.zone/dev/reference/to_df.md) and
  [`to_fn()`](https://stbl.wrangle.zone/dev/reference/to_fn.md) methods
  now accept `x_class` like the other `to_*()` functions
  ([\#419](https://github.com/wranglezone/stbl/issues/419)).
- New
  [`are_date_ish()`](https://stbl.wrangle.zone/dev/reference/are_date_ish.md),
  [`are_dttm_ish()`](https://stbl.wrangle.zone/dev/reference/are_dttm_ish.md),
  [`are_time_ish()`](https://stbl.wrangle.zone/dev/reference/are_time_ish.md),
  and
  [`are_dur_ish()`](https://stbl.wrangle.zone/dev/reference/are_dur_ish.md)
  (with synonyms) and the corresponding `is_*_ish()` functions check
  whether elements can be converted to a date, date-time, time-of-day,
  or duration. The C API gains matching `stbl_chr_are_*ish()` routines
  ([\#439](https://github.com/wranglezone/stbl/issues/439)).
- [`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md), and
  their scalar variants gain an `accepted_datetime_formats` argument to
  parse character input with custom
  [`strptime()`](https://rdrr.io/r/base/strptime.html)-style formats
  ([\#437](https://github.com/wranglezone/stbl/issues/437),
  [\#439](https://github.com/wranglezone/stbl/issues/439)).
- [`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
  [`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md), and
  [`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md) parse
  character input in C, making them much faster on large vectors.
  [`stabilize_date()`](https://stbl.wrangle.zone/dev/reference/stabilize_date.md),
  [`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
  and
  [`stabilize_time()`](https://stbl.wrangle.zone/dev/reference/stabilize_time.md)
  also check ranges in C, and an `NA` bound is now ignored instead of
  failing with an obscure error. The C API gains `stbl_chr_to_date()`,
  `stbl_chr_to_dttm()`, `stbl_chr_to_time()`, `stbl_chr_to_dur()`, and
  `stbl_check_range_dbl()`
  ([\#440](https://github.com/wranglezone/stbl/issues/440),
  [\#441](https://github.com/wranglezone/stbl/issues/441)).
- [`to_lgl()`](https://stbl.wrangle.zone/dev/reference/to_lgl.md) and
  [`are_lgl_ish()`](https://stbl.wrangle.zone/dev/reference/are_lgl_ish.md)
  (and their synonyms and related functions) now accept complex values
  with a zero imaginary part
  ([\#450](https://github.com/wranglezone/stbl/issues/450)).
- The C API gains conversion and `*_are_*ish()` routines to fill gaps
  for complex, double, integer, logical, factor, and list inputs.
  `stbl_to()` now builds factor levels and handles classed input (such
  as `Date`) the same way as
  [`to()`](https://stbl.wrangle.zone/dev/reference/to.md)
  ([\#450](https://github.com/wranglezone/stbl/issues/450),
  [\#452](https://github.com/wranglezone/stbl/issues/452)).
- New
  [`compile_pkg_error_classes()`](https://stbl.wrangle.zone/dev/reference/compile_pkg_error_classes.md)
  builds an error class chain for a package. Use it for the new
  `new_error_class` argument of
  [`replace_stbl_error()`](https://stbl.wrangle.zone/dev/reference/replace_stbl_error.md)
  to create errors that are compatible with
  [`expect_pkg_error_classes()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_error_classes.md).
  [`replace_stbl_error()`](https://stbl.wrangle.zone/dev/reference/replace_stbl_error.md)
  keeps the original [stbl](https://stbl.wrangle.zone/) classes on the
  new error, and
  [`expect_pkg_error_classes()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_error_classes.md)
  ignores [stbl](https://stbl.wrangle.zone/) classes when testing errors
  from other packages. The `subclass` argument of
  [`ignore_stbl_error()`](https://stbl.wrangle.zone/dev/reference/ignore_stbl_error.md)
  and
  [`replace_stbl_error()`](https://stbl.wrangle.zone/dev/reference/replace_stbl_error.md)
  is soft-deprecated in favor of `stbl_error_subclass`, and
  `additional_class` in
  [`replace_stbl_error()`](https://stbl.wrangle.zone/dev/reference/replace_stbl_error.md)
  in favor of `new_error_class`
  ([\#430](https://github.com/wranglezone/stbl/issues/430)).
- New
  [`use_stbl_c()`](https://stbl.wrangle.zone/dev/reference/use_stbl_c.md)
  sets up your package to use the stbl C API
  ([\#457](https://github.com/wranglezone/stbl/issues/457)).

### Bug fixes

- [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md)
  and
  [`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md)
  (and their `specify_*()` versions) now require every name in
  `.required`, not just names that have a spec in `...`. A required name
  with no spec and `.extra_named = FALSE` (or `.extra_cols = FALSE`) now
  errors early with class `<stbl-error-bad_required>`
  ([\#291](https://github.com/wranglezone/stbl/issues/291),
  [\#461](https://github.com/wranglezone/stbl/issues/461)).
- [`specify_lst()`](https://stbl.wrangle.zone/dev/reference/specify_lst.md)
  gains the `.allow_duplicate_names` argument of
  [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md)
  ([\#400](https://github.com/wranglezone/stbl/issues/400)).
- [`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
  [`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md),
  [`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md),
  [`to_df()`](https://stbl.wrangle.zone/dev/reference/to_df.md), and
  [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) for those
  classes now convert an empty list to an empty vector of the target
  type (or a zero-row data frame), consistent with the other `to_*()`
  functions ([\#392](https://github.com/wranglezone/stbl/issues/392)).
- [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md) now
  errors for wall-clock times that fall in a daylight-saving gap when
  parsed with `accepted_datetime_formats`, instead of silently returning
  midnight. A literal `.` in `accepted_datetime_formats` is now matched
  exactly, and a nonexistent local time no longer falls through to a
  later format ([\#439](https://github.com/wranglezone/stbl/issues/439),
  [\#440](https://github.com/wranglezone/stbl/issues/440)).
- [`to_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dttm_scalar.md),
  [`stabilize_dttm_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm_scalar.md),
  and their synonyms and `specify_*()` versions now apply and validate
  `tz` for length-1 date-times, consistent with
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md)
  ([\#423](https://github.com/wranglezone/stbl/issues/423)).
- All functions that accept `...` now give informative errors when
  unused arguments are supplied, instead of silently discarding them
  ([\#444](https://github.com/wranglezone/stbl/issues/444)).

### Documentation

- Error documentation across the package now covers every error class a
  function can throw, in a standardized format
  ([\#420](https://github.com/wranglezone/stbl/issues/420),
  [\#422](https://github.com/wranglezone/stbl/issues/422),
  [\#426](https://github.com/wranglezone/stbl/issues/426)).
- The documentation of
  [`use_stbl_c()`](https://stbl.wrangle.zone/dev/reference/use_stbl_c.md)
  now describes every routine of the stbl C API
  ([\#457](https://github.com/wranglezone/stbl/issues/457)).
- [`expect_pkg_error_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_error_snapshot.md),
  [`expect_pkg_message_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_message_snapshot.md),
  and
  [`expect_pkg_warning_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_warning_snapshot.md)
  now document that they evaluate `object` twice. If you use these
  expectations, avoid side effects in `object` or make such side effects
  the same whether `object` runs once or twice
  ([\#468](https://github.com/wranglezone/stbl/issues/468)).

### Deprecations

- `stabilize_df(.col_names)` and `specify_df(.col_names)` are deprecated
  in favor of `.required`
  ([\#291](https://github.com/wranglezone/stbl/issues/291)).

## stbl 0.6.0

CRAN release: 2026-11-03

### New features

- [`stabilize_arg()`](https://stbl.wrangle.zone/dev/reference/stabilize_arg.md),
  [`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md),
  [`stabilize_date()`](https://stbl.wrangle.zone/dev/reference/stabilize_date.md),
  [`stabilize_dbl()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl.md),
  [`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
  [`stabilize_dur()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur.md),
  [`stabilize_fct()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct.md),
  [`stabilize_int()`](https://stbl.wrangle.zone/dev/reference/stabilize_int.md),
  [`stabilize_lgl()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl.md),
  [`stabilize_time()`](https://stbl.wrangle.zone/dev/reference/stabilize_time.md),
  their `*_scalar()` variants, and the corresponding `specify_*()`
  functions gain a `named` argument to require that an object is named
  (`TRUE`), is not named (`FALSE`), has names drawn from a character
  vector, or has names that all satisfy a spec such as
  `specify_chr(regex = "^[a-z_]+$")`
  ([\#8](https://github.com/wranglezone/stbl/issues/8)).
- [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md)
  and
  [`specify_lst()`](https://stbl.wrangle.zone/dev/reference/specify_lst.md)
  gain a `.coerce_function` argument, so functions can be converted to
  lists from the wrappers
  ([\#380](https://github.com/wranglezone/stbl/issues/380)).
- [`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
  [`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md), and
  [`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md) (and
  so [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) with
  `Date`, `POSIXct`, `hms`, and `Period` targets, their `*_scalar()`
  variants, and the corresponding `stabilize_*()` and `specify_*()`
  functions) gain a `treat_number_as` argument to control how numbers
  are interpreted.
  [`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md) now
  also accepts and respects a `tz` argument for inputs where a timezone
  makes sense ([\#372](https://github.com/wranglezone/stbl/issues/372),
  [\#381](https://github.com/wranglezone/stbl/issues/381),
  [\#382](https://github.com/wranglezone/stbl/issues/382),
  [\#387](https://github.com/wranglezone/stbl/issues/387)).
- [`to()`](https://stbl.wrangle.zone/dev/reference/to.md), all `to_*()`
  functions, and `stbl_to()` (C API) gain a `to_arg` argument, like
  [`vctrs::vec_cast()`](https://vctrs.r-lib.org/reference/vec_cast.html).
  When supplied, conversion errors name both sides
  ([\#371](https://github.com/wranglezone/stbl/issues/371)).
- [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) now dispatches
  to [`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
  [`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md), and
  [`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md) for
  `Date`, `POSIXct`, `hms`, and `Period` prototypes, respectively, and
  falls back to
  [`vctrs::vec_cast()`](https://vctrs.r-lib.org/reference/vec_cast.html)
  for other prototype classes
  ([\#366](https://github.com/wranglezone/stbl/issues/366),
  [\#367](https://github.com/wranglezone/stbl/issues/367)).
- New
  [`resolve_tz()`](https://stbl.wrangle.zone/dev/reference/resolve_tz.md)
  returns the name of the time zone an object is displayed in, using
  your local time zone if the object doesn’t name one. Use it as the
  `tz` argument of
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
  [`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
  and related functions to keep an object’s time zone instead of
  converting to UTC
  ([\#370](https://github.com/wranglezone/stbl/issues/370)).

### Bug fixes

- The `to_*()` functions (and so the `stabilize_*()` and `specify_*()`
  functions, [`to()`](https://stbl.wrangle.zone/dev/reference/to.md),
  and the C API) no longer drop the names of their input during
  conversion.
- [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
  [`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
  [`specify_dttm()`](https://stbl.wrangle.zone/dev/reference/specify_dttm.md),
  and their scalar and `datetime` variants now convert `tz = ""` to the
  name of your local time zone (such as `"America/Chicago"`) instead of
  returning a date-time with an empty `tzone`. The instant in time is
  unchanged. Similarly,
  [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) with a
  `POSIXct` target whose time zone is `""` or missing (such as
  [`Sys.time()`](https://rdrr.io/r/base/Sys.time.html)) now returns a
  date-time in your local time zone, named explicitly, instead of UTC
  ([\#370](https://github.com/wranglezone/stbl/issues/370)).
- `stbl_to()` (C API) failures now have the same classes, messages, and
  fields as [`to()`](https://stbl.wrangle.zone/dev/reference/to.md)
  errors. `stbl_to()` gains `x_arg` and `call` arguments for error
  context; pass `R_NilValue` to use the defaults
  ([\#369](https://github.com/wranglezone/stbl/issues/369)).
- [`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
  [`to_dbl()`](https://stbl.wrangle.zone/dev/reference/to_dbl.md),
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
  [`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md),
  [`to_int()`](https://stbl.wrangle.zone/dev/reference/to_int.md),
  [`to_lst()`](https://stbl.wrangle.zone/dev/reference/to_lst.md), and
  [`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md) now
  raise `<stbl-error-coerce-*>` errors instead of vctrs or base errors
  when the default method cannot coerce `x` (such as raw vectors)
  ([\#369](https://github.com/wranglezone/stbl/issues/369)).
- [`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md) now
  has a dedicated condition method that returns a single string
  including the full condition class hierarchy and message in
  snapshot-style formatting
  ([\#258](https://github.com/wranglezone/stbl/issues/258)). It also now
  converts formulas to a single readable string (for example, `"x ~ y"`)
  ([\#259](https://github.com/wranglezone/stbl/issues/259)).

## stbl 0.5.0

CRAN release: 2026-09-13

### Breaking changes

- [`stabilize_present()`](https://stbl.wrangle.zone/dev/reference/stabilize_present.md)
  is now named
  [`assert_present()`](https://stbl.wrangle.zone/dev/reference/assert_present.md),
  since it doesn’t stabilize (coerce) its input; it only asserts that
  the input is not `NULL`. Calling
  [`stabilize_present()`](https://stbl.wrangle.zone/dev/reference/stabilize_present.md)
  now throws a “deprecated”-classed error directing you to
  [`assert_present()`](https://stbl.wrangle.zone/dev/reference/assert_present.md)
  ([\#299](https://github.com/wranglezone/stbl/issues/299)).
- [`expect_pkg_error_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_error_snapshot.md),
  [`expect_pkg_message_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_message_snapshot.md),
  and
  [`expect_pkg_warning_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_warning_snapshot.md)
  now produce snapshots that mirror
  [`testthat::expect_snapshot()`](https://testthat.r-lib.org/reference/expect_snapshot.html),
  showing the bare expression under `Code` and the condition class
  alongside its message
  ([\#301](https://github.com/wranglezone/stbl/issues/301)). Error
  messages for element-wise and incompatible-value failures also now
  list the failing locations and, where relevant, values, and the
  condition objects carry matching `locations` and `values` elements
  ([\#274](https://github.com/wranglezone/stbl/issues/274),
  [\#332](https://github.com/wranglezone/stbl/issues/332)). Existing
  snapshots of these messages must be re-accepted; use
  `testthat::skip_if_not_installed("stbl", minimum_version = "0.5.0")`
  to skip such tests with older versions of
  [stbl](https://stbl.wrangle.zone/).

### New features

- New assertion functions
  [`assert_not()`](https://stbl.wrangle.zone/dev/reference/assert_not.md)
  and
  [`assert_contains()`](https://stbl.wrangle.zone/dev/reference/assert_contains.md):
  [`assert_not()`](https://stbl.wrangle.zone/dev/reference/assert_not.md)
  errors when `x` would be accepted (coerced or validated) by a single
  `spec`, and
  [`assert_contains()`](https://stbl.wrangle.zone/dev/reference/assert_contains.md)
  checks that the number of elements matching a `spec` falls within a
  given range ([\#289](https://github.com/wranglezone/stbl/issues/289),
  [\#290](https://github.com/wranglezone/stbl/issues/290)).
- New functions
  [`ignore_stbl_error()`](https://stbl.wrangle.zone/dev/reference/ignore_stbl_error.md)
  and
  [`replace_stbl_error()`](https://stbl.wrangle.zone/dev/reference/replace_stbl_error.md)
  catch a [stbl](https://stbl.wrangle.zone/) error of a given `subclass`
  (defaulting to any [stbl](https://stbl.wrangle.zone/) error).
  [`ignore_stbl_error()`](https://stbl.wrangle.zone/dev/reference/ignore_stbl_error.md)
  returns `NULL`, allowing callers to suppress expected validation
  failures;
  [`replace_stbl_error()`](https://stbl.wrangle.zone/dev/reference/replace_stbl_error.md)
  replaces the error’s message with a custom one, with an optional
  `additional_class` argument to prepend extra classes to the error
  class list ([\#178](https://github.com/wranglezone/stbl/issues/178),
  [\#334](https://github.com/wranglezone/stbl/issues/334)).
- New “meta-stabilizer” functions compose other stabilizers and specs:
  [`stabilize_all_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_all_of.md)
  requires every stabilizer in `...` to succeed,
  [`stabilize_any_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_any_of.md)
  returns the first successful result,
  [`stabilize_one_of()`](https://stbl.wrangle.zone/dev/reference/stabilize_one_of.md)
  requires exactly one success, and
  [`stabilize_each()`](https://stbl.wrangle.zone/dev/reference/stabilize_each.md)
  applies a single spec to every element. Matching `to_*()` and
  `specify_*()` variants are also available
  ([\#215](https://github.com/wranglezone/stbl/issues/215),
  [\#278](https://github.com/wranglezone/stbl/issues/278),
  [\#285](https://github.com/wranglezone/stbl/issues/285),
  [\#286](https://github.com/wranglezone/stbl/issues/286),
  [\#287](https://github.com/wranglezone/stbl/issues/287),
  [\#288](https://github.com/wranglezone/stbl/issues/288)).
- The `stabilize_*()` and `specify_*()` functions gain new constraint
  arguments: `min_characters`/`max_characters` for character vectors
  ([\#275](https://github.com/wranglezone/stbl/issues/275)),
  `allowed_values` to restrict input to a fixed set of permitted values
  ([\#282](https://github.com/wranglezone/stbl/issues/282)),
  `exclusive_min_value`/`exclusive_max_value` for strict numeric bounds
  ([\#276](https://github.com/wranglezone/stbl/issues/276)),
  `multiple_of` to require values that are a multiple of a given value
  ([\#283](https://github.com/wranglezone/stbl/issues/283)), and
  `unique`/`.unique` to reject duplicate elements
  ([\#280](https://github.com/wranglezone/stbl/issues/280)). See each
  function’s documentation for details.
- New `date`, `dttm`, `time`, and `dur` function families
  ([`to_date()`](https://stbl.wrangle.zone/dev/reference/to_date.md),
  [`stabilize_date()`](https://stbl.wrangle.zone/dev/reference/stabilize_date.md),
  [`to_dttm()`](https://stbl.wrangle.zone/dev/reference/to_dttm.md),
  [`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md),
  [`to_time()`](https://stbl.wrangle.zone/dev/reference/to_time.md),
  [`stabilize_time()`](https://stbl.wrangle.zone/dev/reference/stabilize_time.md),
  [`to_dur()`](https://stbl.wrangle.zone/dev/reference/to_dur.md),
  [`stabilize_dur()`](https://stbl.wrangle.zone/dev/reference/stabilize_dur.md),
  plus matching `specify_*()` factories) validate and coerce [RFC
  3339](https://www.rfc-editor.org/info/rfc3339/) / [ISO
  8601](https://en.wikipedia.org/wiki/ISO_8601) temporal values.
  [`stabilize_date()`](https://stbl.wrangle.zone/dev/reference/stabilize_date.md)
  and
  [`stabilize_dttm()`](https://stbl.wrangle.zone/dev/reference/stabilize_dttm.md)
  also accept unambiguous locale-dependent formats via a new
  `accepted_datetime_formats` argument and the
  [`locale_datetime_formats()`](https://stbl.wrangle.zone/dev/reference/locale_datetime_formats.md)
  helper ([\#104](https://github.com/wranglezone/stbl/issues/104),
  [\#105](https://github.com/wranglezone/stbl/issues/105),
  [\#294](https://github.com/wranglezone/stbl/issues/294),
  [\#295](https://github.com/wranglezone/stbl/issues/295),
  [\#326](https://github.com/wranglezone/stbl/issues/326)).
- [`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md)
  and
  [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md)
  (and their `specify_*()` factories) are more flexible about named
  elements: `.required` marks named specs as optional
  ([\#279](https://github.com/wranglezone/stbl/issues/279)),
  `.extra_cols`/`.named`/`.unnamed` accept `TRUE` to allow extra or
  unnamed elements unchecked
  ([\#281](https://github.com/wranglezone/stbl/issues/281)), and
  `.allow_zero_length` lets a zero-length input skip the
  required-element check
  ([\#344](https://github.com/wranglezone/stbl/issues/344)).

### Bug fixes

- [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md)
  (and
  [`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md),
  which delegates to it) now correctly detects missing required named
  elements even when `.x` has no named elements at all, such as
  [`list()`](https://rdrr.io/r/base/list.html) or `list(1L, 2L)`.
  Previously, the required-element check was silently skipped whenever
  `.x` had no named elements
  ([\#344](https://github.com/wranglezone/stbl/issues/344)).
- [`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md),
  [`to_dbl()`](https://stbl.wrangle.zone/dev/reference/to_dbl.md),
  [`to_fct()`](https://stbl.wrangle.zone/dev/reference/to_fct.md),
  [`to_int()`](https://stbl.wrangle.zone/dev/reference/to_int.md), and
  [`to_lgl()`](https://stbl.wrangle.zone/dev/reference/to_lgl.md) now
  throw an informative “incompatible values” error listing the failing
  locations and values when a list contains elements that can’t be
  converted, instead of a generic “can’t coerce” error
  ([\#273](https://github.com/wranglezone/stbl/issues/273),
  [\#335](https://github.com/wranglezone/stbl/issues/335)).
- [`to_fct()`](https://stbl.wrangle.zone/dev/reference/to_fct.md) and
  related factor helpers now support an `ordered` argument, preserving
  ordered factors by default and allowing `to(..., factor(...))` to
  inherit orderedness from either `x` or `.to`
  ([\#246](https://github.com/wranglezone/stbl/issues/246)).
- `stabilize_*(NULL, allow_null = TRUE)` always returns `NULL`, without
  checking other `stabilize_*()` rules. For example,
  `stabilize_int(NULL, min_value = 1)` now returns `NULL`, rather than
  erroring ([\#353](https://github.com/wranglezone/stbl/issues/353)).

## stbl 0.4.0

CRAN release: 2026-07-28

### Breaking changes

- [`to_df()`](https://stbl.wrangle.zone/dev/reference/to_df.md) and
  [`to_lst()`](https://stbl.wrangle.zone/dev/reference/to_lst.md) now
  error if extra arguments are passed in `...`. Previously, these extra
  arguments were silently discarded
  ([\#200](https://github.com/wranglezone/stbl/issues/200)).
- [`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md) now
  converts named functions to a string representing their name instead
  of erroring. Package functions are returned as `"pkg::fn"` (e.g.,
  `to_chr(mean)` returns `"base::mean"`). Anonymous functions still
  produce an informative error. This behavior extends to
  [`to_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/to_chr_scalar.md),
  [`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md),
  and
  [`stabilize_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr_scalar.md)
  ([\#251](https://github.com/wranglezone/stbl/issues/251)).

### New functions

- New
  [`pkg_inform()`](https://stbl.wrangle.zone/dev/reference/pkg_inform.md)
  and
  [`pkg_warn()`](https://stbl.wrangle.zone/dev/reference/pkg_warn.md)
  signal classed messages and warnings, respectively, with an
  opinionated class hierarchy, mirroring
  [`pkg_abort()`](https://stbl.wrangle.zone/dev/reference/pkg_abort.md).
  New
  [`expect_pkg_message_classes()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_message_classes.md)
  and
  [`expect_pkg_warning_classes()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_warning_classes.md)
  test that the expected classes are thrown, and
  [`expect_pkg_message_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_message_snapshot.md)
  and
  [`expect_pkg_warning_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_warning_snapshot.md)
  snapshot-test the full output in one step
  ([\#213](https://github.com/wranglezone/stbl/issues/213)).
- New function [`to()`](https://stbl.wrangle.zone/dev/reference/to.md)
  coerces `x` to the type of its `.to` argument. `stbl_to()` is also
  registered as a C callable in a new public C API
  ([\#182](https://github.com/wranglezone/stbl/issues/182)).
- New [`to_fn()`](https://stbl.wrangle.zone/dev/reference/to_fn.md),
  [`are_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md),
  and
  [`is_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md)
  add the `fn` type family to stbl.
  [`to_fn()`](https://stbl.wrangle.zone/dev/reference/to_fn.md) coerces
  strings and symbols to functions.
  [`is_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md)
  checks whether a single object can be safely coerced to a function.
  [`are_fn_ish()`](https://stbl.wrangle.zone/dev/reference/are_fn_ish.md)
  checks each element of a character vector for syntactic fn-ishness
  (bare name or `"pkg::fn"` form)
  ([\#250](https://github.com/wranglezone/stbl/issues/250)).

### Bug fixes

- [`expect_pkg_error_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_error_snapshot.md),
  [`expect_pkg_message_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_message_snapshot.md),
  and
  [`expect_pkg_warning_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_warning_snapshot.md)
  now produce stable snapshots when run under
  [`devtools::test_coverage_active_file()`](https://devtools.r-lib.org/reference/test.html).
  `specify_*()` functions now also produce stable function-body
  snapshots under coverage
  ([\#253](https://github.com/wranglezone/stbl/issues/253)).
- [`expect_pkg_message_classes()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_message_classes.md)
  and
  [`expect_pkg_warning_classes()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_warning_classes.md)
  now support assignments inside `object`
  (e.g. `result <- fn_that_warns()`).
  [`expect_pkg_message_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_message_snapshot.md)
  and
  [`expect_pkg_warning_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_warning_snapshot.md)
  inherit the same fix
  ([\#234](https://github.com/wranglezone/stbl/issues/234)).

### Other changes

- `are_*_ish()`, `to_*()`,
  [`stabilize_dbl()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl.md),
  and
  [`stabilize_int()`](https://stbl.wrangle.zone/dev/reference/stabilize_int.md)
  are all significantly faster for large vectors, with benchmarks
  showing roughly 3–20× throughput improvements
  ([\#217](https://github.com/wranglezone/stbl/issues/217),
  [\#218](https://github.com/wranglezone/stbl/issues/218),
  [\#219](https://github.com/wranglezone/stbl/issues/219),
  [\#220](https://github.com/wranglezone/stbl/issues/220),
  [\#221](https://github.com/wranglezone/stbl/issues/221),
  [\#226](https://github.com/wranglezone/stbl/issues/226),
  [\#239](https://github.com/wranglezone/stbl/issues/239)).
- The `are_*_ish()`, `to_*()`, and range-check functions are now
  registered as C callables, as are the `*_to_chr` and `*_to_fct`
  families (`stbl_chr_to_fct()`, `stbl_dbl_to_chr()`,
  `stbl_dbl_are_chrish()`, `stbl_fct_to_chr()`, `stbl_fct_are_chrish()`,
  `stbl_int_to_chr()`, `stbl_int_are_chrish()`, `stbl_int_to_fct()`,
  `stbl_lgl_to_chr()`, and `stbl_lgl_are_chrish()`)
  ([\#235](https://github.com/wranglezone/stbl/issues/235),
  [\#237](https://github.com/wranglezone/stbl/issues/237),
  [\#241](https://github.com/wranglezone/stbl/issues/241)).
- [`is_fct_ish()`](https://stbl.wrangle.zone/dev/reference/are_fct_ish.md)
  now accepts a `max_levels` argument to limit the number of unique
  non-`NA` levels
  ([\#231](https://github.com/wranglezone/stbl/issues/231)).

## stbl 0.3.0

CRAN release: 2026-04-04

### Breaking changes

- [`to_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/to_chr_scalar.md),
  [`to_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dbl_scalar.md),
  [`to_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/to_fct_scalar.md),
  [`to_int_scalar()`](https://stbl.wrangle.zone/dev/reference/to_int_scalar.md),
  [`to_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_lgl_scalar.md),
  [`stabilize_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr_scalar.md),
  [`stabilize_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl_scalar.md),
  [`stabilize_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_fct_scalar.md),
  [`stabilize_int_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_int_scalar.md),
  [`stabilize_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_lgl_scalar.md),
  [`specify_chr_scalar()`](https://stbl.wrangle.zone/dev/reference/specify_chr.md),
  [`specify_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/specify_dbl.md),
  [`specify_fct_scalar()`](https://stbl.wrangle.zone/dev/reference/specify_fct.md),
  [`specify_int_scalar()`](https://stbl.wrangle.zone/dev/reference/specify_int.md),
  and
  [`specify_lgl_scalar()`](https://stbl.wrangle.zone/dev/reference/specify_lgl.md)
  (and their synonyms) now default to `allow_null = FALSE` and
  `allow_zero_length = FALSE`. Pass `allow_null = TRUE` or
  `allow_zero_length = TRUE` to restore the previous behavior
  ([\#189](https://github.com/wranglezone/stbl/issues/189),
  [\#197](https://github.com/wranglezone/stbl/issues/197)).

### Potential breaking changes

- Several conditions that formerly included a subclass of
  “stbl-error-must” no longer include that subclass. This only occurs
  when “stbl-error-must” was not the most specific subclass (i.e., when
  a more specific subclass was already included), and therefore should
  not impact most if any code
  ([\#136](https://github.com/wranglezone/stbl/issues/136)).

### New features

- New long-form and British-spelling synonym functions for all class
  functions. For example,
  [`to_character()`](https://stbl.wrangle.zone/dev/reference/to_chr.md)
  is a synonym for
  [`to_chr()`](https://stbl.wrangle.zone/dev/reference/to_chr.md),
  [`specify_logical()`](https://stbl.wrangle.zone/dev/reference/specify_lgl.md)
  for
  [`specify_lgl()`](https://stbl.wrangle.zone/dev/reference/specify_lgl.md),
  and `stabilise_*()` for all `stabilize_*()` functions
  ([\#164](https://github.com/wranglezone/stbl/issues/164),
  [\#167](https://github.com/wranglezone/stbl/issues/167)).
- New
  [`expect_pkg_error_classes()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_error_classes.md)
  checks that an error with the expected set of classes is thrown by
  [`pkg_abort()`](https://stbl.wrangle.zone/dev/reference/pkg_abort.md),
  and
  [`expect_pkg_error_snapshot()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_error_snapshot.md)
  snapshot-tests the full error output in one step by combining
  `expect_snapshot()` with
  [`expect_pkg_error_classes()`](https://stbl.wrangle.zone/dev/reference/expect_pkg_error_classes.md)
  ([\#136](https://github.com/wranglezone/stbl/issues/136),
  [\#188](https://github.com/wranglezone/stbl/issues/188)). New
  [`pkg_abort()`](https://stbl.wrangle.zone/dev/reference/pkg_abort.md)
  throws errors with a standardized, opinionated collection of classes
  ([\#136](https://github.com/wranglezone/stbl/issues/136)).
- New specification functions: `specify_*()` creates a
  `"stbl_specified_fn"`, a call to the corresponding `stabilize_*()`
  function with arguments pre-filled. For example,
  `stabilize_email <- specify_chr(regex = "^[^@]+@[^@]+\\.[^@]+$")`
  creates a `stabilize_email()` function that validates email addresses
  ([\#147](https://github.com/wranglezone/stbl/issues/147),
  [\#148](https://github.com/wranglezone/stbl/issues/148),
  [\#149](https://github.com/wranglezone/stbl/issues/149),
  [\#150](https://github.com/wranglezone/stbl/issues/150),
  [\#151](https://github.com/wranglezone/stbl/issues/151),
  [\#153](https://github.com/wranglezone/stbl/issues/153),
  [\#161](https://github.com/wranglezone/stbl/issues/161)).
- New
  [`stabilize_df()`](https://stbl.wrangle.zone/dev/reference/stabilize_df.md)
  and
  [`specify_df()`](https://stbl.wrangle.zone/dev/reference/specify_df.md)
  validate data frame structure and contents
  ([\#142](https://github.com/wranglezone/stbl/issues/142)).
- New
  [`stabilize_lst()`](https://stbl.wrangle.zone/dev/reference/stabilize_lst.md)
  and
  [`specify_lst()`](https://stbl.wrangle.zone/dev/reference/specify_lst.md)
  validate list structure and contents and create pre-configured
  validators for nested validation
  ([\#110](https://github.com/wranglezone/stbl/issues/110),
  [\#204](https://github.com/wranglezone/stbl/issues/204)).
- New
  [`stabilize_present()`](https://stbl.wrangle.zone/dev/reference/stabilize_present.md)
  validates that a value is non-`NULL` without imposing any type
  constraints ([\#110](https://github.com/wranglezone/stbl/issues/110)).
- New [`to_df()`](https://stbl.wrangle.zone/dev/reference/to_df.md) (and
  synonym
  [`to_data_frame()`](https://stbl.wrangle.zone/dev/reference/to_df.md))
  coerces compatible objects to a data frame, including named lists and
  named atomic vectors (e.g., `to_df(letters)`), with informative errors
  for incompatible inputs such as jagged lists
  ([\#142](https://github.com/wranglezone/stbl/issues/142),
  [\#201](https://github.com/wranglezone/stbl/issues/201),
  [\#203](https://github.com/wranglezone/stbl/issues/203)).
- New [`to_lst()`](https://stbl.wrangle.zone/dev/reference/to_lst.md)
  (and synonym
  [`to_list()`](https://stbl.wrangle.zone/dev/reference/to_lst.md))
  coerces an object to a list, with conditional checks for `NULL` and
  functions ([\#157](https://github.com/wranglezone/stbl/issues/157),
  [\#166](https://github.com/wranglezone/stbl/issues/166)).

### Other changes

- Revised the “Getting started with stbl” vignette to clarify what
  happens at each step
  ([\#139](https://github.com/wranglezone/stbl/issues/139),
  [\#143](https://github.com/wranglezone/stbl/issues/143),
  [\#144](https://github.com/wranglezone/stbl/issues/144)).
- Clarified error messages
  ([\#176](https://github.com/wranglezone/stbl/issues/176),
  [\#177](https://github.com/wranglezone/stbl/issues/177)).

## stbl 0.2.0

CRAN release: 2025-09-16

### New features

- New predicate functions check if an object can be safely coerced to a
  specific type. The `is_*_ish()` family
  ([`is_chr_ish()`](https://stbl.wrangle.zone/dev/reference/are_chr_ish.md),
  [`is_dbl_ish()`](https://stbl.wrangle.zone/dev/reference/are_dbl_ish.md),
  [`is_fct_ish()`](https://stbl.wrangle.zone/dev/reference/are_fct_ish.md),
  [`is_int_ish()`](https://stbl.wrangle.zone/dev/reference/are_int_ish.md),
  and
  [`is_lgl_ish()`](https://stbl.wrangle.zone/dev/reference/are_lgl_ish.md))
  checks the entire object at once. The `are_*_ish()` family
  ([`are_chr_ish()`](https://stbl.wrangle.zone/dev/reference/are_chr_ish.md),
  [`are_dbl_ish()`](https://stbl.wrangle.zone/dev/reference/are_dbl_ish.md),
  [`are_fct_ish()`](https://stbl.wrangle.zone/dev/reference/are_fct_ish.md),
  [`are_int_ish()`](https://stbl.wrangle.zone/dev/reference/are_int_ish.md),
  and
  [`are_lgl_ish()`](https://stbl.wrangle.zone/dev/reference/are_lgl_ish.md))
  checks each element of a vector individually
  ([\#23](https://github.com/wranglezone/stbl/issues/23),
  [\#93](https://github.com/wranglezone/stbl/issues/93)).
- New functions for working with doubles are available:
  [`to_dbl()`](https://stbl.wrangle.zone/dev/reference/to_dbl.md),
  [`to_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/to_dbl_scalar.md),
  [`stabilize_dbl()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl.md),
  and
  [`stabilize_dbl_scalar()`](https://stbl.wrangle.zone/dev/reference/stabilize_dbl_scalar.md)
  ([\#23](https://github.com/wranglezone/stbl/issues/23)).
- [`stabilize_chr()`](https://stbl.wrangle.zone/dev/reference/stabilize_chr.md)
  now accepts patterns from
  [`stringr::regex()`](https://stringr.tidyverse.org/reference/modifiers.html),
  [`stringr::fixed()`](https://stringr.tidyverse.org/reference/modifiers.html),
  and
  [`stringr::coll()`](https://stringr.tidyverse.org/reference/modifiers.html)
  ([\#87](https://github.com/wranglezone/stbl/issues/87)), and can
  generate more informative error messages for regex failures via the
  new
  [`regex_must_match()`](https://stbl.wrangle.zone/dev/reference/regex_must_match.md)
  and
  [`regex_must_not_match()`](https://stbl.wrangle.zone/dev/reference/regex_must_match.md)
  helper functions
  ([\#52](https://github.com/wranglezone/stbl/issues/52),
  [\#85](https://github.com/wranglezone/stbl/issues/85),
  [\#86](https://github.com/wranglezone/stbl/issues/86),
  [\#89](https://github.com/wranglezone/stbl/issues/89)).

### Minor improvements and fixes

- Error messages are now clearer and more standardized throughout the
  package ([\#95](https://github.com/wranglezone/stbl/issues/95)).
- `to_*()` functions now consistently flatten list-like inputs when no
  information would be lost in the process
  ([\#128](https://github.com/wranglezone/stbl/issues/128)).
- [`to_fct()`](https://stbl.wrangle.zone/dev/reference/to_fct.md) now
  lists the allowed values in its error message when a value is not in
  the expected set, making it easier to debug
  ([\#67](https://github.com/wranglezone/stbl/issues/67)).
- [`to_lgl()`](https://stbl.wrangle.zone/dev/reference/to_lgl.md) now
  coerces character representations of numbers (e.g., “0” and “1”) to
  `FALSE` and `TRUE` respectively
  ([\#30](https://github.com/wranglezone/stbl/issues/30)).

### Documentation

- The purpose of and vision for this package are now more clearly
  described in documentation
  ([\#56](https://github.com/wranglezone/stbl/issues/56),
  [\#77](https://github.com/wranglezone/stbl/issues/77)).
- New
  [`vignette("stbl")`](https://stbl.wrangle.zone/dev/articles/stbl.md)
  provides an overview of the package and its functions
  ([\#42](https://github.com/wranglezone/stbl/issues/42)).

## stbl 0.1.1

CRAN release: 2024-05-23

- Update formatting in DESCRIPTION and examples.

## stbl 0.1.0

- Initial CRAN submission.
