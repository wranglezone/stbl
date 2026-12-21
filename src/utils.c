#include "stbl.h"

/*
 * Evaluate the R function `fn` (looked up in the stbl namespace) as
 * fn(x, .to, x_arg = x_arg, to_arg = to_arg, call = call, <args>...).
 *
 * `x`, `.to`, and the context values are bound in an environment (not spliced
 * into the call) so that language-valued inputs are treated as data. NULL x_arg/call are omitted so
 * the function uses its defaults. `to_arg` is always bound, even when NULL, so
 * the function doesn't derive a to_arg from the internal `.to` symbol.
 *
 * `args` is NULL or a fully named list; each element is forwarded with its
 * own name as the tag (language values wrapped in quote()). The function is
 * resolved from the namespace, not the evaluation environment, so a value in
 * `args` can't replace it.
 */
SEXP eval_r_fn(const char* fn, SEXP x, SEXP to, SEXP x_arg, SEXP to_arg, SEXP call, SEXP args) {
  SEXP ns_name = PROTECT(Rf_mkString("stbl"));
  SEXP stbl_ns = PROTECT(R_FindNamespace(ns_name));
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
      SEXP value = VECTOR_ELT(args, i);
      /*
       * Splice the value itself into the call so that messages that show the
       * argument (such as the unused-dots error) display `TRUE` rather than a
       * placeholder name. Language values are quoted to stay data.
       */
      SEXP arg = value;
      int quoted = TYPEOF(value) == SYMSXP || TYPEOF(value) == LANGSXP;
      if (quoted) arg = PROTECT(Rf_lang2(Rf_install("quote"), value));
      SEXP cell = PROTECT(Rf_cons(arg, R_NilValue));
      SET_TAG(cell, Rf_installChar(STRING_ELT(arg_names, i)));
      SETCDR(last, cell);
      last = cell;
      UNPROTECT(quoted ? 2 : 1);
    }
  }
  SEXP callee = Rf_findFun(Rf_install(fn), stbl_ns);
  SEXP actuals = PROTECT(Rf_cons(Rf_install("x"), fargs));
  SEXP fcall = PROTECT(Rf_lcons(callee, actuals));
  SEXP result = Rf_eval(fcall, env);
  UNPROTECT(6);
  return result;
}
