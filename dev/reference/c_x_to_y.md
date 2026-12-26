# Call the C routine to convert a vector to another type

Call the C routine to convert a vector to another type

## Usage

``` r
.chr_to_date(x, formats = "%Y-%m-%d")

.chr_are_dateish(x, formats = "%Y-%m-%d")

.chr_to_dbl(x)

.chr_are_dblish(x)

.chr_to_dttm(x, formats = NULL)

.chr_are_dttmish(x, formats = NULL)

.chr_to_dur(x)

.chr_are_durish(x)

.chr_to_fct(x, levels = NULL, ordered = FALSE)

.chr_are_fctish(x, levels = NULL, to_na = character())

.chr_to_fn(x, definition_env = rlang::global_env())

.chr_are_fnish(x)

.chr_to_int(x)

.chr_are_intish(x)

.chr_to_lgl(x)

.chr_are_lglish(x)

.chr_to_time(x)

.chr_are_timeish(x)

.cpx_to_chr(x)

.cpx_are_chrish(x)

.cpx_to_dbl(x)

.cpx_are_dblish(x)

.cpx_to_fct(x, levels = NULL, ordered = FALSE)

.cpx_are_fctish(x, levels = NULL, to_na = character())

.cpx_to_int(x)

.cpx_are_intish(x)

.cpx_to_lgl(x)

.cpx_are_lglish(x)

.dbl_to_chr(x)

.dbl_are_chrish(x)

.dbl_to_fct(x, levels = NULL, ordered = FALSE)

.dbl_are_fctish(x, levels = NULL, to_na = character())

.dbl_to_int(x)

.dbl_are_intish(x)

.dbl_to_lgl(x)

.dbl_are_lglish(x)

.fct_to_chr(x)

.fct_are_chrish(x)

.fct_to_dbl(x)

.fct_are_dblish(x)

.fct_to_fct(x, levels = NULL, ordered = FALSE)

.fct_are_fctish(x, levels = NULL, to_na = character())

.fct_to_int(x)

.fct_are_intish(x)

.fct_to_lgl(x)

.fct_are_lglish(x)

.int_to_chr(x)

.int_are_chrish(x)

.int_to_dbl(x)

.int_are_dblish(x)

.int_to_fct(x, to = NULL, ordered = FALSE)

.int_are_fctish(x, levels = NULL, to_na = character())

.int_to_lgl(x)

.int_are_lglish(x)

.lgl_to_chr(x)

.lgl_are_chrish(x)

.lgl_to_dbl(x)

.lgl_are_dblish(x)

.lgl_to_fct(x, levels = NULL, ordered = FALSE)

.lgl_are_fctish(x, levels = NULL, to_na = character())

.lgl_to_int(x)

.lgl_are_intish(x)

.lst_to_chr(x)

.lst_are_chrish(x)

.lst_to_dbl(x)

.lst_are_dblish(x)

.lst_to_fct(x)

.lst_are_fctish(x, levels = NULL, to_na = character())

.lst_to_int(x)

.lst_are_intish(x)

.lst_to_lgl(x)

.lst_are_lglish(x)

.check_min_dbl(x, min_val)

.check_max_dbl(x, max_val)

.check_min_dbl_exclusive(x, min_val)

.check_max_dbl_exclusive(x, max_val)

.check_range_dbl(x, bound, direction, exclusive = FALSE)

.stbl_to(x, to, args = NULL, x_arg = NULL, to_arg = NULL, call = NULL)

.stbl_stabilize(x, to, args = NULL, x_arg = NULL, to_arg = NULL, call = NULL)
```

## Arguments

- x:

  The object to stabilize.

- levels:

  `(character)` The desired factor levels. For factors, a vector's
  `levels` play the same role that `allowed_values` plays for other
  types: they restrict `x` to a fixed set of permitted values.

- ordered:

  (`logical(1)`) Should the result be an ordered factor?

- to_na:

  `(character)` Values to convert to `NA`.

- to:

  The target object for the conversion.

- args:

  (`list` or `NULL`) Extra named arguments forwarded to
  [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) or
  [`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md).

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

## Value

`.x_to_y()`: A list with two elements: `result`, the converted vector,
and `valid`, a logical vector indicating whether each element was
successfully converted without losing information. `.x_are_yish()`: A
logical vector indicating whether each element of `x` can be converted
to the target type. `.chr_to_date()`, `.chr_to_dttm()`,
`.chr_to_time()`, and `.chr_to_dur()` also return a list with `result`
and `valid`, but `result` is a number of days (`.chr_to_date()`) or
seconds since the epoch (`.chr_to_dttm()`, `.chr_to_time()`), or a list
of six vectors of duration components (`.chr_to_dur()`).
`.chr_to_dttm()` adds `local`, a logical vector flagging elements parsed
without a UTC offset. `.chr_to_date()` and `.chr_to_dttm()` return
`NULL` if `formats` contains a specifier other than literals and `%Y`,
`%y`, `%m`, `%d`, `%H`, `%M`, `%S` (each at most once; `.chr_to_date()`
also needs a year, month, and day). `.chr_are_dateish()`,
`.chr_are_dttmish()`, `.chr_are_timeish()`, and `.chr_are_durish()`
return a logical vector (the `valid` element of the matching
`.chr_to_*()` function); `.chr_are_dateish()` and `.chr_are_dttmish()`
return `NULL` if `formats` contains an unsupported format, and
`.chr_are_dttmish()` does not check wall-clock times against a time
zone. `.check_min_dbl()`, `.check_max_dbl()`,
`.check_min_dbl_exclusive()`, `.check_max_dbl_exclusive()`, and
`.check_range_dbl()`: `NULL` if all values pass the check, otherwise a
vector of failing indices.
