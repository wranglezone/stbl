#include <string.h>
#include "to.h"

/*
 * Evaluate the R-level to(x, .to, x_arg = x_arg, to_arg = to_arg,
 * call = call, <args>...). See eval_r_fn() in utils.c.
 */
static SEXP eval_r_to(SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call, SEXP args) {
  return eval_r_fn("to", x, to, x_arg, to_arg, call, args);
}

SEXP to_fail(SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call) {
  return eval_r_to(x, to, x_arg, to_arg, call, R_NilValue);
}

/*
 * The only validation done in C: `args` must be iterable by name, and can't
 * use a name that stbl_to() or stbl_stabilize() supplies itself (x_arg, call, and x_class aren't
 * always in the call, so R couldn't tell them apart from a caller's own).
 * Unknown or duplicated names are left to the R-level to().
 */
void check_args(SEXP args) {
  if (Rf_isNull(args)) return;
  if (TYPEOF(args) != VECSXP) Rf_error("`args` must be NULL or a fully named list.");
  R_xlen_t n = XLENGTH(args);
  if (n == 0) return;
  SEXP names = Rf_getAttrib(args, R_NamesSymbol);
  if (Rf_isNull(names)) Rf_error("`args` must be NULL or a fully named list.");
  for (R_xlen_t i = 0; i < n; i++) {
    SEXP name = STRING_ELT(names, i);
    if (name == NA_STRING || CHAR(name)[0] == '\0') {
      Rf_error("`args` must be NULL or a fully named list.");
    }
    const char* s = CHAR(name);
    if (!strcmp(s, "x") || !strcmp(s, ".to") || !strcmp(s, "x_arg") ||
        !strcmp(s, "to_arg") || !strcmp(s, "call") || !strcmp(s, "x_class")) {
      Rf_error("`args` can't include `%s`.", s);
    }
  }
}

/*
 * Plain atomic targets (no class and no dim) are the only ones with C fast
 * paths. Matrices/arrays are not marked as R objects but still need the
 * R-level path to preserve dimensions.
 */
static int is_plain_target(SEXP to) {
  return !Rf_isObject(to) && Rf_getAttrib(to, R_DimSymbol) == R_NilValue;
}

/*
 * The C routines convert by base type, so they only apply to unclassed input
 * (and factors, which they handle explicitly). Any other classed `x` (a Date,
 * a data frame, and so on) needs the R-level to(), which dispatches on class.
 */
static int is_plain_input(SEXP x) {
  return !Rf_isObject(x) || Rf_inherits(x, "factor");
}

/*
 * stbl_to() with a non-empty `args`.
 *
 * Options can change the result for every target except plain character, so
 * all of those go to the R-level to(), which also validates the option names.
 * For a plain character target the only options to() accepts that matter here
 * are `allow_null` (relevant only for a NULL `x`) and `coerce_function`
 * (relevant only for a function `x`). With just those options, atomic inputs
 * and list inputs are converted in C. Lists go to the R-level to() when
 * `coerce_function` may be set, so it can be applied to their elements. A NULL
 * `x` passes through when `allow_null` is TRUE (or absent). A bare function with
 * `coerce_function = TRUE` is rejected because C can't supply the function's
 * name. Everything else goes to R.
 */
static SEXP to_with_args(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call) {
  if (TYPEOF(to) != STRSXP || !is_plain_target(to) || !chr_args_fast_ok(args)) {
    return eval_r_to(x, to, x_arg, to_arg, call, args);
  }
  if (needs_fn_name(x, args)) return stop_fn_name(x, to, x_arg, to_arg, call);
  if (!is_plain_input(x)) return eval_r_to(x, to, x_arg, to_arg, call, args);
  if (TYPEOF(x) == VECSXP && may_coerce_function(args)) {
    return eval_r_to(x, to, x_arg, to_arg, call, args);
  }
  switch (TYPEOF(x)) {
    case NILSXP:
      if (chr_null_allowed(args)) return x;
      break;
    case STRSXP:
    case INTSXP:
    case REALSXP:
    case LGLSXP:
    case CPLXSXP:
    case VECSXP:
      return to_character(x, to, x_arg, to_arg, call);
  }
  return eval_r_to(x, to, x_arg, to_arg, call, args);
}

/*
 * stbl_to: convert x to the type of to.
 *
 * Dispatches on typeof(to) and typeof(x), calling the appropriate C
 * conversion routine for unclassed logical, integer, double, and character
 * targets, and for factor targets. All other targets (Date, POSIXct, hms,
 * Period, list, and any other classed prototype) are delegated to the
 * R-level to(), which dispatches to the appropriate to_*() function or
 * falls back to vctrs::vec_cast().
 *
 * When `to` is a factor its levels (if any) and ordered flag are respected:
 * levels are passed to the underlying stbl_*_to_fct() routine, so values
 * outside those levels raise the R-level to() error. Pass a zero-length or levelless
 * factor() to infer levels from the data.
 *
 * A function `x` can't be converted to its name with `coerce_function = TRUE`,
 * because C has no call-site symbol to deparse. That combination raises an
 * `<stbl-error-coerce-character>` error. To convert a function to its name,
 * pass a quosure wrapping the function, with the function's name (or
 * `pkg::name`) as its expression, as `x`; quosures go through the R-level to().
 *
 * Classed `x` other than a factor (a Date, a data frame, and so on) is
 * always delegated to the R-level to(), which dispatches on class.
 *
 * NULL x is returned unchanged when no extra arguments are supplied.
 *
 * `args` is NULL or a fully named list of extra arguments forwarded to the
 * R-level to() (for example list(coerce_function = TRUE)). Empty `args` is
 * the same as NULL. With non-empty `args`, only plain character targets
 * have a C fast path (see to_with_args()); everything else is handled by the
 * R-level to(), which validates the names.
 *
 * `x_arg` and `to_arg` (strings) and `call` (a call or environment) give error
 * context; pass R_NilValue for any of them to use to()'s defaults. On
 * conversion failure of the C fast paths the R-level to() is re-run on the
 * original `x`, so errors have the same classes, message, and fields as the R
 * path.
 */
SEXP stbl_to(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call) {
  check_args(args);
  if (!Rf_isNull(args) && XLENGTH(args) > 0) {
    return to_with_args(x, to, args, x_arg, to_arg, call);
  }

  int x_type  = TYPEOF(x);
  int to_type = TYPEOF(to);

  /* NULL input passes through unchanged */
  if (x_type == NILSXP) return x;

  if (!is_plain_input(x)) return eval_r_to(x, to, x_arg, to_arg, call, R_NilValue);

  if (to_type == INTSXP && Rf_inherits(to, "factor")) return to_factor(x, to, x_arg, to_arg, call);

  if (is_plain_target(to)) {
    switch (to_type) {
      case LGLSXP:  return to_logical(x, to, x_arg, to_arg, call);
      case INTSXP:  return to_integer(x, to, x_arg, to_arg, call);
      case REALSXP: return to_double(x, to, x_arg, to_arg, call);
      case STRSXP:  return to_character(x, to, x_arg, to_arg, call);
    }
  }

  /* Everything else delegates to the R-level to(). */
  return eval_r_to(x, to, x_arg, to_arg, call, R_NilValue);
}
