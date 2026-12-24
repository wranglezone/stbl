#include "stbl.h"

/*
 * stbl_cpx_to_chr: public API entry point.
 *
 * Returns a named list of two vectors of length(x):
 *   $result: character -- formatted as by as.character(); NA passes through
 *            as NA_character_
 *   $valid:  logical -- always TRUE (every complex is chr-ish)
 */
SEXP stbl_cpx_to_chr(SEXP x) {
  R_xlen_t n = XLENGTH(x);
  SEXP result = PROTECT(Rf_coerceVector(x, STRSXP));
  SEXP valid = PROTECT(Rf_allocVector(LGLSXP, n));
  int* p = LOGICAL(valid);
  for (R_xlen_t i = 0; i < n; i++) p[i] = 1;
  SEXP out = lst_build_out(x, result, valid);
  UNPROTECT(2);
  return out;
}

/*
 * stbl_cpx_are_chrish: public API entry point.
 *
 * All complex numbers are chr-ish. Returns a logical vector of length(x) filled
 * with TRUE.
 */
SEXP stbl_cpx_are_chrish(SEXP x) {
  R_xlen_t n = XLENGTH(x);
  SEXP result = PROTECT(Rf_allocVector(LGLSXP, n));
  int* p = LOGICAL(result);
  for (R_xlen_t i = 0; i < n; i++) p[i] = 1;
  UNPROTECT(1);
  return result;
}
