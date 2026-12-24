#include "stbl.h"

/*
 * stbl_lst_to_lgl: public API entry point.
 *
 * Converts a list to a named list:
 *   $result: logical vector
 *   $valid:  logical vector -- TRUE for elements that were successfully
 *            converted, FALSE otherwise
 *
 * Two input shapes are accepted:
 *
 *   1. A flat list of scalars (any length). Each element must be a
 *      length-1 atomic value convertible to logical (or a singly-nested
 *      list that unwraps to one); elements that are not produce
 *      NA / valid = FALSE.
 *
 *   2. A one-element list whose single element is a convertible atomic
 *      vector of any length. The vector is unpacked and each of its
 *      elements is processed individually, yielding an output of the
 *      same length as the vector.
 *
 * Conversion rules (per element, same as stbl_y_to_lgl):
 *   logical   -> direct (always valid)
 *   integer   -> dbl_to_lgl integer path (always valid)
 *   double    -> dbl_to_lgl (always valid)
 *   character -> chr_to_lgl (valid if TRUE/FALSE/T/F/numeric string)
 *   factor    -> fct_to_lgl via level string (valid if level is lgl-ish)
 *   complex   -> cpx_to_lgl (valid if Im == 0 or NA)
 *   nested list (VECSXP length 1) -> unwrap and apply above rules
 *   other / multi-element in a non-singleton list: NA, valid = FALSE
 */

/* Fill p_r[0..m-1] and p_v[0..m-1] by unpacking the atomic vector elem. */
static void lst_to_lgl_fill_vec(SEXP elem, R_xlen_t m, int* p_r, int* p_v) {
  /* Factor: convert to lgl via level strings. */
  if (TYPEOF(elem) == INTSXP) {
    SEXP levels = Rf_getAttrib(elem, R_LevelsSymbol);
    if (!Rf_isNull(levels)) {
      SEXP lvl_strs = PROTECT(Rf_allocVector(STRSXP, m));
      int* codes = INTEGER(elem);
      for (R_xlen_t j = 0; j < m; j++) {
        SET_STRING_ELT(lvl_strs, j,
          codes[j] == NA_INTEGER ? NA_STRING : STRING_ELT(levels, codes[j] - 1));
      }
      chr_to_lgl_core(lvl_strs, m, p_r, p_v);
      UNPROTECT(1);
      return;
    }
  }

  switch (TYPEOF(elem)) {
    case LGLSXP: {
      int* src = LOGICAL(elem);
      for (R_xlen_t j = 0; j < m; j++) { p_r[j] = src[j]; p_v[j] = 1; }
      break;
    }
    case INTSXP: {
      int* src = INTEGER(elem);
      for (R_xlen_t j = 0; j < m; j++) {
        p_r[j] = (src[j] == NA_INTEGER) ? NA_LOGICAL : (src[j] != 0 ? 1 : 0);
        p_v[j] = 1;
      }
      break;
    }
    case REALSXP: {
      double* src = REAL(elem);
      for (R_xlen_t j = 0; j < m; j++) {
        p_r[j] = ISNAN(src[j]) ? NA_LOGICAL : (src[j] != 0.0 ? 1 : 0);
        p_v[j] = 1;
      }
      break;
    }
    case STRSXP: {
      chr_to_lgl_core(elem, m, p_r, p_v);
      break;
    }
    case CPLXSXP: {
      cpx_to_lgl_core(elem, m, p_r, p_v);
      break;
    }
    /* default: caller already checked is_convertible; unreachable. */
  }
}

SEXP stbl_lst_to_lgl(SEXP x) {
  R_xlen_t n = XLENGTH(x);

  /* Single-vector unpack: one-element list whose element is a convertible
   * atomic vector of length != 1. */
  if (n == 1) {
    SEXP elem = VECTOR_ELT(x, 0);
    R_xlen_t m = Rf_isVectorAtomic(elem) ? XLENGTH(elem) : 0;
    if (m != 1) {
      SEXPTYPE t = TYPEOF(elem);
      int convertible = (t == LGLSXP || t == INTSXP ||
                       t == REALSXP || t == STRSXP ||
                       t == CPLXSXP);
      if (convertible) {
        SEXP result = PROTECT(Rf_allocVector(LGLSXP, m));
        SEXP valid  = PROTECT(Rf_allocVector(LGLSXP, m));
        lst_to_lgl_fill_vec(elem, m, LOGICAL(result), LOGICAL(valid));
        SEXP out = lst_build_out(x, result, valid);
        UNPROTECT(2);
        return out;
      }
    }
  }

  /* Flat list of scalars: per-element logic with VECSXP unwrapping. */
  SEXP result = PROTECT(Rf_allocVector(LGLSXP, n));
  SEXP valid  = PROTECT(Rf_allocVector(LGLSXP, n));
  int* p_r = LOGICAL(result);
  int* p_v = LOGICAL(valid);

  for (R_xlen_t i = 0; i < n; i++) {
    SEXP elem = lst_unwrap_elem(VECTOR_ELT(x, i));
    if (elem == R_NilValue || !Rf_isVectorAtomic(elem) || XLENGTH(elem) != 1) {
      p_r[i] = NA_LOGICAL;
      p_v[i] = 0;
      continue;
    }

    /* Detect factors before dispatching on TYPEOF, since factors are INTSXP. */
    if (TYPEOF(elem) == INTSXP) {
      SEXP levels = Rf_getAttrib(elem, R_LevelsSymbol);
      if (!Rf_isNull(levels)) {
        int code = INTEGER(elem)[0];
        if (code == NA_INTEGER) {
          p_r[i] = NA_LOGICAL;
          p_v[i] = 1;
        } else {
          SEXP lvl = PROTECT(Rf_ScalarString(STRING_ELT(levels, code - 1)));
          chr_to_lgl_core(lvl, 1, &p_r[i], &p_v[i]);
          UNPROTECT(1);
        }
        continue;
      }
    }

    switch (TYPEOF(elem)) {
      case LGLSXP: {
        p_r[i] = LOGICAL(elem)[0];
        p_v[i] = 1;
        break;
      }
      case INTSXP: {
        int v = INTEGER(elem)[0];
        p_r[i] = (v == NA_INTEGER) ? NA_LOGICAL : (v != 0 ? 1 : 0);
        p_v[i] = 1;
        break;
      }
      case REALSXP: {
        double v = REAL(elem)[0];
        p_r[i] = ISNAN(v) ? NA_LOGICAL : (v != 0.0 ? 1 : 0);
        p_v[i] = 1;
        break;
      }
      case STRSXP: {
        chr_to_lgl_core(elem, 1, &p_r[i], &p_v[i]);
        break;
      }
      case CPLXSXP: {
        cpx_to_lgl_core(elem, 1, &p_r[i], &p_v[i]);
        break;
      }
      default:
        p_r[i] = NA_LOGICAL;
        p_v[i] = 0;
        break;
    }
  }

  SEXP out = lst_build_out(x, result, valid);
  UNPROTECT(2);
  return out;
}

/*
 * stbl_lst_are_lglish: public API entry point.
 *
 * Returns the `valid` element of stbl_lst_to_lgl(x), so its length is that of
 * the converted result (which differs from length(x) when a single vector is
 * unpacked).
 */
SEXP stbl_lst_are_lglish(SEXP x) {
  SEXP res = PROTECT(stbl_lst_to_lgl(x));
  SEXP valid = VECTOR_ELT(res, 1);
  UNPROTECT(1);
  return valid;
}
