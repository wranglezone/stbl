#ifndef STBL_H
#define STBL_H

#include <R.h>
#include <Rinternals.h>
#include <R_ext/Arith.h>
#include <R_ext/Utils.h>
#include <R_ext/Complex.h>
#include <ctype.h>
#include <math.h>
#include "stbl_names.h"

/* Valid R integer range.
 * NA_INTEGER == INT_MIN (-2147483648), so the representable range is
 * -2147483647 to 2147483647. */
#define STBL_INT_MAX  2147483647.0
#define STBL_INT_MIN -2147483647.0

/*
 * Core single-pass character-to-double checker/converter.
 *
 * Fills p_result[0..n-1] and p_valid[0..n-1]:
 *   p_result: the converted double values (NA_REAL where conversion failed)
 *   p_valid:  1 for elements that converted successfully, 0 otherwise
 *
 * NA strings pass through as NA_REAL (valid). NaN is rejected.
 */
static inline void chr_to_dbl_core(SEXP x, R_xlen_t n,
                                         double* p_result, int* p_valid) {
  for (R_xlen_t i = 0; i < n; i++) {
    SEXP xi = STRING_ELT(x, i);

    if (xi == NA_STRING) {
      p_result[i] = NA_REAL;
      p_valid[i]  = 1;
      continue;
    }

    const char* s = CHAR(xi);
    char* endptr;
    double dval = R_strtod(s, &endptr);

    if (endptr == s) {
      p_result[i] = NA_REAL;
      p_valid[i]  = 0;
      continue;
    }

    while (isspace((unsigned char)*endptr)) endptr++;

    if (*endptr != '\0' || ISNAN(dval)) {
      p_result[i] = NA_REAL;
      p_valid[i]  = 0;
      continue;
    }

    p_result[i] = dval;
    p_valid[i]  = 1;
  }
}

/*
 * Core single-pass character-to-integer checker/converter.
 *
 * Fills p_result[0..n-1], p_non_number[0..n-1], p_bad_precision[0..n-1].
 * NA strings pass through as NA_INTEGER (both flags 0).
 */
static inline void chr_to_int_core(SEXP x, R_xlen_t n,
                                         int* p_result,
                                         int* p_non_number,
                                         int* p_bad_precision) {
  for (R_xlen_t i = 0; i < n; i++) {
    SEXP xi = STRING_ELT(x, i);

    if (xi == NA_STRING) {
      p_result[i]        = NA_INTEGER;
      p_non_number[i]    = 0;
      p_bad_precision[i] = 0;
      continue;
    }

    const char* s = CHAR(xi);
    char* endptr;
    double dval = R_strtod(s, &endptr);

    if (endptr == s) {
      p_result[i]        = NA_INTEGER;
      p_non_number[i]    = 1;
      p_bad_precision[i] = 0;
      continue;
    }

    while (isspace((unsigned char)*endptr)) endptr++;

    if (*endptr != '\0' || ISNAN(dval)) {
      p_result[i]        = NA_INTEGER;
      p_non_number[i]    = 1;
      p_bad_precision[i] = 0;
      continue;
    }

    p_non_number[i] = 0;

    if (!R_FINITE(dval) || dval < STBL_INT_MIN || dval > STBL_INT_MAX) {
      p_result[i]        = NA_INTEGER;
      p_bad_precision[i] = 1;
      continue;
    }

    int ival = (int)dval;
    if ((double)ival != dval) {
      p_result[i]        = NA_INTEGER;
      p_bad_precision[i] = 1;
      continue;
    }

    p_result[i]        = ival;
    p_bad_precision[i] = 0;
  }
}

/* Case-insensitive check for "T" or "TRUE" */
static inline int is_true_str(const char* s) {
  if ((s[0] == 'T' || s[0] == 't') && s[1] == '\0') return 1;
  if ((s[0] == 'T' || s[0] == 't') &&
      (s[1] == 'R' || s[1] == 'r') &&
      (s[2] == 'U' || s[2] == 'u') &&
      (s[3] == 'E' || s[3] == 'e') &&
      s[4] == '\0') return 1;
  return 0;
}

/* Case-insensitive check for "F" or "FALSE" */
static inline int is_false_str(const char* s) {
  if ((s[0] == 'F' || s[0] == 'f') && s[1] == '\0') return 1;
  if ((s[0] == 'F' || s[0] == 'f') &&
      (s[1] == 'A' || s[1] == 'a') &&
      (s[2] == 'L' || s[2] == 'l') &&
      (s[3] == 'S' || s[3] == 's') &&
      (s[4] == 'E' || s[4] == 'e') &&
      s[5] == '\0') return 1;
  return 0;
}

/*
 * Core single-pass character-to-logical checker/converter.
 *
 * Fills p_result[0..n-1] and p_valid[0..n-1].
 * NA strings pass through as NA_LOGICAL (valid).
 */
static inline void chr_to_lgl_core(SEXP x, R_xlen_t n,
                                         int* p_result, int* p_valid) {
  for (R_xlen_t i = 0; i < n; i++) {
    SEXP xi = STRING_ELT(x, i);

    if (xi == NA_STRING) {
      p_result[i] = NA_LOGICAL;
      p_valid[i]  = 1;
      continue;
    }

    const char* s = CHAR(xi);

    if (is_true_str(s)) {
      p_result[i] = 1;
      p_valid[i]  = 1;
      continue;
    }

    if (is_false_str(s)) {
      p_result[i] = 0;
      p_valid[i]  = 1;
      continue;
    }

    char* endptr;
    double dval = R_strtod(s, &endptr);
    if (endptr == s) {
      p_result[i] = NA_LOGICAL;
      p_valid[i]  = 0;
      continue;
    }
    while (isspace((unsigned char)*endptr)) endptr++;
    if (*endptr == '\0' && !ISNAN(dval)) {
      p_result[i] = (dval != 0.0) ? 1 : 0;
      p_valid[i]  = 1;
    } else {
      p_result[i] = NA_LOGICAL;
      p_valid[i]  = 0;
    }
  }
}

/*
 * Core single-pass complex-to-logical checker/converter.
 *
 * NA (either part NaN) passes through as NA_LOGICAL (valid). A non-zero
 * imaginary part is invalid.
 */
static inline void cpx_to_lgl_core(SEXP x, R_xlen_t n,
                                   int* p_result, int* p_valid) {
  Rcomplex* px = COMPLEX(x);
  for (R_xlen_t i = 0; i < n; i++) {
    if (ISNAN(px[i].r) || ISNAN(px[i].i)) {
      p_result[i] = NA_LOGICAL;
      p_valid[i]  = 1;
    } else if (px[i].i != 0.0) {
      p_result[i] = NA_LOGICAL;
      p_valid[i]  = 0;
    } else {
      p_result[i] = (px[i].r != 0.0) ? 1 : 0;
      p_valid[i]  = 1;
    }
  }
}

/* Routines that other routines build on. */
/* chr -> * */
SEXP stbl_chr_to_fct(SEXP value, SEXP levels, SEXP ordered);
SEXP stbl_chr_are_fctish(SEXP x, SEXP levels, SEXP to_na);

/* cpx -> * */
SEXP stbl_cpx_to_lgl(SEXP x);

/* dbl -> * */
SEXP stbl_dbl_to_lgl(SEXP x);
SEXP stbl_dbl_are_lglish(SEXP x);

/* fct -> * */
SEXP stbl_fct_to_chr(SEXP x);

/* lst -> * */
SEXP stbl_lst_to_chr(SEXP x);
SEXP stbl_lst_to_dbl(SEXP x);
SEXP stbl_lst_to_fct(SEXP x);
SEXP stbl_lst_to_int(SEXP x);
SEXP stbl_lst_to_lgl(SEXP x);

/* Shared by the double and complex factor routines (defined in dbl_to_fct.c). */
SEXP num_to_fct(SEXP x, SEXP levels, SEXP ordered);

/* stbl_chr_are_fctish() for any atomic vector, compared as strings. */
static inline SEXP atomic_are_fctish(SEXP x, SEXP levels, SEXP to_na) {
  SEXP chr = PROTECT(Rf_coerceVector(x, STRSXP));
  SEXP out = stbl_chr_are_fctish(chr, levels, to_na);
  UNPROTECT(1);
  return out;
}

/*
 * Recursively unwrap singly-nested lists to reach a leaf element.
 *
 * If x is a VECSXP with exactly one element, unwraps that element and
 * recurses. Returns R_NilValue when a VECSXP has length != 1, signalling
 * that the element cannot be reduced to a single scalar. Non-list values
 * are returned unchanged.
 */
static inline SEXP lst_unwrap_elem(SEXP x) {
  while (TYPEOF(x) == VECSXP) {
    if (XLENGTH(x) != 1) return R_NilValue;
    x = VECTOR_ELT(x, 0);
  }
  return x;
}

/*
 * Build the standard list(result = ..., valid = ...) return value used by
 * all stbl_lst_to_* routines. Names of `x`, the incoming list, are copied onto
 * result. Caller must have already PROTECTed both result and valid.
 */
static inline SEXP lst_build_out(SEXP x, SEXP result, SEXP valid) {
  copy_names(x, result);
  SEXP out   = PROTECT(Rf_allocVector(VECSXP, 2));
  SEXP names = PROTECT(Rf_allocVector(STRSXP, 2));
  SET_VECTOR_ELT(out, 0, result);
  SET_VECTOR_ELT(out, 1, valid);
  SET_STRING_ELT(names, 0, Rf_mkChar("result"));
  SET_STRING_ELT(names, 1, Rf_mkChar("valid"));
  Rf_setAttrib(out, R_NamesSymbol, names);
  UNPROTECT(2);
  return out;
}

/*
 * Set the class and levels attributes on a pre-populated integer codes SEXP,
 * making it a factor or ordered factor. Caller must PROTECT codes before
 * calling; this function is internally balanced (no net change to the protect
 * stack on return).
 *
 * lev:        STRSXP of level labels (need not be protected by caller; it is
 *             only read, not stored beyond Rf_setAttrib's own bookkeeping).
 * is_ordered: non-zero to produce an ordered factor.
 */
static inline void set_factor_attribs (SEXP codes, SEXP lev, int is_ordered) {
  Rf_setAttrib(codes, R_LevelsSymbol, lev);
  if (is_ordered) {
    SEXP cls = PROTECT(Rf_allocVector(STRSXP, 2));
    SET_STRING_ELT(cls, 0, Rf_mkChar("ordered"));
    SET_STRING_ELT(cls, 1, Rf_mkChar("factor"));
    Rf_setAttrib(codes, R_ClassSymbol, cls);
    UNPROTECT(1);
  } else {
    SEXP cls = PROTECT(Rf_mkString("factor"));
    Rf_setAttrib(codes, R_ClassSymbol, cls);
    UNPROTECT(1);
  }
}

/*
 * Build and signal a classed error condition from C (defined in signal.c).
 * See that file for full documentation.
 */
SEXP signal_classed_error(const char* cls0);

/*
 * Evaluate the R function `fn` from the stbl namespace as
 * fn(x, .to, x_arg, to_arg, call, <args>...) (defined in utils.c).
 * See that file for full documentation.
 */
SEXP stbl_stabilize(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call);
SEXP eval_r_fn(const char* fn, SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call, SEXP args);

#endif /* STBL_H */
