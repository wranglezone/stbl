#include <string.h>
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
 * NULL x is returned unchanged for all target types.
 *
 * `args` is NULL or a fully named list of extra arguments forwarded to the
 * R-level to() (for example list(coerce_function = TRUE)).  Its names are
 * validated eagerly.  The C fast paths are used only when they don't depend on
 * `args`; otherwise the R-level to() handles the conversion.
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
 * to() uses its defaults.  Each element of `args` (NULL or a fully named list)
 * is bound and forwarded the same way.
 */
static SEXP eval_r_to(SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call, SEXP args) {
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
      SEXP sym = Rf_installChar(STRING_ELT(arg_names, i));
      Rf_defineVar(sym, VECTOR_ELT(args, i), env);
      SEXP cell = PROTECT(Rf_cons(sym, R_NilValue));
      SET_TAG(cell, sym);
      SETCDR(last, cell);
      last = cell;
      UNPROTECT(1);
    }
  }
  SEXP fcall = PROTECT(Rf_lcons(Rf_install("to"), Rf_cons(Rf_install("x"), fargs)));
  SEXP result = Rf_eval(fcall, env);
  UNPROTECT(3);
  return result;
}

static int has_name(SEXP names, const char* name) {
  R_xlen_t n = XLENGTH(names);
  for (R_xlen_t i = 0; i < n; i++) {
    if (strcmp(CHAR(STRING_ELT(names, i)), name) == 0) return 1;
  }
  return 0;
}

/*
 * Names that `args` may not use: they are supplied by stbl_to()'s own
 * arguments.
 */
static const char* const reserved_args[] = {
  "x", ".to", "x_arg", "to_arg", "call", "x_class", NULL
};

/* Names the R-level to() methods for the common targets accept via `...`. */
static const char* const lgl_args[] = {"allow_null", NULL};
static const char* const num_args[] = {"allow_null", "coerce_character", "coerce_factor", NULL};
static const char* const chr_args[] = {"allow_null", "coerce_function", NULL};
static const char* const fct_args[] = {"allow_null", "levels", "ordered", "to_na", NULL};

static const char* const* known_args(SEXP to) {
  if (Rf_getAttrib(to, R_DimSymbol) != R_NilValue) return NULL;
  if (Rf_inherits(to, "factor")) return fct_args;
  if (Rf_isObject(to)) return NULL;
  switch (TYPEOF(to)) {
    case LGLSXP:  return lgl_args;
    case INTSXP:
    case REALSXP: return num_args;
    case STRSXP:  return chr_args;
  }
  return NULL;
}

static int in_list(const char* const* list, const char* name) {
  for (; *list != NULL; list++) {
    if (strcmp(*list, name) == 0) return 1;
  }
  return 0;
}

/*
 * Eagerly check `args` so mistakes don't depend on the data: it must be NULL
 * or a fully named list with unique names that aren't reserved, and, for the
 * common atomic and factor targets, names that the target accepts.
 */
static void check_args(SEXP args, SEXP to) {
  if (Rf_isNull(args)) return;
  if (TYPEOF(args) != VECSXP) Rf_error("`args` must be NULL or a list.");
  R_xlen_t n = XLENGTH(args);
  if (n == 0) return;
  SEXP names = Rf_getAttrib(args, R_NamesSymbol);
  if (Rf_isNull(names)) Rf_error("`args` must be fully named.");
  for (R_xlen_t i = 0; i < n; i++) {
    SEXP nm = STRING_ELT(names, i);
    if (nm == NA_STRING || CHAR(nm)[0] == '\0') Rf_error("`args` must be fully named.");
  }
  const char* const* known = known_args(to);
  for (R_xlen_t i = 0; i < n; i++) {
    const char* name = CHAR(STRING_ELT(names, i));
    for (R_xlen_t j = 0; j < i; j++) {
      if (strcmp(CHAR(STRING_ELT(names, j)), name) == 0) {
        Rf_error("`args` must have unique names; `%s` is duplicated.", name);
      }
    }
    if (in_list(reserved_args, name)) {
      Rf_error("`args` can't include `%s`.", name);
    }
    if (known != NULL && !in_list(known, name)) {
      Rf_error("`args` includes an unknown argument, `%s`.", name);
    }
  }
}

SEXP to_fail(SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call, SEXP args) {
  return eval_r_to(x, to, x_arg, to_arg, call, args);
}

SEXP stbl_to(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call) {
  check_args(args, to);
  int has_args = !Rf_isNull(args) && XLENGTH(args) > 0;
  if (!has_args) args = R_NilValue;

  int x_type  = TYPEOF(x);
  int to_type = TYPEOF(to);

  /* NULL input passes through unchanged */
  if (x_type == NILSXP && !(has_args && has_name(Rf_getAttrib(args, R_NamesSymbol), "allow_null"))) {
    return x;
  }

  /* Fast paths other than character ones can depend on any of `args` (such as
   * `levels`, `ordered`, or `to_na`), so they are declined when `args` are
   * supplied.  The character fast path never reads them; they only reach the
   * failure path. */
  if (has_args && !(to_type == STRSXP && !Rf_isObject(to) &&
                    Rf_getAttrib(to, R_DimSymbol) == R_NilValue)) {
    return eval_r_to(x, to, x_arg, to_arg, call, args);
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
