#include "stbl.h"

/*
 * stbl_cpx_to_fct: public API entry point.
 *
 *   value:   complex vector to convert
 *   levels:  character vector of target levels, or R_NilValue (infer from
 *            data, sorted by real then imaginary part)
 *   ordered: length-1 logical; TRUE to produce an ordered factor
 *
 * Returns a named list of two vectors of length(value):
 *   $result: factor
 *   $valid:  logical -- FALSE for non-NA values whose string is not in levels
 */
SEXP stbl_cpx_to_fct(SEXP value, SEXP levels, SEXP ordered) {
  return num_to_fct(value, levels, ordered);
}

/*
 * stbl_cpx_are_fctish: public API entry point.
 *
 * Like stbl_chr_are_fctish(), applied to the values of `x` as strings.
 */
SEXP stbl_cpx_are_fctish(SEXP x, SEXP levels, SEXP to_na) {
  return atomic_are_fctish(x, levels, to_na);
}
