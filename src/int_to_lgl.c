#include "stbl.h"

/*
 * stbl_int_to_lgl: public API entry point.
 *
 * Returns a named list of two vectors of length(x):
 *   $result: logical -- 0 -> FALSE, non-zero -> TRUE, NA -> NA
 *   $valid:  logical -- always TRUE (every integer is lgl-ish)
 */
SEXP stbl_int_to_lgl(SEXP x) {
  /* The double routine handles integer input too. */
  return stbl_dbl_to_lgl(x);
}

/*
 * stbl_int_are_lglish: public API entry point.
 *
 * All integers are logical-ish. Returns a logical vector of length(x) filled
 * with TRUE.
 */
SEXP stbl_int_are_lglish(SEXP x) {
  return stbl_dbl_are_lglish(x);
}
