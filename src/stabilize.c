#include "to.h"

/*
 * stbl_stabilize: convert x to the type of to and check the result.
 *
 * The C equivalent of the R-level stabilize(), with the same arguments as
 * stbl_to(). `args` holds the extra arguments of stabilize(), including
 * `allow_null` and `allow_na`. Conversion and checks currently happen in the
 * R-level stabilize(), so results and errors match it exactly.
 *
 * As in stbl_to(), a bare function can't be converted to its name with
 * `coerce_function = TRUE`, because C has no call-site symbol to deparse.
 */
SEXP stbl_stabilize(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call) {
  check_args(args);
  if (TYPEOF(to) == STRSXP && !Rf_isObject(to) && !Rf_isNull(args) &&
      needs_fn_name(x, args)) {
    return stop_fn_name(x, to, x_arg, to_arg, call);
  }
  return eval_r_fn("stabilize", x, to, x_arg, to_arg, call, args);
}
