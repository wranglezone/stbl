#include <string.h>
#include <stdio.h>
#include "to.h"

/*
 * stbl_to: convert x to the type of to.
 *
 * Dispatches on typeof(to) and typeof(x), calling the appropriate C
 * conversion routine for unclassed logical, integer, double, and character
 * targets, and for factor targets.  All other targets (Date, POSIXct, hms,
 * Period, list, and any other classed prototype) are delegated to the
 * R-level to(), which dispatches to the appropriate to_*() function or
 * falls back to vctrs::vec_cast().
 *
 * When `to` is a factor its levels (if any) and ordered flag are respected:
 * levels are passed to the underlying stbl_*_to_fct() routine, so values
 * outside those levels raise the R-level to() error.  Pass a zero-length or levelless
 * factor() to infer levels from the data.
 *
 * A function `x` can't be converted to its name with `coerce_function = TRUE`,
 * because C has no call-site symbol to deparse. That combination raises an
 * `<stbl-error-coerce-character>` error. To convert a function to its name,
 * pass a quosure wrapping the function, with the function's name (or
 * `pkg::name`) as its expression, as `x`; quosures go through the R-level to().
 *
 * NULL x is returned unchanged when no extra arguments are supplied.
 *
 * `args` is NULL or a fully named list of extra arguments forwarded to the
 * R-level to() (for example list(coerce_function = TRUE)). Names must be unique
 * and cannot replace the arguments supplied by stbl_to(). The C fast paths are
 * used only when they don't depend on `args`; otherwise R handles conversion.
 *
 * `x_arg` and `to_arg` (strings) and `call` (a call or environment) give error
 * context; pass R_NilValue for any of them to use to()'s defaults.  On
 * conversion failure of the C fast paths the R-level to() is re-run on the
 * original `x`, so errors have the same classes, message, and fields as the R 
 * path.
 */
/*
 * Evaluate the R-level
 * to(x, .to, x_arg = x_arg, to_arg = to_arg, call = call, <args>...).
 * Values are bound in an environment (not spliced into the call) so that
 * language-valued inputs are treated as data.  NULL x_arg/call are omitted so
 * to() uses its defaults. Each element of `args` (NULL or a fully named list)
 * is bound and forwarded the same way.
 */
static SEXP eval_r_fn(const char* fn, SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call, SEXP args) {
  SEXP stbl_ns = R_FindNamespace(Rf_mkString("stbl"));
  SEXP env = PROTECT(R_NewEnv(stbl_ns, 0, 0));
  Rf_defineVar(Rf_install("x"), x, env);
  Rf_defineVar(Rf_install(".to"), to, env);

  SEXP fargs = PROTECT(Rf_cons(Rf_install(".to"), R_NilValue));
  SEXP last = fargs;
  if (!Rf_isNull(x_arg)) {
    Rf_defineVar(Rf_install("x_arg"), x_arg, env);
    SEXP cell = PROTECT(Rf_cons(Rf_install("x_arg"), R_NilValue));
    SET_TAG(cell, Rf_install("x_arg"));
    SETCDR(last, cell);
    last = cell;
    UNPROTECT(1);
  }
  /* Always bound, even when NULL, so to() doesn't derive a to_arg from the
   * internal `.to` symbol. */
  Rf_defineVar(Rf_install("to_arg"), to_arg, env);
  {
    SEXP cell = PROTECT(Rf_cons(Rf_install("to_arg"), R_NilValue));
    SET_TAG(cell, Rf_install("to_arg"));
    SETCDR(last, cell);
    last = cell;
    UNPROTECT(1);
  }
  if (!Rf_isNull(call)) {
    Rf_defineVar(Rf_install("call"), call, env);
    SEXP cell = PROTECT(Rf_cons(Rf_install("call"), R_NilValue));
    SET_TAG(cell, Rf_install("call"));
    SETCDR(last, cell);
    last = cell;
    UNPROTECT(1);
  }
  if (!Rf_isNull(args)) {
    SEXP arg_names = Rf_getAttrib(args, R_NamesSymbol);
    R_xlen_t n_args = XLENGTH(args);
    for (R_xlen_t i = 0; i < n_args; i++) {
      char binding[64];
      snprintf(binding, sizeof(binding), "..stbl_arg_%lld", (long long) i);
      SEXP sym = Rf_install(binding);
      Rf_defineVar(sym, VECTOR_ELT(args, i), env);
      SEXP cell = PROTECT(Rf_cons(sym, R_NilValue));
      SET_TAG(cell, Rf_installChar(STRING_ELT(arg_names, i)));
      SETCDR(last, cell);
      last = cell;
      UNPROTECT(1);
    }
  }
  SEXP callee = Rf_findFun(Rf_install(fn), stbl_ns);
  SEXP actuals = PROTECT(Rf_cons(Rf_install("x"), fargs));
  SEXP fcall = PROTECT(Rf_lcons(callee, actuals));
  SEXP result = Rf_eval(fcall, env);
  UNPROTECT(4);
  return result;
}

static void check_args(SEXP args) {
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
    for (R_xlen_t j = 0; j < i; j++) {
      if (!strcmp(s, CHAR(STRING_ELT(names, j)))) {
        Rf_error("`args` must have unique names; `%s` is duplicated.", s);
      }
    }
  }
}

static int character_args_known(SEXP args) {
  SEXP names = Rf_getAttrib(args, R_NamesSymbol);
  for (R_xlen_t i = 0; i < XLENGTH(args); i++) {
    const char* name = CHAR(STRING_ELT(names, i));
    if (strcmp(name, "allow_null") && strcmp(name, "coerce_function")) return 0;
  }
  return 1;
}

static SEXP eval_r_to(SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call, SEXP args) {
  return eval_r_fn("to", x, to, x_arg, to_arg, call, args);
}

/*
 * A bare function reaches the R-level to() as the symbol `x`, so
 * coerce_function = TRUE would convert it to "x" instead of its name.  The
 * name is only available to R through a quosure wrapping the function, so
 * reject that combination with a classed error.
 */
static int needs_fn_name(SEXP x, SEXP to, SEXP args) {
  int x_type = TYPEOF(x);
  if (x_type != CLOSXP && x_type != BUILTINSXP && x_type != SPECIALSXP) return 0;
  if (TYPEOF(to) != STRSXP || Rf_isObject(to)) return 0;
  SEXP names = Rf_getAttrib(args, R_NamesSymbol);
  for (R_xlen_t i = 0; i < XLENGTH(args); i++) {
    if (strcmp(CHAR(STRING_ELT(names, i)), "coerce_function") != 0) continue;
    SEXP v = VECTOR_ELT(args, i);
    int type = TYPEOF(v);
    return (type == LGLSXP || type == INTSXP || type == REALSXP || type == CPLXSXP) &&
      XLENGTH(v) == 1 && Rf_asLogical(v) == TRUE;
  }
  return 0;
}

SEXP to_fail(SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call, SEXP args) {
  return eval_r_to(x, to, x_arg, to_arg, call, args);
}

SEXP stbl_to(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call) {
  check_args(args);
  int has_args = !Rf_isNull(args) && XLENGTH(args) > 0;
  if (!has_args) args = R_NilValue;

  int x_type  = TYPEOF(x);
  int to_type = TYPEOF(to);

  /* NULL input passes through unchanged */
  if (x_type == NILSXP && !has_args) {
    return x;
  }

  if (has_args && x_type == NILSXP) {
    return eval_r_to(x, to, x_arg, to_arg, call, args);
  }

  /* Fast paths other than character ones can depend on any of `args` (such as
   * `levels`, `ordered`, or `to_na`), so they are declined when `args` are
   * supplied.  The character fast path never reads them; they only reach the
   * failure path. */
  if (has_args && !(to_type == STRSXP && !Rf_isObject(to) &&
                    Rf_getAttrib(to, R_DimSymbol) == R_NilValue)) {
    return eval_r_to(x, to, x_arg, to_arg, call, args);
  }

  if (has_args && !character_args_known(args)) {
    return eval_r_to(x, to, x_arg, to_arg, call, args);
  }

  if (has_args && needs_fn_name(x, to, args)) {
    return eval_r_fn(".stop_c_fn_name", x, to, x_arg, to_arg, call, args);
  }

  if (to_type == INTSXP && Rf_inherits(to, "factor")) return to_factor(x, to, x_arg, to_arg, call, args);

  /* Fast C paths only apply to plain atomic targets: no class and no dim
   * (matrices/arrays are not marked as R objects but still need the R-level
   * path to preserve dimensions). */
  if (!Rf_isObject(to) && Rf_getAttrib(to, R_DimSymbol) == R_NilValue) {
    switch (to_type) {
      case LGLSXP:  return to_logical(x, to, x_arg, to_arg, call, args);
      case INTSXP:  return to_integer(x, to, x_arg, to_arg, call, args);
      case REALSXP: return to_double(x, to, x_arg, to_arg, call, args);
      case STRSXP:  return to_character(x, to, x_arg, to_arg, call, args);
    }
  }

  /* Everything else delegates to the R-level to(). */
  return eval_r_to(x, to, x_arg, to_arg, call, args);
}
