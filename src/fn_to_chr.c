#include <string.h>
#include "to.h"

/* The value of `name` in the fully named list `args`, or NULL if absent. */
static SEXP find_arg(SEXP args, const char* name) {
  SEXP names = Rf_getAttrib(args, R_NamesSymbol);
  for (R_xlen_t i = 0; i < XLENGTH(args); i++) {
    if (strcmp(CHAR(STRING_ELT(names, i)), name) == 0) return VECTOR_ELT(args, i);
  }
  return NULL;
}

/*
 * Returns 1 when `args` contains `coerce_function` set to anything other than
 * a single FALSE, so the R-level to() must handle it; otherwise 0.
 */
int may_coerce_function(SEXP args) {
  SEXP v = find_arg(args, "coerce_function");
  if (v == NULL) return 0;
  return !(TYPEOF(v) == LGLSXP && XLENGTH(v) == 1 && LOGICAL(v)[0] == FALSE);
}

/*
 * Decide whether `stbl_to()` must reject a function `x` that is being
 * converted to a plain character target.
 *
 * A bare function reaches the R-level to() as the symbol `x`, so
 * coerce_function = TRUE would convert it to "x" instead of its name. The
 * name is only available to R through a quosure wrapping the function, so
 * the caller rejects that combination with a classed error.
 *
 * The caller must already have established that `to` is a plain character
 * prototype and that `args` is a fully named list (it may be empty).
 *
 * Returns 1 when `x` is a function and `args` contains `coerce_function` set
 * to a length-1 value that is TRUE (numeric flags count, as in the R-level
 * to()); otherwise 0.
 */
int needs_fn_name(SEXP x, SEXP args) {
  int x_type = TYPEOF(x);
  if (x_type != CLOSXP && x_type != BUILTINSXP && x_type != SPECIALSXP) return 0;
  SEXP v = find_arg(args, "coerce_function");
  if (v == NULL) return 0;
  int type = TYPEOF(v);
  return (type == LGLSXP || type == INTSXP || type == REALSXP || type == CPLXSXP) &&
    XLENGTH(v) == 1 && Rf_asLogical(v) == TRUE;
}

/*
 * Raise the classed error for a function that can't be converted to its name
 * from C. Calls the R-level .stop_c_fn_name(), which always raises.
 */
SEXP stop_fn_name(SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call) {
  return eval_r_fn(".stop_c_fn_name", x, to, x_arg, to_arg, call, R_NilValue);
}
