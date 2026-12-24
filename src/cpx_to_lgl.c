#include "stbl.h"

/*
 * stbl_cpx_to_lgl: public API entry point.
 *
 * Returns a named list of two vectors of length(x):
 *   $result: logical -- 0+0i -> FALSE, other real values -> TRUE, NA where the
 *            input is NA or can't be converted
 *   $valid:  logical -- FALSE for elements with a non-zero imaginary part
 */
SEXP stbl_cpx_to_lgl(SEXP x) {
  R_xlen_t n = XLENGTH(x);
  SEXP result = PROTECT(Rf_allocVector(LGLSXP, n));
  SEXP valid  = PROTECT(Rf_allocVector(LGLSXP, n));
  cpx_to_lgl_core(x, n, LOGICAL(result), LOGICAL(valid));
  SEXP out = lst_build_out(x, result, valid);
  UNPROTECT(2);
  return out;
}

/*
 * stbl_cpx_are_lglish: public API entry point.
 *
 * Returns a logical vector of length(x) that is TRUE for NA elements and
 * elements with a zero imaginary part.
 */
SEXP stbl_cpx_are_lglish(SEXP x) {
  SEXP res = PROTECT(stbl_cpx_to_lgl(x));
  SEXP valid = VECTOR_ELT(res, 1);
  UNPROTECT(1);
  return valid;
}
