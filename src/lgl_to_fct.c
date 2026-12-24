#include "stbl.h"

/*
 * stbl_lgl_to_fct: public API entry point.
 *
 *   value:   logical vector to convert
 *   levels:  character vector of target levels, or R_NilValue (infer from
 *            data; "FALSE" sorts before "TRUE")
 *   ordered: length-1 logical; TRUE to produce an ordered factor
 *
 * Returns a named list of two vectors of length(value):
 *   $result: factor
 *   $valid:  logical -- FALSE for non-NA values whose string is not in levels
 */
SEXP stbl_lgl_to_fct(SEXP value, SEXP levels, SEXP ordered) {
  SEXP chr = PROTECT(Rf_coerceVector(value, STRSXP));
  SEXP out = stbl_chr_to_fct(chr, levels, ordered);
  UNPROTECT(1);
  return out;
}

/*
 * stbl_lgl_are_fctish: public API entry point.
 *
 * Like stbl_chr_are_fctish(), applied to the values of `x` as strings.
 */
SEXP stbl_lgl_are_fctish(SEXP x, SEXP levels, SEXP to_na) {
  return atomic_are_fctish(x, levels, to_na);
}
