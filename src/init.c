#include <R.h>
#include <Rinternals.h>
#include <R_ext/Rdynload.h>

/* chr -> * */
SEXP stbl_chr_to_date(SEXP x, SEXP formats);
SEXP stbl_chr_are_dateish(SEXP x, SEXP formats);
SEXP stbl_chr_to_dbl(SEXP x);
SEXP stbl_chr_are_dblish(SEXP x);
SEXP stbl_chr_to_dttm(SEXP x, SEXP formats);
SEXP stbl_chr_are_dttmish(SEXP x, SEXP formats);
SEXP stbl_chr_to_dur(SEXP x);
SEXP stbl_chr_are_durish(SEXP x);
SEXP stbl_chr_to_fct(SEXP value, SEXP levels, SEXP ordered);
SEXP stbl_chr_are_fctish(SEXP x, SEXP levels, SEXP to_na);
SEXP stbl_chr_to_fn(SEXP x, SEXP definition_env);
SEXP stbl_chr_are_fnish(SEXP x);
SEXP stbl_chr_to_int(SEXP x);
SEXP stbl_chr_are_intish(SEXP x);
SEXP stbl_chr_to_lgl(SEXP x);
SEXP stbl_chr_are_lglish(SEXP x);
SEXP stbl_chr_to_time(SEXP x);
SEXP stbl_chr_are_timeish(SEXP x);

/* cpx -> * */
SEXP stbl_cpx_to_chr(SEXP x);
SEXP stbl_cpx_are_chrish(SEXP x);
SEXP stbl_cpx_to_dbl(SEXP x);
SEXP stbl_cpx_are_dblish(SEXP x);
SEXP stbl_cpx_to_fct(SEXP value, SEXP levels, SEXP ordered);
SEXP stbl_cpx_are_fctish(SEXP x, SEXP levels, SEXP to_na);
SEXP stbl_cpx_to_int(SEXP x);
SEXP stbl_cpx_are_intish(SEXP x);
SEXP stbl_cpx_to_lgl(SEXP x);
SEXP stbl_cpx_are_lglish(SEXP x);

/* dbl -> * */
SEXP stbl_dbl_to_chr(SEXP x);
SEXP stbl_dbl_are_chrish(SEXP x);
SEXP stbl_dbl_to_fct(SEXP value, SEXP levels, SEXP ordered);
SEXP stbl_dbl_are_fctish(SEXP x, SEXP levels, SEXP to_na);
SEXP stbl_dbl_to_int(SEXP x);
SEXP stbl_dbl_are_intish(SEXP x);
SEXP stbl_dbl_to_lgl(SEXP x);
SEXP stbl_dbl_are_lglish(SEXP x);

/* fct -> * */
SEXP stbl_fct_to_chr(SEXP x);
SEXP stbl_fct_are_chrish(SEXP x);
SEXP stbl_fct_to_dbl(SEXP x);
SEXP stbl_fct_are_dblish(SEXP x);
SEXP stbl_fct_to_fct(SEXP value, SEXP levels, SEXP ordered);
SEXP stbl_fct_are_fctish(SEXP x, SEXP levels, SEXP to_na);
SEXP stbl_fct_to_int(SEXP x);
SEXP stbl_fct_are_intish(SEXP x);
SEXP stbl_fct_to_lgl(SEXP x);
SEXP stbl_fct_are_lglish(SEXP x);

/* int -> * */
SEXP stbl_int_to_chr(SEXP x);
SEXP stbl_int_are_chrish(SEXP x);
SEXP stbl_int_to_dbl(SEXP x);
SEXP stbl_int_are_dblish(SEXP x);
SEXP stbl_int_to_fct(SEXP value, SEXP levels, SEXP ordered);
SEXP stbl_int_are_fctish(SEXP x, SEXP levels, SEXP to_na);
SEXP stbl_int_to_lgl(SEXP x);
SEXP stbl_int_are_lglish(SEXP x);

/* lgl -> * */
SEXP stbl_lgl_to_chr(SEXP x);
SEXP stbl_lgl_are_chrish(SEXP x);
SEXP stbl_lgl_to_dbl(SEXP x);
SEXP stbl_lgl_are_dblish(SEXP x);
SEXP stbl_lgl_to_fct(SEXP value, SEXP levels, SEXP ordered);
SEXP stbl_lgl_are_fctish(SEXP x, SEXP levels, SEXP to_na);
SEXP stbl_lgl_to_int(SEXP x);
SEXP stbl_lgl_are_intish(SEXP x);

/* lst -> * */
SEXP stbl_lst_to_chr(SEXP x);
SEXP stbl_lst_are_chrish(SEXP x);
SEXP stbl_lst_to_dbl(SEXP x);
SEXP stbl_lst_are_dblish(SEXP x);
SEXP stbl_lst_to_fct(SEXP x);
SEXP stbl_lst_are_fctish(SEXP x, SEXP levels, SEXP to_na);
SEXP stbl_lst_to_int(SEXP x);
SEXP stbl_lst_are_intish(SEXP x);
SEXP stbl_lst_to_lgl(SEXP x);
SEXP stbl_lst_are_lglish(SEXP x);

/* range checks */
SEXP stbl_check_min_dbl(SEXP x, SEXP min_val);
SEXP stbl_check_max_dbl(SEXP x, SEXP max_val);
SEXP stbl_check_min_dbl_exclusive(SEXP x, SEXP min_val);
SEXP stbl_check_max_dbl_exclusive(SEXP x, SEXP max_val);
SEXP stbl_check_range_dbl(SEXP x, SEXP bound, SEXP direction, SEXP exclusive);

/* reconcile */
SEXP stbl_reconcile(SEXP values);

/* to */
SEXP stbl_to(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call);
/* stabilize */
SEXP stbl_stabilize(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call);

static const R_CallMethodDef callMethods[] = {
  /* chr -> * */
  {"stbl_chr_to_date",     (DL_FUNC) &stbl_chr_to_date,         2},
  {"stbl_chr_are_dateish", (DL_FUNC) &stbl_chr_are_dateish,     2},
  {"stbl_chr_to_dbl",      (DL_FUNC) &stbl_chr_to_dbl,          1},
  {"stbl_chr_are_dblish",  (DL_FUNC) &stbl_chr_are_dblish,      1},
  {"stbl_chr_to_dttm",     (DL_FUNC) &stbl_chr_to_dttm,         2},
  {"stbl_chr_are_dttmish", (DL_FUNC) &stbl_chr_are_dttmish,     2},
  {"stbl_chr_to_dur",      (DL_FUNC) &stbl_chr_to_dur,          1},
  {"stbl_chr_are_durish",  (DL_FUNC) &stbl_chr_are_durish,      1},
  {"stbl_chr_to_fct",      (DL_FUNC) &stbl_chr_to_fct,          3},
  {"stbl_chr_are_fctish",  (DL_FUNC) &stbl_chr_are_fctish,      3},
  {"stbl_chr_to_fn",       (DL_FUNC) &stbl_chr_to_fn,           2},
  {"stbl_chr_are_fnish",   (DL_FUNC) &stbl_chr_are_fnish,       1},
  {"stbl_chr_to_int",      (DL_FUNC) &stbl_chr_to_int,          1},
  {"stbl_chr_are_intish",  (DL_FUNC) &stbl_chr_are_intish,      1},
  {"stbl_chr_to_lgl",      (DL_FUNC) &stbl_chr_to_lgl,          1},
  {"stbl_chr_are_lglish",  (DL_FUNC) &stbl_chr_are_lglish,      1},
  {"stbl_chr_to_time",     (DL_FUNC) &stbl_chr_to_time,         1},
  {"stbl_chr_are_timeish", (DL_FUNC) &stbl_chr_are_timeish,     1},
  /* cpx -> * */
  {"stbl_cpx_to_chr",      (DL_FUNC) &stbl_cpx_to_chr,          1},
  {"stbl_cpx_are_chrish",  (DL_FUNC) &stbl_cpx_are_chrish,      1},
  {"stbl_cpx_to_dbl",      (DL_FUNC) &stbl_cpx_to_dbl,          1},
  {"stbl_cpx_are_dblish",  (DL_FUNC) &stbl_cpx_are_dblish,      1},
  {"stbl_cpx_to_fct",      (DL_FUNC) &stbl_cpx_to_fct,          3},
  {"stbl_cpx_are_fctish",  (DL_FUNC) &stbl_cpx_are_fctish,      3},
  {"stbl_cpx_to_int",      (DL_FUNC) &stbl_cpx_to_int,          1},
  {"stbl_cpx_are_intish",  (DL_FUNC) &stbl_cpx_are_intish,      1},
  {"stbl_cpx_to_lgl",      (DL_FUNC) &stbl_cpx_to_lgl,          1},
  {"stbl_cpx_are_lglish",  (DL_FUNC) &stbl_cpx_are_lglish,      1},
  /* dbl -> * */
  {"stbl_dbl_to_chr",      (DL_FUNC) &stbl_dbl_to_chr,          1},
  {"stbl_dbl_are_chrish",  (DL_FUNC) &stbl_dbl_are_chrish,      1},
  {"stbl_dbl_to_fct",      (DL_FUNC) &stbl_dbl_to_fct,          3},
  {"stbl_dbl_are_fctish",  (DL_FUNC) &stbl_dbl_are_fctish,      3},
  {"stbl_dbl_to_int",      (DL_FUNC) &stbl_dbl_to_int,          1},
  {"stbl_dbl_are_intish",  (DL_FUNC) &stbl_dbl_are_intish,      1},
  {"stbl_dbl_to_lgl",      (DL_FUNC) &stbl_dbl_to_lgl,          1},
  {"stbl_dbl_are_lglish",  (DL_FUNC) &stbl_dbl_are_lglish,      1},
  /* fct -> * */
  {"stbl_fct_to_chr",      (DL_FUNC) &stbl_fct_to_chr,          1},
  {"stbl_fct_are_chrish",  (DL_FUNC) &stbl_fct_are_chrish,      1},
  {"stbl_fct_to_dbl",      (DL_FUNC) &stbl_fct_to_dbl,          1},
  {"stbl_fct_are_dblish",  (DL_FUNC) &stbl_fct_are_dblish,      1},
  {"stbl_fct_to_fct",      (DL_FUNC) &stbl_fct_to_fct,          3},
  {"stbl_fct_are_fctish",  (DL_FUNC) &stbl_fct_are_fctish,      3},
  {"stbl_fct_to_int",      (DL_FUNC) &stbl_fct_to_int,          1},
  {"stbl_fct_are_intish",  (DL_FUNC) &stbl_fct_are_intish,      1},
  {"stbl_fct_to_lgl",      (DL_FUNC) &stbl_fct_to_lgl,          1},
  {"stbl_fct_are_lglish",  (DL_FUNC) &stbl_fct_are_lglish,      1},
  /* int -> * */
  {"stbl_int_to_chr",      (DL_FUNC) &stbl_int_to_chr,          1},
  {"stbl_int_are_chrish",  (DL_FUNC) &stbl_int_are_chrish,      1},
  {"stbl_int_to_dbl",      (DL_FUNC) &stbl_int_to_dbl,          1},
  {"stbl_int_are_dblish",  (DL_FUNC) &stbl_int_are_dblish,      1},
  {"stbl_int_to_fct",      (DL_FUNC) &stbl_int_to_fct,          3},
  {"stbl_int_are_fctish",  (DL_FUNC) &stbl_int_are_fctish,      3},
  {"stbl_int_to_lgl",      (DL_FUNC) &stbl_int_to_lgl,          1},
  {"stbl_int_are_lglish",  (DL_FUNC) &stbl_int_are_lglish,      1},
  /* lgl -> * */
  {"stbl_lgl_to_chr",      (DL_FUNC) &stbl_lgl_to_chr,          1},
  {"stbl_lgl_are_chrish",  (DL_FUNC) &stbl_lgl_are_chrish,      1},
  {"stbl_lgl_to_dbl",      (DL_FUNC) &stbl_lgl_to_dbl,          1},
  {"stbl_lgl_are_dblish",  (DL_FUNC) &stbl_lgl_are_dblish,      1},
  {"stbl_lgl_to_fct",      (DL_FUNC) &stbl_lgl_to_fct,          3},
  {"stbl_lgl_are_fctish",  (DL_FUNC) &stbl_lgl_are_fctish,      3},
  {"stbl_lgl_to_int",      (DL_FUNC) &stbl_lgl_to_int,          1},
  {"stbl_lgl_are_intish",  (DL_FUNC) &stbl_lgl_are_intish,      1},
  /* lst -> * */
  {"stbl_lst_to_chr",      (DL_FUNC) &stbl_lst_to_chr,          1},
  {"stbl_lst_are_chrish",  (DL_FUNC) &stbl_lst_are_chrish,      1},
  {"stbl_lst_to_dbl",      (DL_FUNC) &stbl_lst_to_dbl,          1},
  {"stbl_lst_are_dblish",  (DL_FUNC) &stbl_lst_are_dblish,      1},
  {"stbl_lst_to_fct",      (DL_FUNC) &stbl_lst_to_fct,          1},
  {"stbl_lst_are_fctish",  (DL_FUNC) &stbl_lst_are_fctish,      3},
  {"stbl_lst_to_int",      (DL_FUNC) &stbl_lst_to_int,          1},
  {"stbl_lst_are_intish",  (DL_FUNC) &stbl_lst_are_intish,      1},
  {"stbl_lst_to_lgl",      (DL_FUNC) &stbl_lst_to_lgl,          1},
  {"stbl_lst_are_lglish",  (DL_FUNC) &stbl_lst_are_lglish,      1},
  /* range checks */
  {"stbl_check_min_dbl",             (DL_FUNC) &stbl_check_min_dbl,             2},
  {"stbl_check_max_dbl",             (DL_FUNC) &stbl_check_max_dbl,             2},
  {"stbl_check_min_dbl_exclusive",   (DL_FUNC) &stbl_check_min_dbl_exclusive,   2},
  {"stbl_check_max_dbl_exclusive",   (DL_FUNC) &stbl_check_max_dbl_exclusive,   2},
  {"stbl_check_range_dbl",           (DL_FUNC) &stbl_check_range_dbl,           4},
  /* reconcile */
  {"stbl_reconcile",      (DL_FUNC) &stbl_reconcile,      1},
  /* to */
  {"stbl_to",              (DL_FUNC) &stbl_to,              6},
  /* stabilize */
  {"stbl_stabilize",       (DL_FUNC) &stbl_stabilize,       6},
  {NULL, NULL, 0}
};

void R_init_stbl(DllInfo* dll) {
  R_registerRoutines(dll, NULL, callMethods, NULL, NULL);
  R_useDynamicSymbols(dll, FALSE);
  R_forceSymbols(dll, TRUE);

  /* chr -> * */
  R_RegisterCCallable("stbl", "stbl_chr_to_date",     (DL_FUNC) &stbl_chr_to_date);
  R_RegisterCCallable("stbl", "stbl_chr_are_dateish", (DL_FUNC) &stbl_chr_are_dateish);
  R_RegisterCCallable("stbl", "stbl_chr_to_dbl",      (DL_FUNC) &stbl_chr_to_dbl);
  R_RegisterCCallable("stbl", "stbl_chr_are_dblish",  (DL_FUNC) &stbl_chr_are_dblish);
  R_RegisterCCallable("stbl", "stbl_chr_to_dttm",     (DL_FUNC) &stbl_chr_to_dttm);
  R_RegisterCCallable("stbl", "stbl_chr_are_dttmish", (DL_FUNC) &stbl_chr_are_dttmish);
  R_RegisterCCallable("stbl", "stbl_chr_to_dur",      (DL_FUNC) &stbl_chr_to_dur);
  R_RegisterCCallable("stbl", "stbl_chr_are_durish",  (DL_FUNC) &stbl_chr_are_durish);
  R_RegisterCCallable("stbl", "stbl_chr_to_fct",      (DL_FUNC) &stbl_chr_to_fct);
  R_RegisterCCallable("stbl", "stbl_chr_are_fctish",  (DL_FUNC) &stbl_chr_are_fctish);
  R_RegisterCCallable("stbl", "stbl_chr_to_fn",       (DL_FUNC) &stbl_chr_to_fn);
  R_RegisterCCallable("stbl", "stbl_chr_are_fnish",   (DL_FUNC) &stbl_chr_are_fnish);
  R_RegisterCCallable("stbl", "stbl_chr_to_int",      (DL_FUNC) &stbl_chr_to_int);
  R_RegisterCCallable("stbl", "stbl_chr_are_intish",  (DL_FUNC) &stbl_chr_are_intish);
  R_RegisterCCallable("stbl", "stbl_chr_to_lgl",      (DL_FUNC) &stbl_chr_to_lgl);
  R_RegisterCCallable("stbl", "stbl_chr_are_lglish",  (DL_FUNC) &stbl_chr_are_lglish);
  R_RegisterCCallable("stbl", "stbl_chr_to_time",     (DL_FUNC) &stbl_chr_to_time);
  R_RegisterCCallable("stbl", "stbl_chr_are_timeish", (DL_FUNC) &stbl_chr_are_timeish);
  /* cpx -> * */
  R_RegisterCCallable("stbl", "stbl_cpx_to_chr",      (DL_FUNC) &stbl_cpx_to_chr);
  R_RegisterCCallable("stbl", "stbl_cpx_are_chrish",  (DL_FUNC) &stbl_cpx_are_chrish);
  R_RegisterCCallable("stbl", "stbl_cpx_to_dbl",      (DL_FUNC) &stbl_cpx_to_dbl);
  R_RegisterCCallable("stbl", "stbl_cpx_are_dblish",  (DL_FUNC) &stbl_cpx_are_dblish);
  R_RegisterCCallable("stbl", "stbl_cpx_to_fct",      (DL_FUNC) &stbl_cpx_to_fct);
  R_RegisterCCallable("stbl", "stbl_cpx_are_fctish",  (DL_FUNC) &stbl_cpx_are_fctish);
  R_RegisterCCallable("stbl", "stbl_cpx_to_int",      (DL_FUNC) &stbl_cpx_to_int);
  R_RegisterCCallable("stbl", "stbl_cpx_are_intish",  (DL_FUNC) &stbl_cpx_are_intish);
  R_RegisterCCallable("stbl", "stbl_cpx_to_lgl",      (DL_FUNC) &stbl_cpx_to_lgl);
  R_RegisterCCallable("stbl", "stbl_cpx_are_lglish",  (DL_FUNC) &stbl_cpx_are_lglish);
  /* dbl -> * */
  R_RegisterCCallable("stbl", "stbl_dbl_to_chr",      (DL_FUNC) &stbl_dbl_to_chr);
  R_RegisterCCallable("stbl", "stbl_dbl_are_chrish",  (DL_FUNC) &stbl_dbl_are_chrish);
  R_RegisterCCallable("stbl", "stbl_dbl_to_fct",      (DL_FUNC) &stbl_dbl_to_fct);
  R_RegisterCCallable("stbl", "stbl_dbl_are_fctish",  (DL_FUNC) &stbl_dbl_are_fctish);
  R_RegisterCCallable("stbl", "stbl_dbl_to_int",      (DL_FUNC) &stbl_dbl_to_int);
  R_RegisterCCallable("stbl", "stbl_dbl_are_intish",  (DL_FUNC) &stbl_dbl_are_intish);
  R_RegisterCCallable("stbl", "stbl_dbl_to_lgl",      (DL_FUNC) &stbl_dbl_to_lgl);
  R_RegisterCCallable("stbl", "stbl_dbl_are_lglish",  (DL_FUNC) &stbl_dbl_are_lglish);
  /* fct -> * */
  R_RegisterCCallable("stbl", "stbl_fct_to_chr",      (DL_FUNC) &stbl_fct_to_chr);
  R_RegisterCCallable("stbl", "stbl_fct_are_chrish",  (DL_FUNC) &stbl_fct_are_chrish);
  R_RegisterCCallable("stbl", "stbl_fct_to_dbl",      (DL_FUNC) &stbl_fct_to_dbl);
  R_RegisterCCallable("stbl", "stbl_fct_are_dblish",  (DL_FUNC) &stbl_fct_are_dblish);
  R_RegisterCCallable("stbl", "stbl_fct_to_fct",      (DL_FUNC) &stbl_fct_to_fct);
  R_RegisterCCallable("stbl", "stbl_fct_are_fctish",  (DL_FUNC) &stbl_fct_are_fctish);
  R_RegisterCCallable("stbl", "stbl_fct_to_int",      (DL_FUNC) &stbl_fct_to_int);
  R_RegisterCCallable("stbl", "stbl_fct_are_intish",  (DL_FUNC) &stbl_fct_are_intish);
  R_RegisterCCallable("stbl", "stbl_fct_to_lgl",      (DL_FUNC) &stbl_fct_to_lgl);
  R_RegisterCCallable("stbl", "stbl_fct_are_lglish",  (DL_FUNC) &stbl_fct_are_lglish);
  /* int -> * */
  R_RegisterCCallable("stbl", "stbl_int_to_chr",      (DL_FUNC) &stbl_int_to_chr);
  R_RegisterCCallable("stbl", "stbl_int_are_chrish",  (DL_FUNC) &stbl_int_are_chrish);
  R_RegisterCCallable("stbl", "stbl_int_to_dbl",      (DL_FUNC) &stbl_int_to_dbl);
  R_RegisterCCallable("stbl", "stbl_int_are_dblish",  (DL_FUNC) &stbl_int_are_dblish);
  R_RegisterCCallable("stbl", "stbl_int_to_fct",      (DL_FUNC) &stbl_int_to_fct);
  R_RegisterCCallable("stbl", "stbl_int_are_fctish",  (DL_FUNC) &stbl_int_are_fctish);
  R_RegisterCCallable("stbl", "stbl_int_to_lgl",      (DL_FUNC) &stbl_int_to_lgl);
  R_RegisterCCallable("stbl", "stbl_int_are_lglish",  (DL_FUNC) &stbl_int_are_lglish);
  /* lgl -> * */
  R_RegisterCCallable("stbl", "stbl_lgl_to_chr",      (DL_FUNC) &stbl_lgl_to_chr);
  R_RegisterCCallable("stbl", "stbl_lgl_are_chrish",  (DL_FUNC) &stbl_lgl_are_chrish);
  R_RegisterCCallable("stbl", "stbl_lgl_to_dbl",      (DL_FUNC) &stbl_lgl_to_dbl);
  R_RegisterCCallable("stbl", "stbl_lgl_are_dblish",  (DL_FUNC) &stbl_lgl_are_dblish);
  R_RegisterCCallable("stbl", "stbl_lgl_to_fct",      (DL_FUNC) &stbl_lgl_to_fct);
  R_RegisterCCallable("stbl", "stbl_lgl_are_fctish",  (DL_FUNC) &stbl_lgl_are_fctish);
  R_RegisterCCallable("stbl", "stbl_lgl_to_int",      (DL_FUNC) &stbl_lgl_to_int);
  R_RegisterCCallable("stbl", "stbl_lgl_are_intish",  (DL_FUNC) &stbl_lgl_are_intish);
  /* lst -> * */
  R_RegisterCCallable("stbl", "stbl_lst_to_chr",      (DL_FUNC) &stbl_lst_to_chr);
  R_RegisterCCallable("stbl", "stbl_lst_are_chrish",  (DL_FUNC) &stbl_lst_are_chrish);
  R_RegisterCCallable("stbl", "stbl_lst_to_dbl",      (DL_FUNC) &stbl_lst_to_dbl);
  R_RegisterCCallable("stbl", "stbl_lst_are_dblish",  (DL_FUNC) &stbl_lst_are_dblish);
  R_RegisterCCallable("stbl", "stbl_lst_to_fct",      (DL_FUNC) &stbl_lst_to_fct);
  R_RegisterCCallable("stbl", "stbl_lst_are_fctish",  (DL_FUNC) &stbl_lst_are_fctish);
  R_RegisterCCallable("stbl", "stbl_lst_to_int",      (DL_FUNC) &stbl_lst_to_int);
  R_RegisterCCallable("stbl", "stbl_lst_are_intish",  (DL_FUNC) &stbl_lst_are_intish);
  R_RegisterCCallable("stbl", "stbl_lst_to_lgl",      (DL_FUNC) &stbl_lst_to_lgl);
  R_RegisterCCallable("stbl", "stbl_lst_are_lglish",  (DL_FUNC) &stbl_lst_are_lglish);
  /* range checks */
  R_RegisterCCallable("stbl", "stbl_check_min_dbl",           (DL_FUNC) &stbl_check_min_dbl);
  R_RegisterCCallable("stbl", "stbl_check_max_dbl",           (DL_FUNC) &stbl_check_max_dbl);
  R_RegisterCCallable("stbl", "stbl_check_min_dbl_exclusive", (DL_FUNC) &stbl_check_min_dbl_exclusive);
  R_RegisterCCallable("stbl", "stbl_check_max_dbl_exclusive", (DL_FUNC) &stbl_check_max_dbl_exclusive);
  R_RegisterCCallable("stbl", "stbl_check_range_dbl",         (DL_FUNC) &stbl_check_range_dbl);
  /* reconcile */
  R_RegisterCCallable("stbl", "stbl_reconcile",      (DL_FUNC) &stbl_reconcile);
  /* to */
  R_RegisterCCallable("stbl", "stbl_to",              (DL_FUNC) &stbl_to);
  /* stabilize */
  R_RegisterCCallable("stbl", "stbl_stabilize",       (DL_FUNC) &stbl_stabilize);
}
