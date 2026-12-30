# Use the stbl C API in another package

`use_stbl_c()` copies the stbl C API (the header `stbl.h` and its
companion source file `stbl.c`) into the `src` directory of another
package, and adds stbl to the `LinkingTo` field of that package's
`DESCRIPTION`. The routines are then available to the C code of that
package. stbl's R functions have the same behavior as these routines, so
C code can convert and check objects the same way R code does.

## Usage

``` r
use_stbl_c(target_pkg_root = ".", ask = rlang::is_interactive())
```

## Arguments

- target_pkg_root:

  (`character(1)`) The root directory of the package to add the C API
  to. The files are saved in the `src` directory of this package, which
  is created if it doesn't exist.

- ask:

  (`logical(1)`) Should the user be asked to confirm before files are
  written or updated? Defaults to `TRUE` for interactive sessions.

## Value

A character vector of the paths of the files that were written or
updated (including `DESCRIPTION` if it was updated), invisibly. It is
empty if everything was already up to date. Errors if the user declines
to continue, or if `target_pkg_root` is not the root of an R package.

## Details

This function requires the fs and desc packages.

## Using the API

After running `use_stbl_c()`:

1.  Make sure stbl is loaded when your package is. For example, import
    something from stbl in your `NAMESPACE` (or add stbl to `Imports`
    and call [`requireNamespace("stbl")`](https://stbl.wrangle.zone/)
    from your `.onLoad()`).

2.  Call `stbl_init_api()` once from your package's `R_init_<pkg>()`
    function (usually in `src/init.c`). This looks up every routine in
    stbl.

3.  `#include "stbl.h"` in any C file that uses a routine.

    #include <R.h>
    #include <Rinternals.h>
    #include <R_ext/Rdynload.h>
    #include "stbl.h"

    void R_init_mypkg(DllInfo *dll) {
      stbl_init_api();
      R_registerRoutines(dll, NULL, NULL, NULL, NULL);
      R_useDynamicSymbols(dll, FALSE);
    }

Routines are function pointers, so a routine is called like a function:
`SEXP out = stbl_chr_to_int(x);`. Routines allocate their results, so
`PROTECT()` them as usual. Most routines don't signal errors for values
that can't be converted. Instead, they report which values failed, and
the calling code decides what to do. The exceptions are `stbl_to()` and
`stbl_stabilize()` (see below), which signal the same classed errors as
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md) and
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md).

Run `use_stbl_c()` again after updating stbl to update the files in your
package.

## C API reference

The routines and constants below are declared in `stbl.h`. Arguments are
`SEXP`s unless noted otherwise.

### `chr -> *`

#### `SEXP stbl_chr_to_date(SEXP x, SEXP formats)`

Convert a character vector to Date.

Arguments:

- `x`: The vector to convert.

- `formats`: A character vector of strptime-style formats, tried in
  order. Only literals and the specifiers %Y, %y, %m, %d, %H, %M, and %S
  are supported.

Returns: A list with elements `result` (a double vector of days since
1970-01-01; `NA` where an element could not be converted) and `valid` (a
logical vector, `FALSE` for each element that could not be converted
without losing information). Returns `NULL` if `formats` contains an
unsupported specifier.

#### `SEXP stbl_chr_are_dateish(SEXP x, SEXP formats)`

Check which elements of a character vector can be converted to Date.

Arguments:

- `x`: The vector to check.

- `formats`: A character vector of strptime-style formats, tried in
  order. Only literals and the specifiers %Y, %y, %m, %d, %H, %M, and %S
  are supported.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine). Returns `NULL` if `formats` contains an unsupported specifier.

#### `SEXP stbl_chr_to_dbl(SEXP x)`

Convert a character vector to double.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a double vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_chr_are_dblish(SEXP x)`

Check which elements of a character vector can be converted to double.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_chr_to_dttm(SEXP x, SEXP formats)`

Convert a character vector to date-time.

Arguments:

- `x`: The vector to convert.

- `formats`: `NULL` to require RFC 3339 date-times, or a character
  vector of strptime-style formats, tried in order, each with an
  optional trailing UTC offset. Only literals and the specifiers %Y, %y,
  %m, %d, %H, %M, and %S are supported.

Returns: A list with elements `result` (a double vector of seconds since
the epoch; `NA` where an element could not be converted) and `valid` (a
logical vector, `FALSE` for each element that could not be converted
without losing information). It also has `local`, a logical vector
flagging elements parsed without a UTC offset; their `result` is the
wall-clock reading as if it were UTC, and the caller must shift it into
the target time zone. Returns `NULL` if `formats` contains an
unsupported specifier.

#### `SEXP stbl_chr_are_dttmish(SEXP x, SEXP formats)`

Check which elements of a character vector can be converted to
date-time.

Arguments:

- `x`: The vector to check.

- `formats`: `NULL` to require RFC 3339 date-times, or a character
  vector of strptime-style formats, tried in order, each with an
  optional trailing UTC offset. Only literals and the specifiers %Y, %y,
  %m, %d, %H, %M, and %S are supported.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine). Returns `NULL` if `formats` contains an unsupported specifier.

#### `SEXP stbl_chr_to_dur(SEXP x)`

Convert a character vector to duration.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a list of six double vectors
(year, month, day, hour, minute, second); `NA` where an element could
not be converted) and `valid` (a logical vector, `FALSE` for each
element that could not be converted without losing information).

#### `SEXP stbl_chr_are_durish(SEXP x)`

Check which elements of a character vector can be converted to duration.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_chr_to_fct(SEXP x, SEXP levels, SEXP ordered)`

Convert a character vector to factor.

Arguments:

- `x`: The vector to convert.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `ordered`: A length-1 logical; `TRUE` to produce an ordered factor.

Returns: A list with elements `result` (a factor; `NA` where an element
could not be converted) and `valid` (a logical vector, `FALSE` for each
element that could not be converted without losing information).

#### `SEXP stbl_chr_are_fctish(SEXP x, SEXP levels, SEXP to_na)`

Check which elements of a character vector can be converted to factor.

Arguments:

- `x`: The vector to check.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `to_na`: A character vector of values that are treated as `NA` (and so
  are valid), or `NULL`.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_chr_to_fn(SEXP x, SEXP definition_env)`

Convert a character vector to function.

Length checks and `NULL` handling are the caller's responsibility.

Arguments:

- `x`: The vector to convert.

- `definition_env`: The environment in which to look up unqualified
  function names.

Returns: The function found for `x` (a length-1 string, either `name` or
`pkg::name`). Raises a classed error if there is no such function.

#### `SEXP stbl_chr_are_fnish(SEXP x)`

Check which elements of a character vector can be converted to function.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_chr_to_int(SEXP x)`

Convert a character vector to integer.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (an integer vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_chr_are_intish(SEXP x)`

Check which elements of a character vector can be converted to integer.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_chr_to_lgl(SEXP x)`

Convert a character vector to logical.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a logical vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_chr_are_lglish(SEXP x)`

Check which elements of a character vector can be converted to logical.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_chr_to_time(SEXP x)`

Convert a character vector to time of day.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a double vector of seconds since
UTC midnight; `NA` where an element could not be converted) and `valid`
(a logical vector, `FALSE` for each element that could not be converted
without losing information).

#### `SEXP stbl_chr_are_timeish(SEXP x)`

Check which elements of a character vector can be converted to time of
day.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

### `cpx -> *`

#### `SEXP stbl_cpx_to_chr(SEXP x)`

Convert a complex vector to character.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a character vector; `NA` where
an element could not be converted) and `valid` (a logical vector,
`FALSE` for each element that could not be converted without losing
information).

#### `SEXP stbl_cpx_are_chrish(SEXP x)`

Check which elements of a complex vector can be converted to character.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_cpx_to_dbl(SEXP x)`

Convert a complex vector to double.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a double vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_cpx_are_dblish(SEXP x)`

Check which elements of a complex vector can be converted to double.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_cpx_to_fct(SEXP x, SEXP levels, SEXP ordered)`

Convert a complex vector to factor.

Arguments:

- `x`: The vector to convert.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `ordered`: A length-1 logical; `TRUE` to produce an ordered factor.

Returns: A list with elements `result` (a factor; `NA` where an element
could not be converted) and `valid` (a logical vector, `FALSE` for each
element that could not be converted without losing information).

#### `SEXP stbl_cpx_are_fctish(SEXP x, SEXP levels, SEXP to_na)`

Check which elements of a complex vector can be converted to factor.

Arguments:

- `x`: The vector to check.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `to_na`: A character vector of values that are treated as `NA` (and so
  are valid), or `NULL`.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_cpx_to_int(SEXP x)`

Convert a complex vector to integer.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (an integer vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_cpx_are_intish(SEXP x)`

Check which elements of a complex vector can be converted to integer.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_cpx_to_lgl(SEXP x)`

Convert a complex vector to logical.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a logical vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_cpx_are_lglish(SEXP x)`

Check which elements of a complex vector can be converted to logical.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

### `dbl -> *`

#### `SEXP stbl_dbl_to_chr(SEXP x)`

Convert a double vector to character.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a character vector; `NA` where
an element could not be converted) and `valid` (a logical vector,
`FALSE` for each element that could not be converted without losing
information).

#### `SEXP stbl_dbl_are_chrish(SEXP x)`

Check which elements of a double vector can be converted to character.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_dbl_to_fct(SEXP x, SEXP levels, SEXP ordered)`

Convert a double vector to factor.

Arguments:

- `x`: The vector to convert.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `ordered`: A length-1 logical; `TRUE` to produce an ordered factor.

Returns: A list with elements `result` (a factor; `NA` where an element
could not be converted) and `valid` (a logical vector, `FALSE` for each
element that could not be converted without losing information).

#### `SEXP stbl_dbl_are_fctish(SEXP x, SEXP levels, SEXP to_na)`

Check which elements of a double vector can be converted to factor.

Arguments:

- `x`: The vector to check.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `to_na`: A character vector of values that are treated as `NA` (and so
  are valid), or `NULL`.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_dbl_to_int(SEXP x)`

Convert a double vector to integer.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (an integer vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_dbl_are_intish(SEXP x)`

Check which elements of a double vector can be converted to integer.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_dbl_to_lgl(SEXP x)`

Convert a double vector to logical.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a logical vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_dbl_are_lglish(SEXP x)`

Check which elements of a double vector can be converted to logical.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

### `fct -> *`

#### `SEXP stbl_fct_to_chr(SEXP x)`

Convert a factor to character.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a character vector; `NA` where
an element could not be converted) and `valid` (a logical vector,
`FALSE` for each element that could not be converted without losing
information).

#### `SEXP stbl_fct_are_chrish(SEXP x)`

Check which elements of a factor can be converted to character.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_fct_to_dbl(SEXP x)`

Convert a factor to double.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a double vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_fct_are_dblish(SEXP x)`

Check which elements of a factor can be converted to double.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_fct_to_fct(SEXP x, SEXP levels, SEXP ordered)`

Convert a factor to factor.

Arguments:

- `x`: The vector to convert.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `ordered`: A length-1 logical; `TRUE` to produce an ordered factor.

Returns: A list with elements `result` (a factor; `NA` where an element
could not be converted) and `valid` (a logical vector, `FALSE` for each
element that could not be converted without losing information).

#### `SEXP stbl_fct_are_fctish(SEXP x, SEXP levels, SEXP to_na)`

Check which elements of a factor can be converted to factor.

Arguments:

- `x`: The vector to check.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `to_na`: A character vector of values that are treated as `NA` (and so
  are valid), or `NULL`.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_fct_to_int(SEXP x)`

Convert a factor to integer.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (an integer vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_fct_are_intish(SEXP x)`

Check which elements of a factor can be converted to integer.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_fct_to_lgl(SEXP x)`

Convert a factor to logical.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a logical vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_fct_are_lglish(SEXP x)`

Check which elements of a factor can be converted to logical.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

### `int -> *`

#### `SEXP stbl_int_to_chr(SEXP x)`

Convert an integer vector to character.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a character vector; `NA` where
an element could not be converted) and `valid` (a logical vector,
`FALSE` for each element that could not be converted without losing
information).

#### `SEXP stbl_int_are_chrish(SEXP x)`

Check which elements of an integer vector can be converted to character.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_int_to_dbl(SEXP x)`

Convert an integer vector to double.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a double vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_int_are_dblish(SEXP x)`

Check which elements of an integer vector can be converted to double.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_int_to_fct(SEXP x, SEXP levels, SEXP ordered)`

Convert an integer vector to factor.

Inferred levels are sorted numerically.

Arguments:

- `x`: The vector to convert.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `ordered`: A length-1 logical; `TRUE` to produce an ordered factor.

Returns: A list with elements `result` (a factor; `NA` where an element
could not be converted) and `valid` (a logical vector, `FALSE` for each
element that could not be converted without losing information).

#### `SEXP stbl_int_are_fctish(SEXP x, SEXP levels, SEXP to_na)`

Check which elements of an integer vector can be converted to factor.

Arguments:

- `x`: The vector to check.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `to_na`: A character vector of values that are treated as `NA` (and so
  are valid), or `NULL`.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_int_to_lgl(SEXP x)`

Convert an integer vector to logical.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a logical vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_int_are_lglish(SEXP x)`

Check which elements of an integer vector can be converted to logical.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

### `lgl -> *`

#### `SEXP stbl_lgl_to_chr(SEXP x)`

Convert a logical vector to character.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a character vector; `NA` where
an element could not be converted) and `valid` (a logical vector,
`FALSE` for each element that could not be converted without losing
information).

#### `SEXP stbl_lgl_are_chrish(SEXP x)`

Check which elements of a logical vector can be converted to character.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_lgl_to_dbl(SEXP x)`

Convert a logical vector to double.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a double vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_lgl_are_dblish(SEXP x)`

Check which elements of a logical vector can be converted to double.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_lgl_to_fct(SEXP x, SEXP levels, SEXP ordered)`

Convert a logical vector to factor.

Arguments:

- `x`: The vector to convert.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `ordered`: A length-1 logical; `TRUE` to produce an ordered factor.

Returns: A list with elements `result` (a factor; `NA` where an element
could not be converted) and `valid` (a logical vector, `FALSE` for each
element that could not be converted without losing information).

#### `SEXP stbl_lgl_are_fctish(SEXP x, SEXP levels, SEXP to_na)`

Check which elements of a logical vector can be converted to factor.

Arguments:

- `x`: The vector to check.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `to_na`: A character vector of values that are treated as `NA` (and so
  are valid), or `NULL`.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

#### `SEXP stbl_lgl_to_int(SEXP x)`

Convert a logical vector to integer.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (an integer vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information).

#### `SEXP stbl_lgl_are_intish(SEXP x)`

Check which elements of a logical vector can be converted to integer.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine).

### `lst -> *`

#### `SEXP stbl_lst_to_chr(SEXP x)`

Convert a list to character.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a character vector; `NA` where
an element could not be converted) and `valid` (a logical vector,
`FALSE` for each element that could not be converted without losing
information). When `x` is a single vector wrapped in a list, it is
unpacked, so the length of the result can differ from `length(x)`.

#### `SEXP stbl_lst_are_chrish(SEXP x)`

Check which elements of a list can be converted to character.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine). Its length is that of the converted result, which differs from
`length(x)` when a single vector is unpacked.

#### `SEXP stbl_lst_to_dbl(SEXP x)`

Convert a list to double.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a double vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information). When `x` is a single vector wrapped in a list, it is
unpacked, so the length of the result can differ from `length(x)`.

#### `SEXP stbl_lst_are_dblish(SEXP x)`

Check which elements of a list can be converted to double.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine). Its length is that of the converted result, which differs from
`length(x)` when a single vector is unpacked.

#### `SEXP stbl_lst_to_fct(SEXP x)`

Convert a list to factor.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a factor; `NA` where an element
could not be converted) and `valid` (a logical vector, `FALSE` for each
element that could not be converted without losing information). When
`x` is a single vector wrapped in a list, it is unpacked, so the length
of the result can differ from `length(x)`.

#### `SEXP stbl_lst_are_fctish(SEXP x, SEXP levels, SEXP to_na)`

Check which elements of a list can be converted to factor.

Arguments:

- `x`: The vector to check.

- `levels`: A character vector of target levels, or `NULL` to infer the
  levels from the data.

- `to_na`: A character vector of values that are treated as `NA` (and so
  are valid), or `NULL`.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine). Its length is that of the converted result, which differs from
`length(x)` when a single vector is unpacked.

#### `SEXP stbl_lst_to_int(SEXP x)`

Convert a list to integer.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (an integer vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information). When `x` is a single vector wrapped in a list, it is
unpacked, so the length of the result can differ from `length(x)`.

#### `SEXP stbl_lst_are_intish(SEXP x)`

Check which elements of a list can be converted to integer.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine). Its length is that of the converted result, which differs from
`length(x)` when a single vector is unpacked.

#### `SEXP stbl_lst_to_lgl(SEXP x)`

Convert a list to logical.

Arguments:

- `x`: The vector to convert.

Returns: A list with elements `result` (a logical vector; `NA` where an
element could not be converted) and `valid` (a logical vector, `FALSE`
for each element that could not be converted without losing
information). When `x` is a single vector wrapped in a list, it is
unpacked, so the length of the result can differ from `length(x)`.

#### `SEXP stbl_lst_are_lglish(SEXP x)`

Check which elements of a list can be converted to logical.

Arguments:

- `x`: The vector to check.

Returns: A logical vector, `TRUE` for each element that can be converted
without losing information (the `valid` element of the matching `to`
routine). Its length is that of the converted result, which differs from
`length(x)` when a single vector is unpacked.

### `range checks`

#### `SEXP stbl_check_min_dbl(SEXP x, SEXP min_val)`

Find values of `x` below a minimum.

Arguments:

- `x`: A double or integer vector.

- `min_val`: A length-1 double: the minimum allowed value (inclusive).

Returns: `NULL` if all values pass, otherwise an integer vector of the
1-based indices where `x < min_val`. `NA` values pass.

#### `SEXP stbl_check_max_dbl(SEXP x, SEXP max_val)`

Find values of `x` above a maximum.

Arguments:

- `x`: A double or integer vector.

- `max_val`: A length-1 double: the maximum allowed value (inclusive).

Returns: `NULL` if all values pass, otherwise an integer vector of the
1-based indices where `x > max_val`. `NA` values pass.

#### `SEXP stbl_check_min_dbl_exclusive(SEXP x, SEXP min_val)`

Find values of `x` at or below a lower bound.

Arguments:

- `x`: A double or integer vector.

- `min_val`: A length-1 double: the lower bound, which is itself not
  allowed (JSON Schema exclusiveMinimum semantics).

Returns: `NULL` if all values pass, otherwise an integer vector of the
1-based indices where `x <= min_val`. `NA` values pass.

#### `SEXP stbl_check_max_dbl_exclusive(SEXP x, SEXP max_val)`

Find values of `x` at or above an upper bound.

Arguments:

- `x`: A double or integer vector.

- `max_val`: A length-1 double: the upper bound, which is itself not
  allowed (JSON Schema exclusiveMaximum semantics).

Returns: `NULL` if all values pass, otherwise an integer vector of the
1-based indices where `x >= max_val`. `NA` values pass.

#### `SEXP stbl_check_range_dbl(SEXP x, SEXP bound, SEXP direction, SEXP exclusive)`

Run any of the four range checks, chosen by arguments.

Arguments:

- `x`: A double or integer vector.

- `bound`: A length-1 double.

- `direction`: `"low"` (fail below the bound) or `"high"` (fail above
  the bound).

- `exclusive`: A length-1 logical; `TRUE` if the bound itself also
  fails.

Returns: `NULL` if all values pass, otherwise an integer vector of the
1-based indices of the failures.

### `reconcile`

#### `#define STBL_RECONCILE_NO_REASON 0`

No more specific reason for a mismatch in stbl_reconcile().

#### `#define STBL_RECONCILE_LENGTHS 1`

The values have different lengths.

#### `#define STBL_RECONCILE_NAMES 2`

The values have different names.

#### `#define STBL_RECONCILE_ORDERING 3`

One value is a factor and the other is an ordered factor.

#### `#define STBL_RECONCILE_LEVELS 4`

The values have different factor levels.

#### `#define STBL_RECONCILE_TIME_ZONES 5`

The values have different time zones.

#### `#define STBL_RECONCILE_CLASSES 6`

The data frames have different classes.

#### `#define STBL_RECONCILE_COLUMN_NAMES 7`

The data frames have different column names.

#### `#define STBL_RECONCILE_ROW_NAMES 8`

The data frames have different row names.

#### `#define STBL_RECONCILE_ATTRIBUTES 9`

The values have different attributes.

#### `SEXP stbl_reconcile(SEXP values)`

Check that every value in a list is equivalent to every other value.

Equivalence is described in the R documentation of
[`reconcile()`](https://stbl.wrangle.zone/dev/reference/reconcile.md).
The caller raises the error, as with the conversion routines. The
routine itself only raises an error if `values` is not a non-empty list.

Arguments:

- `values`: A list of at least one value.

Returns: A list with elements `result` and `mismatch`. When the values
are equivalent, `result` is their narrowest common representation and
`mismatch` is `NULL`. Otherwise `result` is `NULL` and `mismatch` is
`list(i, j, at, reason)`: `i` and `j` (integer(1)) are the 1-based
positions in `values` of the first pair that are not equivalent; `at`
(integer) holds the 1-based positions, from the top, that lead to the
first difference inside lists and data frames, following `values[[1]]`
(it is `integer(0)` when the values differ at the top level); and
`reason` (integer(1)) is one of the `STBL_RECONCILE_*` codes.

### `to`

#### `SEXP stbl_to(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call)`

Convert `x` to the type of `to`.

Unclassed logical, integer, double, and character targets (and factor
targets) use fast C conversion routines. All other targets (Date,
POSIXct, hms, Period, list, and other classed prototypes) are delegated
to the R-level
[`stbl::to()`](https://stbl.wrangle.zone/dev/reference/to.md), which
falls back to
[`vctrs::vec_cast()`](https://vctrs.r-lib.org/reference/vec_cast.html)
for classes stbl does not handle.

The C fast paths are used only when they don't depend on `args`: with
non-empty `args` only character targets use a fast path (and only for
`allow_null` and `coerce_function`), and everything else is handled by
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md).

A bare function `x` can't be converted to its name with
`coerce_function = TRUE` because C has no call-site symbol to deparse;
that combination raises a classed `stbl-error-coerce-character` error.
To convert a function to its name, pass a quosure wrapping the function,
with the name (or `pkg::name`) as its expression, as `x`.

Arguments:

- `x`: The object to convert.

- `to`: A prototype of the target type.

- `args`: `R_NilValue` or a fully named list of extra arguments
  forwarded to the R-level
  [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) (for example,
  `list(coerce_function = TRUE)`). Pass `R_NilValue` (or an empty list)
  for none. The R-level
  [`to()`](https://stbl.wrangle.zone/dev/reference/to.md) validates the
  names.

- `x_arg`: A string naming `x` in error messages, or `R_NilValue` for
  the default.

- `to_arg`: A string naming the target in error messages, or
  `R_NilValue` for the default.

- `call`: A call or environment to mention as the source of errors, or
  `R_NilValue` for the default.

Returns: The converted object. Failures raise the same classed rlang
errors as the R-level
[`to()`](https://stbl.wrangle.zone/dev/reference/to.md).

### `stabilize`

#### `SEXP stbl_stabilize(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call)`

Convert `x` to the type of `to` and check the result.

This is like the R-level
[`stbl::stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md).
Conversion and checks happen in the R-level
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
so results and errors match it. As with stbl_to(), a bare function `x`
with `coerce_function = TRUE` raises `stbl-error-coerce-character`.

Arguments:

- `x`: The object to stabilize.

- `to`: A prototype of the target type.

- `args`: `R_NilValue` or a fully named list of the extra arguments of
  [`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md),
  including `allow_null` and `allow_na` (for example,
  `list(max_characters = 10L, allow_na = FALSE)`).

- `x_arg`: A string naming `x` in error messages, or `R_NilValue` for
  the default.

- `to_arg`: A string naming the target in error messages, or
  `R_NilValue` for the default.

- `call`: A call or environment to mention as the source of errors, or
  `R_NilValue` for the default.

Returns: The stabilized object. Failures raise the same classed rlang
errors as the R-level
[`stabilize()`](https://stbl.wrangle.zone/dev/reference/stabilize.md).

### `setup`

#### `void stbl_init_api(void)`

Look up every stbl routine.

Call this once before using any other routine, typically from your
package's `R_init_<pkg>()` function. stbl must be loaded (it is when
your package imports or depends on it, or you call
`loadNamespace("stbl")` first).

## Examples

``` r
# Create a minimal package in a temporary directory.
pkg <- file.path(tempdir(), "mypkg")
dir.create(pkg)
writeLines(c("Package: mypkg", "Version: 0.0.1"), file.path(pkg, "DESCRIPTION"))

use_stbl_c(pkg, ask = FALSE)
#> ✔ Wrote /tmp/Rtmpox62qw/mypkg/src/stbl.c, /tmp/Rtmpox62qw/mypkg/src/stbl.h, and
#>   /tmp/Rtmpox62qw/mypkg/DESCRIPTION.
#> ℹ Call `stbl_init_api()` from `R_init_<pkg>()`, and make sure stbl is loaded
#>   with your package. See `?stbl::use_stbl_c`.
list.files(file.path(pkg, "src"))
#> [1] "stbl.c" "stbl.h"

unlink(pkg, recursive = TRUE)
```
