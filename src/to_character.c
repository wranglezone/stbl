#include <string.h>
#include "to.h"

SEXP stbl_cpx_to_chr(SEXP x);
SEXP stbl_dbl_to_chr(SEXP x);
SEXP stbl_fct_to_chr(SEXP x);
SEXP stbl_int_to_chr(SEXP x);
SEXP stbl_lgl_to_chr(SEXP x);
SEXP stbl_lst_to_chr(SEXP x);

/**
 * @brief Convert any supported vector to character.
 *
 * Accepted source types and their behaviour:
 *   - character: returned unchanged.
 *   - integer:   formatted as decimal integers ("1", "-3", NA -> NA_character_).
 *                Always succeeds.
 *   - factor:    level label strings are extracted. Always succeeds.
 *   - double:    formatted by R's default rules (same as as.character()).
 *                Always succeeds.
 *   - logical:   "TRUE", "FALSE", or NA_character_. Always succeeds.
 *   - complex:   formatted as by as.character(). Always succeeds.
 *   - list:      each element must be a character scalar (or a one-element
 *                list/vector that unpacks to one). Fails (via to_fail()) for
 *                elements that cannot be reduced to a single string.
 *
 * @param x  The vector to convert.
 * @param to,x_arg,to_arg,call  Context forwarded to the R-level to() on failure.
 * @return   A character vector of the same length as @p x.
 * @note     On failure, re-runs the R-level to() so the rlang error is thrown
 *           from one place.
 */
SEXP to_character(SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call) {
  int x_type = TYPEOF(x);
  SEXP res;

  if (x_type == STRSXP) return x;
  if (x_type == INTSXP) {
    if (Rf_inherits(x, "factor")) {
      res = PROTECT(stbl_fct_to_chr(x));
      SEXP out = result_of(res);
      UNPROTECT(1);
      return out;
    }
    res = PROTECT(stbl_int_to_chr(x));
    SEXP out = result_of(res);
    UNPROTECT(1);
    return out;
  }
  if (x_type == REALSXP) {
    res = PROTECT(stbl_dbl_to_chr(x));
    SEXP out = result_of(res);
    UNPROTECT(1);
    return out;
  }
  if (x_type == LGLSXP) {
    res = PROTECT(stbl_lgl_to_chr(x));
    SEXP out = result_of(res);
    UNPROTECT(1);
    return out;
  }
  if (x_type == CPLXSXP) {
    res = PROTECT(stbl_cpx_to_chr(x));
    SEXP out = result_of(res);
    UNPROTECT(1);
    return out;
  }
  if (x_type == VECSXP) {
    res = PROTECT(stbl_lst_to_chr(x));
    SEXP out = check_valid(res, x, to, x_arg, to_arg, call);
    UNPROTECT(1);
    return out;
  }
  return to_fail(x, to, x_arg, to_arg, call);
}

/**
 * @brief Check whether `args` only holds options that can't change the result
 * of the character fast path.
 *
 * `allow_null` only matters for a NULL `x` and `coerce_function` only for a
 * function `x`; stbl_to() sends both of those to the R-level to(), so with
 * these options (each at most once) it is safe to convert in C. Any other
 * name, or a repeated one, is left for the R-level to() to accept or reject.
 *
 * @param args  A fully named list (possibly empty).
 * @return      1 if every option is known and unique, otherwise 0.
 */
int chr_args_fast_ok(SEXP args) {
  SEXP names = Rf_getAttrib(args, R_NamesSymbol);
  int seen_allow_null = 0, seen_coerce_function = 0;
  for (R_xlen_t i = 0; i < XLENGTH(args); i++) {
    const char* name = CHAR(STRING_ELT(names, i));
    if (!strcmp(name, "allow_null") && !seen_allow_null) {
      seen_allow_null = 1;
    } else if (!strcmp(name, "coerce_function") && !seen_coerce_function) {
      seen_coerce_function = 1;
    } else {
      return 0;
    }
  }
  return 1;
}

/**
 * @brief Check whether a NULL `x` is allowed by `args`.
 *
 * Mirrors the R-level default (`allow_null = TRUE`). Only a plain `TRUE` is
 * accepted here; any other value (including FALSE or something malformed) is
 * left for the R-level to() to act on or reject.
 *
 * @param args  A fully named list (possibly empty).
 * @return      1 if NULL should pass through unchanged, otherwise 0.
 */
int chr_null_allowed(SEXP args) {
  SEXP names = Rf_getAttrib(args, R_NamesSymbol);
  for (R_xlen_t i = 0; i < XLENGTH(args); i++) {
    if (strcmp(CHAR(STRING_ELT(names, i)), "allow_null") != 0) continue;
    SEXP v = VECTOR_ELT(args, i);
    return TYPEOF(v) == LGLSXP && XLENGTH(v) == 1 && LOGICAL(v)[0] == TRUE;
  }
  return 1;
}
