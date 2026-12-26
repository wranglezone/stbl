# Unexported wrappers around the public C routines, used to drive test coverage.
# Each to_* wrapper returns list(result = <type>, valid = <lgl>) from the C
# callable.

# chr -> * ----

#' Call the C routine to convert a vector to another type
#'
#' @param args (`list` or `NULL`) Extra named arguments forwarded to [to()] or
#'   [stabilize()].
#' @inheritParams .shared-params
#'
#' @returns `.x_to_y()`: A list with two elements: `result`, the converted
#'   vector, and `valid`, a logical vector indicating whether each element was
#'   successfully converted without losing information. `.x_are_yish()`: A
#'   logical vector indicating whether each element of `x` can be converted to
#'   the target type. `.chr_to_date()`, `.chr_to_dttm()`, `.chr_to_time()`, and
#'   `.chr_to_dur()` also return a list with `result` and `valid`, but `result`
#'   is a number of days (`.chr_to_date()`) or seconds since the epoch
#'   (`.chr_to_dttm()`, `.chr_to_time()`), or a list of six vectors of duration
#'   components (`.chr_to_dur()`). `.chr_to_dttm()` adds `local`, a logical
#'   vector flagging elements parsed without a UTC offset. `.chr_to_date()` and
#'   `.chr_to_dttm()` return `NULL` if `formats` contains a specifier other than
#'   literals and `%Y`, `%y`, `%m`, `%d`, `%H`, `%M`, `%S` (each at most once;
#'   `.chr_to_date()` also needs a year, month, and day). `.chr_are_dateish()`,
#'   `.chr_are_dttmish()`, `.chr_are_timeish()`, and `.chr_are_durish()` return
#'   a logical vector (the `valid` element of the matching `.chr_to_*()`
#'   function); `.chr_are_dateish()` and `.chr_are_dttmish()` return `NULL` if
#'   `formats` contains an unsupported format, and `.chr_are_dttmish()` does not
#'   check wall-clock times against a time zone. `.check_min_dbl()`,
#'   `.check_max_dbl()`, `.check_min_dbl_exclusive()`,
#'   `.check_max_dbl_exclusive()`, and `.check_range_dbl()`: `NULL` if all
#'   values pass the check, otherwise a vector of failing indices.
#' @keywords internal
#' @name c_x_to_y
.chr_to_date <- function(x, formats = "%Y-%m-%d") {
  .Call(stbl_chr_to_date, x, formats)
}

#' @rdname c_x_to_y
.chr_are_dateish <- function(x, formats = "%Y-%m-%d") {
  .Call(stbl_chr_are_dateish, x, formats)
}

#' @rdname c_x_to_y
.chr_to_dbl <- function(x) {
  .Call(stbl_chr_to_dbl, x)
}

#' @rdname c_x_to_y
.chr_are_dblish <- function(x) {
  .Call(stbl_chr_are_dblish, x)
}

#' @rdname c_x_to_y
.chr_to_dttm <- function(x, formats = NULL) {
  .Call(stbl_chr_to_dttm, x, formats)
}

#' @rdname c_x_to_y
.chr_are_dttmish <- function(x, formats = NULL) {
  .Call(stbl_chr_are_dttmish, x, formats)
}

#' @rdname c_x_to_y
.chr_to_dur <- function(x) {
  .Call(stbl_chr_to_dur, x)
}

#' @rdname c_x_to_y
.chr_are_durish <- function(x) {
  .Call(stbl_chr_are_durish, x)
}

#' @rdname c_x_to_y
.chr_to_fct <- function(x, levels = NULL, ordered = FALSE) {
  .Call(stbl_chr_to_fct, x, levels, ordered)
}

#' @rdname c_x_to_y
.chr_are_fctish <- function(x, levels = NULL, to_na = character()) {
  .Call(stbl_chr_are_fctish, x, levels, to_na)
}

#' @rdname c_x_to_y
.chr_to_fn <- function(x, definition_env = rlang::global_env()) {
  .Call(stbl_chr_to_fn, x, definition_env)
}

#' @rdname c_x_to_y
.chr_are_fnish <- function(x) {
  .Call(stbl_chr_are_fnish, x)
}

#' @rdname c_x_to_y
.chr_to_int <- function(x) {
  .Call(stbl_chr_to_int, x)
}

#' @rdname c_x_to_y
.chr_are_intish <- function(x) {
  .Call(stbl_chr_are_intish, x)
}

#' @rdname c_x_to_y
.chr_to_lgl <- function(x) {
  .Call(stbl_chr_to_lgl, x)
}

#' @rdname c_x_to_y
.chr_are_lglish <- function(x) {
  .Call(stbl_chr_are_lglish, x)
}

#' @rdname c_x_to_y
.chr_to_time <- function(x) {
  .Call(stbl_chr_to_time, x)
}

#' @rdname c_x_to_y
.chr_are_timeish <- function(x) {
  .Call(stbl_chr_are_timeish, x)
}

# cpx -> * ----

#' @rdname c_x_to_y
.cpx_to_chr <- function(x) {
  .Call(stbl_cpx_to_chr, x)
}

#' @rdname c_x_to_y
.cpx_are_chrish <- function(x) {
  .Call(stbl_cpx_are_chrish, x)
}

#' @rdname c_x_to_y
.cpx_to_dbl <- function(x) {
  .Call(stbl_cpx_to_dbl, x)
}

#' @rdname c_x_to_y
.cpx_are_dblish <- function(x) {
  .Call(stbl_cpx_are_dblish, x)
}

#' @rdname c_x_to_y
.cpx_to_fct <- function(x, levels = NULL, ordered = FALSE) {
  .Call(stbl_cpx_to_fct, x, levels, ordered)
}

#' @rdname c_x_to_y
.cpx_are_fctish <- function(x, levels = NULL, to_na = character()) {
  .Call(stbl_cpx_are_fctish, x, levels, to_na)
}

#' @rdname c_x_to_y
.cpx_to_int <- function(x) {
  .Call(stbl_cpx_to_int, x)
}

#' @rdname c_x_to_y
.cpx_are_intish <- function(x) {
  .Call(stbl_cpx_are_intish, x)
}

#' @rdname c_x_to_y
.cpx_to_lgl <- function(x) {
  .Call(stbl_cpx_to_lgl, x)
}

#' @rdname c_x_to_y
.cpx_are_lglish <- function(x) {
  .Call(stbl_cpx_are_lglish, x)
}

# dbl -> * ----

#' @rdname c_x_to_y
.dbl_to_chr <- function(x) {
  .Call(stbl_dbl_to_chr, x)
}

#' @rdname c_x_to_y
.dbl_are_chrish <- function(x) {
  .Call(stbl_dbl_are_chrish, x)
}

#' @rdname c_x_to_y
.dbl_to_fct <- function(x, levels = NULL, ordered = FALSE) {
  .Call(stbl_dbl_to_fct, x, levels, ordered)
}

#' @rdname c_x_to_y
.dbl_are_fctish <- function(x, levels = NULL, to_na = character()) {
  .Call(stbl_dbl_are_fctish, x, levels, to_na)
}

#' @rdname c_x_to_y
.dbl_to_int <- function(x) {
  .Call(stbl_dbl_to_int, x)
}

#' @rdname c_x_to_y
.dbl_are_intish <- function(x) {
  .Call(stbl_dbl_are_intish, x)
}

#' @rdname c_x_to_y
.dbl_to_lgl <- function(x) {
  .Call(stbl_dbl_to_lgl, x)
}

#' @rdname c_x_to_y
.dbl_are_lglish <- function(x) {
  .Call(stbl_dbl_are_lglish, x)
}

# fct -> * ----

#' @rdname c_x_to_y
.fct_to_chr <- function(x) {
  .Call(stbl_fct_to_chr, x)
}

#' @rdname c_x_to_y
.fct_are_chrish <- function(x) {
  .Call(stbl_fct_are_chrish, x)
}

#' @rdname c_x_to_y
.fct_to_dbl <- function(x) {
  .Call(stbl_fct_to_dbl, x)
}

#' @rdname c_x_to_y
.fct_are_dblish <- function(x) {
  .Call(stbl_fct_are_dblish, x)
}

#' @rdname c_x_to_y
.fct_to_fct <- function(x, levels = NULL, ordered = FALSE) {
  .Call(stbl_fct_to_fct, x, levels, ordered)
}

#' @rdname c_x_to_y
.fct_are_fctish <- function(x, levels = NULL, to_na = character()) {
  .Call(stbl_fct_are_fctish, x, levels, to_na)
}

#' @rdname c_x_to_y
.fct_to_int <- function(x) {
  .Call(stbl_fct_to_int, x)
}

#' @rdname c_x_to_y
.fct_are_intish <- function(x) {
  .Call(stbl_fct_are_intish, x)
}

#' @rdname c_x_to_y
.fct_to_lgl <- function(x) {
  .Call(stbl_fct_to_lgl, x)
}

#' @rdname c_x_to_y
.fct_are_lglish <- function(x) {
  .Call(stbl_fct_are_lglish, x)
}

# int -> * ----

#' @rdname c_x_to_y
.int_to_chr <- function(x) {
  .Call(stbl_int_to_chr, x)
}

#' @rdname c_x_to_y
.int_are_chrish <- function(x) {
  .Call(stbl_int_are_chrish, x)
}

#' @rdname c_x_to_y
.int_to_dbl <- function(x) {
  .Call(stbl_int_to_dbl, x)
}

#' @rdname c_x_to_y
.int_are_dblish <- function(x) {
  .Call(stbl_int_are_dblish, x)
}

#' @rdname c_x_to_y
.int_to_fct <- function(x, to = NULL, ordered = FALSE) {
  .Call(stbl_int_to_fct, x, to, ordered)
}

#' @rdname c_x_to_y
.int_are_fctish <- function(x, levels = NULL, to_na = character()) {
  .Call(stbl_int_are_fctish, x, levels, to_na)
}

#' @rdname c_x_to_y
.int_to_lgl <- function(x) {
  .Call(stbl_int_to_lgl, x)
}

#' @rdname c_x_to_y
.int_are_lglish <- function(x) {
  .Call(stbl_int_are_lglish, x)
}

# lgl -> * ----

#' @rdname c_x_to_y
.lgl_to_chr <- function(x) {
  .Call(stbl_lgl_to_chr, x)
}

#' @rdname c_x_to_y
.lgl_are_chrish <- function(x) {
  .Call(stbl_lgl_are_chrish, x)
}

#' @rdname c_x_to_y
.lgl_to_dbl <- function(x) {
  .Call(stbl_lgl_to_dbl, x)
}

#' @rdname c_x_to_y
.lgl_are_dblish <- function(x) {
  .Call(stbl_lgl_are_dblish, x)
}

#' @rdname c_x_to_y
.lgl_to_fct <- function(x, levels = NULL, ordered = FALSE) {
  .Call(stbl_lgl_to_fct, x, levels, ordered)
}

#' @rdname c_x_to_y
.lgl_are_fctish <- function(x, levels = NULL, to_na = character()) {
  .Call(stbl_lgl_are_fctish, x, levels, to_na)
}

#' @rdname c_x_to_y
.lgl_to_int <- function(x) {
  .Call(stbl_lgl_to_int, x)
}

#' @rdname c_x_to_y
.lgl_are_intish <- function(x) {
  .Call(stbl_lgl_are_intish, x)
}

# lst -> * ----

#' @rdname c_x_to_y
.lst_to_chr <- function(x) {
  .Call(stbl_lst_to_chr, x)
}

#' @rdname c_x_to_y
.lst_are_chrish <- function(x) {
  .Call(stbl_lst_are_chrish, x)
}

#' @rdname c_x_to_y
.lst_to_dbl <- function(x) {
  .Call(stbl_lst_to_dbl, x)
}

#' @rdname c_x_to_y
.lst_are_dblish <- function(x) {
  .Call(stbl_lst_are_dblish, x)
}

#' @rdname c_x_to_y
.lst_to_fct <- function(x) {
  .Call(stbl_lst_to_fct, x)
}

#' @rdname c_x_to_y
.lst_are_fctish <- function(x, levels = NULL, to_na = character()) {
  .Call(stbl_lst_are_fctish, x, levels, to_na)
}

#' @rdname c_x_to_y
.lst_to_int <- function(x) {
  .Call(stbl_lst_to_int, x)
}

#' @rdname c_x_to_y
.lst_are_intish <- function(x) {
  .Call(stbl_lst_are_intish, x)
}

#' @rdname c_x_to_y
.lst_to_lgl <- function(x) {
  .Call(stbl_lst_to_lgl, x)
}

#' @rdname c_x_to_y
.lst_are_lglish <- function(x) {
  .Call(stbl_lst_are_lglish, x)
}

# range checks ----

#' @rdname c_x_to_y
.check_min_dbl <- function(x, min_val) {
  .Call(stbl_check_min_dbl, x, min_val)
}

#' @rdname c_x_to_y
.check_max_dbl <- function(x, max_val) {
  .Call(stbl_check_max_dbl, x, max_val)
}

#' @rdname c_x_to_y
.check_min_dbl_exclusive <- function(x, min_val) {
  .Call(stbl_check_min_dbl_exclusive, x, min_val)
}

#' @rdname c_x_to_y
.check_max_dbl_exclusive <- function(x, max_val) {
  .Call(stbl_check_max_dbl_exclusive, x, max_val)
}

#' @rdname c_x_to_y
.check_range_dbl <- function(x, bound, direction, exclusive = FALSE) {
  .Call(stbl_check_range_dbl, x, bound, direction, exclusive)
}

# reconcile ----

#' Call the C routine that reconciles equivalent values
#'
#' @param values `(list)` At least one value.
#'
#' @returns A list with two elements. `result` is the narrowest common
#'   representation of `values`, and `mismatch` is `NULL`, if every value is
#'   equivalent to every other value. Otherwise `result` is `NULL` and
#'   `mismatch` is a list with the positions `i` and `j` of the first pair of
#'   values that disagree, the positions `at` of the first difference inside
#'   lists and data frames, and an integer `reason` code (see `stbl.h`).
#' @keywords internal
.reconcile <- function(values) {
  .Call(stbl_reconcile, values)
}

# stbl_to ----

#' @rdname c_x_to_y
.stbl_to <- function(
  x,
  to,
  args = NULL,
  x_arg = NULL,
  to_arg = NULL,
  call = NULL
) {
  .Call(stbl_to, x, to, args, x_arg, to_arg, call)
}

# stbl_stabilize ----

#' @rdname c_x_to_y
.stbl_stabilize <- function(
  x,
  to,
  args = NULL,
  x_arg = NULL,
  to_arg = NULL,
  call = NULL
) {
  .Call(stbl_stabilize, x, to, args, x_arg, to_arg, call)
}
