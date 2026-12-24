#include "stbl.h"

/*
 * Convert a double or complex vector to a factor. When `levels` is R_NilValue
 * they are inferred in numeric order (as factor() does), not in the
 * lexicographic order that stbl_chr_to_fct() would use.
 */
SEXP num_to_fct(SEXP x, SEXP levels, SEXP ordered) {
  R_xlen_t n = XLENGTH(x);
  SEXP chr = PROTECT(Rf_coerceVector(x, STRSXP));
  SEXP lev = levels;

  if (Rf_isNull(levels)) {
    int* order = (int*) R_alloc((size_t)n, sizeof(int));
    R_orderVector1(order, (int)n, x, TRUE, FALSE);
    SEXP* uniq = (SEXP*) R_alloc(n, sizeof(SEXP));
    R_xlen_t nuniq = 0;
    for (R_xlen_t i = 0; i < n; i++) {
      SEXP xi = STRING_ELT(chr, order[i]);
      if (xi == NA_STRING) continue;
      int seen = 0;
      for (R_xlen_t j = 0; j < nuniq && !seen; j++) seen = (uniq[j] == xi);
      if (!seen) uniq[nuniq++] = xi;
    }
    lev = Rf_allocVector(STRSXP, nuniq);
    PROTECT(lev);
    for (R_xlen_t k = 0; k < nuniq; k++) SET_STRING_ELT(lev, k, uniq[k]);
  } else {
    PROTECT(lev);
  }

  SEXP out = stbl_chr_to_fct(chr, lev, ordered);
  UNPROTECT(2);
  return out;
}

/*
 * stbl_dbl_to_fct: public API entry point.
 *
 *   value:   double vector to convert
 *   levels:  character vector of target levels, or R_NilValue (infer from
 *            data, sorted numerically)
 *   ordered: length-1 logical; TRUE to produce an ordered factor
 *
 * Returns a named list of two vectors of length(value):
 *   $result: factor
 *   $valid:  logical -- FALSE for non-NA values whose string is not in levels
 */
SEXP stbl_dbl_to_fct(SEXP value, SEXP levels, SEXP ordered) {
  return num_to_fct(value, levels, ordered);
}

/*
 * stbl_dbl_are_fctish: public API entry point.
 *
 * Like stbl_chr_are_fctish(), applied to the values of `x` as strings.
 */
SEXP stbl_dbl_are_fctish(SEXP x, SEXP levels, SEXP to_na) {
  return atomic_are_fctish(x, levels, to_na);
}
