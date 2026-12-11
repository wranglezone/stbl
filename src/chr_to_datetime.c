#include <R.h>
#include <Rinternals.h>
#include <R_ext/Arith.h>
#include <R_ext/Utils.h>
#include <math.h>
#include <string.h>

/*
 * Character -> date / date-time / time-of-day / duration parsers.
 *
 * These mirror the regex + base-R implementations that previously lived in
 * to_date.character(), to_dttm.character(), to_time.character(), and
 * to_dur.character(). Each routine does the shape check and the calendar
 * validation in a single pass over the strings, and returns the same kind of
 * `list(result = ..., valid = ...)` that the other stbl_*_to_*() routines do.
 * Names, classes, and error signalling stay in R.
 *
 * Only ASCII digits are accepted, as with the previous regexes.
 */

/* ── Calendar helpers ─────────────────────────────────────────────────── */

static inline int is_leap_year(int y) {
  return (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;
}

static inline int days_in_month(int y, int m) {
  static const int dim[12] = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};
  return (m == 2 && is_leap_year(y)) ? 29 : dim[m - 1];
}

/* Valid proleptic-Gregorian y-m-d? (m, d are 2-digit values, so >= 0.) */
static inline int valid_ymd(int y, int m, int d) {
  return m >= 1 && m <= 12 && d >= 1 && d <= days_in_month(y, m);
}

/*
 * Days since 1970-01-01 for a valid proleptic-Gregorian date (Howard
 * Hinnant's days_from_civil algorithm). Works for year 0.
 */
static inline double days_from_civil(int y, int m, int d) {
  y -= m <= 2;
  int era = (y >= 0 ? y : y - 399) / 400;
  int yoe = y - era * 400;
  int doy = (153 * (m + (m > 2 ? -3 : 9)) + 2) / 5 + d - 1;
  int doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
  return (double)(era * 146097 + doe - 719468);
}

/*
 * Time-of-day validity as accepted by strptime() / ISOdatetime(): hours
 * 0-23 (24 only for exactly 24:00:00), minutes 0-59, seconds 0-60 (60 rolls
 * over into the next minute).
 */
static inline int valid_hms(int h, int mi, int s) {
  if (h == 24) return mi == 0 && s == 0;
  return h <= 23 && mi <= 59 && s <= 60;
}

/* Same as R's `%%` for doubles (myfmod in arithmetic.c). */
static inline double r_mod(double x1, double x2) {
  double q = x1 / x2;
  double tmp = x1 - floor(q) * x2;
  q = floor(tmp / x2);
  return tmp - q * x2;
}

/* ── Scanning helpers ─────────────────────────────────────────────────── */

static inline int is_digit(char c) {
  return c >= '0' && c <= '9';
}

/* Read exactly `w` ASCII digits; returns -1 if any is not a digit. */
static inline int read_digits(const char* s, int w) {
  int v = 0;
  for (int i = 0; i < w; i++) {
    if (!is_digit(s[i])) return -1;
    v = v * 10 + (s[i] - '0');
  }
  return v;
}

/*
 * Parse "0" + frac (where frac is ".ddd" with at least one digit) with R's
 * own number parser, so fractional seconds match as.numeric() exactly.
 * `len` is the length of frac (including the dot).
 */
static double parse_fraction(const char* frac, size_t len) {
  char stack_buf[64];
  char* buf = stack_buf;
  if (len + 2 > sizeof(stack_buf)) {
    buf = R_alloc(len + 2, sizeof(char));
  }
  buf[0] = '0';
  memcpy(buf + 1, frac, len);
  buf[len + 1] = '\0';
  return R_strtod(buf, NULL);
}

/*
 * Parse a time-offset `Z` / `z` / `[+-]dd:dd` starting at `s`, requiring that
 * it ends the string. Returns 1 and stores the offset in seconds (local time
 * minus offset gives UTC) on success; returns 0 if `s` is not exactly an
 * offset. As before, the hour and minute digits are not range-checked.
 */
static int parse_offset(const char* s, double* offset) {
  if ((s[0] == 'Z' || s[0] == 'z') && s[1] == '\0') {
    *offset = 0.0;
    return 1;
  }
  if ((s[0] == '+' || s[0] == '-') && is_digit(s[1]) && is_digit(s[2]) &&
      s[3] == ':' && is_digit(s[4]) && is_digit(s[5]) && s[6] == '\0') {
    double sign = s[0] == '-' ? -1.0 : 1.0;
    int hours = read_digits(s + 1, 2);
    int minutes = read_digits(s + 4, 2);
    *offset = sign * (hours * 3600.0 + minutes * 60.0);
    return 1;
  }
  return 0;
}

/* ── strptime-style format compilation ────────────────────────────────── */

/* Field indices into the values array. */
enum { F_Y = 0, F_m, F_d, F_H, F_M, F_S, N_FIELDS };

typedef struct {
  char kind;     /* 'L' for a literal, otherwise one of Y y m d H M S */
  char lit;      /* the literal character when kind == 'L' */
} fmt_tok;

typedef struct {
  fmt_tok* toks;
  int n;
  int ok;        /* 0 if the format has an unsupported or repeated specifier */
  int has[6];    /* whether each field appears in the format */
} fmt_t;

static inline int field_index(char c) {
  switch (c) {
    case 'Y': return F_Y;
    case 'y': return F_Y; /* shares the year slot, so %Y and %y can't both appear */
    case 'm': return F_m;
    case 'd': return F_d;
    case 'H': return F_H;
    case 'M': return F_M;
    case 'S': return F_S;
  }
  return -1;
}

static fmt_t compile_format(const char* fmt) {
  fmt_t f;
  size_t len = strlen(fmt);
  f.toks = (fmt_tok*) R_alloc(len + 1, sizeof(fmt_tok));
  f.n = 0;
  f.ok = 1;
  for (int k = 0; k < 6; k++) f.has[k] = 0;
  for (size_t i = 0; i < len; i++) {
    if (fmt[i] == '%') {
      int idx = i + 1 < len ? field_index(fmt[i + 1]) : -1;
      if (idx >= 0 && !f.has[idx]) {
        f.has[idx] = 1;
        f.toks[f.n].kind = fmt[i + 1];
        f.toks[f.n].lit = '\0';
        f.n++;
        i++;
      } else {
        /* Unsupported specifier, repeated specifier, or a trailing %. */
        f.ok = 0;
        return f;
      }
    } else {
      f.toks[f.n].kind = 'L';
      f.toks[f.n].lit = fmt[i];
      f.n++;
    }
  }
  return f;
}

/*
 * Match `s` against the compiled format. On success, fills `vals` (with -1
 * for fields the format doesn't contain) and sets *rest to the unconsumed
 * remainder of `s`. Numeric fields take one to four digits for %Y and one to
 * two for the others, matching greedily as strptime() does.
 */
static int match_format(const char* s, const fmt_t* f, int* vals, const char** rest) {
  if (!f->ok) return 0;
  for (int k = 0; k < N_FIELDS; k++) vals[k] = -1;
  for (int t = 0; t < f->n; t++) {
    const fmt_tok* tok = &f->toks[t];
    if (tok->kind == 'L') {
      if (*s != tok->lit) return 0;
      s++;
    } else {
      /* Like strptime(): greedy, one to `max_w` digits, no backtracking. */
      int max_w = tok->kind == 'Y' ? 4 : 2;
      int v = 0;
      int w = 0;
      while (w < max_w && is_digit(s[w])) {
        v = v * 10 + (s[w] - '0');
        w++;
      }
      if (w == 0) return 0;
      /* Match strptime()'s century pivot: 00-68 -> 2000s, 69-99 -> 1900s. */
      if (tok->kind == 'y') v += v <= 68 ? 2000 : 1900;
      vals[field_index(tok->kind)] = v;
      s += w;
    }
  }
  *rest = s;
  return 1;
}

/*
 * Compile every format in `formats`. Returns NULL if `formats` isn't a
 * character vector without NAs, or if any format uses something this parser
 * doesn't handle (other specifiers, repeated specifiers, or -- when
 * `need_date` -- a missing %Y, %m, or %d). The R wrapper then falls back to
 * its base-R implementation, which supports everything strptime() does.
 */
static fmt_t* compile_formats(SEXP formats, int need_date) {
  if (TYPEOF(formats) != STRSXP) return NULL;
  R_xlen_t n_fmt = XLENGTH(formats);
  if (n_fmt == 0) return NULL;
  fmt_t* fmts = (fmt_t*) R_alloc((size_t) n_fmt, sizeof(fmt_t));
  for (R_xlen_t k = 0; k < n_fmt; k++) {
    SEXP fk = STRING_ELT(formats, k);
    if (fk == NA_STRING) return NULL;
    fmts[k] = compile_format(CHAR(fk));
    if (!fmts[k].ok) return NULL;
    if (need_date && !(fmts[k].has[F_Y] && fmts[k].has[F_m] && fmts[k].has[F_d])) {
      return NULL;
    }
  }
  return fmts;
}

static SEXP build_result_list(SEXP result, SEXP valid, SEXP extra, const char* extra_name) {
  int n_el = extra == R_NilValue ? 2 : 3;
  SEXP out = PROTECT(Rf_allocVector(VECSXP, n_el));
  SEXP names = PROTECT(Rf_allocVector(STRSXP, n_el));
  SET_VECTOR_ELT(out, 0, result);
  SET_VECTOR_ELT(out, 1, valid);
  SET_STRING_ELT(names, 0, Rf_mkChar("result"));
  SET_STRING_ELT(names, 1, Rf_mkChar("valid"));
  if (extra != R_NilValue) {
    SET_VECTOR_ELT(out, 2, extra);
    SET_STRING_ELT(names, 2, Rf_mkChar(extra_name));
  }
  Rf_setAttrib(out, R_NamesSymbol, names);
  UNPROTECT(2);
  return out;
}

/* ── chr -> date ──────────────────────────────────────────────────────── */

/*
 * Try one format over all of `x`. Fills p_result (days since the epoch, NA
 * where the element is NA or invalid) and p_valid (0 only for non-NA elements
 * that don't parse). Returns the number of failures. `p_result` may be NULL
 * when the caller only needs validity.
 *
 * As strptime() does for a date, a time-of-day in the format must be a valid
 * time, and "24:00:00" counts as the start of the next day.
 */
static R_xlen_t date_try_format(SEXP x, R_xlen_t n, const fmt_t* f,
                                double* p_result, int* p_valid) {
  R_xlen_t n_fail = 0;
  for (R_xlen_t i = 0; i < n; i++) {
    SEXP xi = STRING_ELT(x, i);
    if (xi == NA_STRING) {
      if (p_result != NULL) p_result[i] = NA_REAL;
      p_valid[i] = 1;
      continue;
    }
    int vals[N_FIELDS];
    const char* rest;
    int ok = match_format(CHAR(xi), f, vals, &rest) && *rest == '\0';
    double days = NA_REAL;
    if (ok) {
      /* The R wrapper only sends formats that contain %Y, %m, and %d. */
      int h = vals[F_H] < 0 ? 0 : vals[F_H];
      int mi = vals[F_M] < 0 ? 0 : vals[F_M];
      int s = vals[F_S] < 0 ? 0 : vals[F_S];
      ok = valid_ymd(vals[F_Y], vals[F_m], vals[F_d]) && valid_hms(h, mi, s);
      if (ok) {
        days = days_from_civil(vals[F_Y], vals[F_m], vals[F_d]) +
          (h == 24 ? 1.0 : 0.0);
      }
    }
    if (p_result != NULL) p_result[i] = ok ? days : NA_REAL;
    p_valid[i] = ok;
    if (!ok) n_fail++;
  }
  return n_fail;
}

/*
 * Shared core of stbl_chr_to_date() and stbl_chr_are_dateish(): apply the
 * "first format that parses every non-NA element, else the first format's
 * result" rule. `p_result` may be NULL to skip the values. Scratch buffers
 * come from R_alloc(), so the caller must reset the vmax stack.
 */
static void date_parse_formats(SEXP x, R_xlen_t n, const fmt_t* fmts, R_xlen_t n_fmt,
                      double* p_result, int* p_valid) {
  double* p_tmp_result = NULL;
  int* p_tmp_valid = NULL;
  if (n_fmt > 1) {
    p_tmp_valid = (int*) R_alloc((size_t) n, sizeof(int));
    if (p_result != NULL) {
      p_tmp_result = (double*) R_alloc((size_t) n, sizeof(double));
    }
  }
  for (R_xlen_t k = 0; k < n_fmt; k++) {
    if (k == 0) {
      if (date_try_format(x, n, &fmts[k], p_result, p_valid) == 0) break;
    } else if (date_try_format(x, n, &fmts[k], p_tmp_result, p_tmp_valid) == 0) {
      if (p_result != NULL) {
        memcpy(p_result, p_tmp_result, (size_t) n * sizeof(double));
      }
      memcpy(p_valid, p_tmp_valid, (size_t) n * sizeof(int));
      break;
    }
  }
}

/*
 * stbl_chr_to_date: parse `x` against each format in `formats` in turn,
 * returning the first format that parses every non-NA element (or, if none
 * does, the first format's result so errors report against it).
 *
 * Every format must be a string made of literal characters and the
 * specifiers %Y (or %y), %m, %d, %H, %M, %S, with a year, %m, and %d each
 * present. The R wrapper guarantees this.
 *
 * Returns list(result = <double days>, valid = <logical>).
 */
SEXP stbl_chr_to_date(SEXP x, SEXP formats) {
  R_xlen_t n = XLENGTH(x);
  const void* vmax = vmaxget();
  fmt_t* fmts = compile_formats(formats, 1);
  if (fmts == NULL) {
    vmaxset(vmax);
    return R_NilValue;
  }
  SEXP result = PROTECT(Rf_allocVector(REALSXP, n));
  SEXP valid = PROTECT(Rf_allocVector(LGLSXP, n));
  date_parse_formats(x, n, fmts, XLENGTH(formats), REAL(result), LOGICAL(valid));
  vmaxset(vmax);

  SEXP out = build_result_list(result, valid, R_NilValue, NULL);
  UNPROTECT(2);
  return out;
}

/* ── chr -> date-time ─────────────────────────────────────────────────── */

/*
 * RFC 3339 date-time: YYYY-MM-DD, "T"/"t"/" ", HH:MM:SS, optional fractional
 * seconds, and a mandatory "Z" / "z" / "+HH:MM" / "-HH:MM" offset.
 * Returns 1 on a well-shaped string, storing seconds since the epoch (UTC)
 * in *secs, or NA_REAL if the calendar fields are impossible.
 */
static int parse_rfc3339_dttm(const char* s, double* secs) {
  for (int i = 0; i < 4; i++) if (!is_digit(s[i])) return 0;
  if (s[4] != '-' || !is_digit(s[5]) || !is_digit(s[6]) || s[7] != '-' ||
      !is_digit(s[8]) || !is_digit(s[9])) return 0;
  if (!(s[10] == 'T' || s[10] == 't' || s[10] == ' ')) return 0;
  if (!is_digit(s[11]) || !is_digit(s[12]) || s[13] != ':' ||
      !is_digit(s[14]) || !is_digit(s[15]) || s[16] != ':' ||
      !is_digit(s[17]) || !is_digit(s[18])) return 0;

  const char* p = s + 19;
  double frac = 0.0;
  if (*p == '.') {
    const char* q = p + 1;
    while (is_digit(*q)) q++;
    if (q == p + 1) return 0;
    frac = parse_fraction(p, (size_t)(q - p));
    p = q;
  }
  double offset;
  if (!parse_offset(p, &offset)) return 0;

  int y = read_digits(s, 4);
  int m = read_digits(s + 5, 2);
  int d = read_digits(s + 8, 2);
  int h = read_digits(s + 11, 2);
  int mi = read_digits(s + 14, 2);
  int sec = read_digits(s + 17, 2);
  if (!valid_ymd(y, m, d) || !valid_hms(h, mi, sec)) {
    *secs = NA_REAL;
    return 1;
  }
  double naive = days_from_civil(y, m, d) * 86400.0 + h * 3600.0 + mi * 60.0 + sec;
  *secs = naive - offset + frac;
  return 1;
}

/*
 * One format with an optional trailing offset. Elements without an offset
 * are flagged in p_local (wall-clock time in the caller's time zone); their
 * result holds the wall-clock reading as if it were UTC. `p_result` and
 * `p_local` may be NULL when the caller only needs validity.
 */
static R_xlen_t dttm_try_format(SEXP x, R_xlen_t n, const fmt_t* f,
                                double* p_result, int* p_valid, int* p_local) {
  R_xlen_t n_fail = 0;
  for (R_xlen_t i = 0; i < n; i++) {
    SEXP xi = STRING_ELT(x, i);
    if (p_local != NULL) p_local[i] = 0;
    if (xi == NA_STRING) {
      if (p_result != NULL) p_result[i] = NA_REAL;
      p_valid[i] = 1;
      continue;
    }
    int vals[N_FIELDS];
    const char* rest;
    int ok = match_format(CHAR(xi), f, vals, &rest);
    double offset = 0.0;
    int has_offset = 0;
    if (ok) {
      if (*rest == '\0') {
        has_offset = 0;
      } else if (parse_offset(rest, &offset)) {
        has_offset = 1;
      } else {
        ok = 0;
      }
    }
    double secs = NA_REAL;
    if (ok) {
      int y = vals[F_Y] < 0 ? 1970 : vals[F_Y];
      int m = vals[F_m] < 0 ? 1 : vals[F_m];
      int d = vals[F_d] < 0 ? 1 : vals[F_d];
      int h = vals[F_H] < 0 ? 0 : vals[F_H];
      int mi = vals[F_M] < 0 ? 0 : vals[F_M];
      int s = vals[F_S] < 0 ? 0 : vals[F_S];
      ok = valid_ymd(y, m, d) && valid_hms(h, mi, s);
      if (ok) {
        secs = days_from_civil(y, m, d) * 86400.0 + h * 3600.0 + mi * 60.0 + s;
        if (has_offset) secs -= offset;
        else if (p_local != NULL) p_local[i] = 1;
      }
    }
    if (p_result != NULL) p_result[i] = ok ? secs : NA_REAL;
    p_valid[i] = ok;
    if (!ok) n_fail++;
  }
  return n_fail;
}

/*
 * Shared core of stbl_chr_to_dttm() and stbl_chr_are_dttmish(). `fmts` is NULL
 * for RFC 3339 parsing. `p_result` and `p_local` may be NULL to skip the
 * values. Scratch buffers come from R_alloc(), so the caller must reset the
 * vmax stack.
 */
static void dttm_parse_formats(SEXP x, R_xlen_t n, const fmt_t* fmts, R_xlen_t n_fmt,
                      double* p_result, int* p_valid, int* p_local) {
  if (fmts == NULL) {
    for (R_xlen_t i = 0; i < n; i++) {
      SEXP xi = STRING_ELT(x, i);
      if (p_local != NULL) p_local[i] = 0;
      if (xi == NA_STRING) {
        if (p_result != NULL) p_result[i] = NA_REAL;
        p_valid[i] = 1;
        continue;
      }
      double secs = NA_REAL;
      int shaped = parse_rfc3339_dttm(CHAR(xi), &secs);
      if (p_result != NULL) p_result[i] = shaped ? secs : NA_REAL;
      p_valid[i] = shaped && !ISNAN(secs);
    }
    return;
  }
  double* p_tmp_result = NULL;
  int* p_tmp_valid = NULL;
  int* p_tmp_local = NULL;
  if (n_fmt > 1) {
    p_tmp_valid = (int*) R_alloc((size_t) n, sizeof(int));
    if (p_result != NULL) {
      p_tmp_result = (double*) R_alloc((size_t) n, sizeof(double));
    }
    if (p_local != NULL) {
      p_tmp_local = (int*) R_alloc((size_t) n, sizeof(int));
    }
  }
  for (R_xlen_t k = 0; k < n_fmt; k++) {
    if (k == 0) {
      if (dttm_try_format(x, n, &fmts[k], p_result, p_valid, p_local) == 0) break;
    } else if (dttm_try_format(x, n, &fmts[k], p_tmp_result, p_tmp_valid, p_tmp_local) == 0) {
      if (p_result != NULL) {
        memcpy(p_result, p_tmp_result, (size_t) n * sizeof(double));
      }
      memcpy(p_valid, p_tmp_valid, (size_t) n * sizeof(int));
      if (p_local != NULL) {
        memcpy(p_local, p_tmp_local, (size_t) n * sizeof(int));
      }
      break;
    }
  }
}

/*
 * stbl_chr_to_dttm: parse `x` as date-times.
 *
 * If `formats` is NULL, each element must be an RFC 3339 date-time (see
 * parse_rfc3339_dttm()). Otherwise each element is tried against the
 * strptime-style `formats` in turn (supported: literals and %Y %y %m %d %H %M %S,
 * with a year at most once), with an optional trailing offset, and the first format
 * that parses every non-NA element is used (or, if none does, the first
 * format's result).
 *
 * Returns list(result = <double seconds since epoch>, valid = <logical>,
 * local = <logical>). `local` flags elements parsed without an offset: their
 * `result` is the wall-clock reading as if it were UTC, and the caller must
 * shift it into the target time zone.
 */
SEXP stbl_chr_to_dttm(SEXP x, SEXP formats) {
  R_xlen_t n = XLENGTH(x);
  const void* vmax = vmaxget();
  fmt_t* fmts = NULL;
  if (formats != R_NilValue) {
    fmts = compile_formats(formats, 0);
    if (fmts == NULL) {
      vmaxset(vmax);
      return R_NilValue;
    }
  }
  SEXP result = PROTECT(Rf_allocVector(REALSXP, n));
  SEXP valid = PROTECT(Rf_allocVector(LGLSXP, n));
  SEXP local = PROTECT(Rf_allocVector(LGLSXP, n));
  dttm_parse_formats(x, n, fmts, formats == R_NilValue ? 0 : XLENGTH(formats),
            REAL(result), LOGICAL(valid), LOGICAL(local));
  vmaxset(vmax);

  SEXP out = build_result_list(result, valid, local, "local");
  UNPROTECT(3);
  return out;
}

/* ── chr -> time of day ───────────────────────────────────────────────── */

/*
 * Parse one RFC 3339 full-time. Returns 1 if valid; then, if `secs` isn't
 * NULL, stores the seconds since UTC midnight wrapped into [0, 86400).
 */
static int parse_time(const char* s, double* secs) {
  if (!(is_digit(s[0]) && is_digit(s[1]) && s[2] == ':' &&
        is_digit(s[3]) && is_digit(s[4]) && s[5] == ':' &&
        is_digit(s[6]) && is_digit(s[7]))) {
    return 0;
  }
  const char* p = s + 8;
  double frac = 0.0;
  if (*p == '.') {
    const char* q = p + 1;
    while (is_digit(*q)) q++;
    if (q == p + 1) return 0;
    frac = parse_fraction(p, (size_t)(q - p));
    p = q;
  }
  double offset;
  if (!parse_offset(p, &offset)) return 0;
  int h = read_digits(s, 2);
  int mi = read_digits(s + 3, 2);
  int sec = read_digits(s + 6, 2);
  if (h > 23 || mi > 59 || sec > 60) return 0;
  if (secs != NULL) {
    double local_seconds = h * 3600.0 + mi * 60.0 + sec + frac;
    *secs = r_mod(local_seconds - offset, 86400.0);
  }
  return 1;
}

/*
 * stbl_chr_to_time: RFC 3339 full-time (HH:MM:SS, optional fractional
 * seconds, mandatory offset) to seconds since UTC midnight, wrapped into
 * [0, 86400). A seconds value of 60 (leap second) wraps naturally.
 *
 * Returns list(result = <double seconds>, valid = <logical>).
 */
SEXP stbl_chr_to_time(SEXP x) {
  R_xlen_t n = XLENGTH(x);
  SEXP result = PROTECT(Rf_allocVector(REALSXP, n));
  SEXP valid = PROTECT(Rf_allocVector(LGLSXP, n));
  double* p_result = REAL(result);
  int* p_valid = LOGICAL(valid);

  for (R_xlen_t i = 0; i < n; i++) {
    SEXP xi = STRING_ELT(x, i);
    if (xi == NA_STRING) {
      p_result[i] = NA_REAL;
      p_valid[i] = 1;
      continue;
    }
    double secs = NA_REAL;
    p_valid[i] = parse_time(CHAR(xi), &secs);
    p_result[i] = p_valid[i] ? secs : NA_REAL;
  }

  SEXP out = build_result_list(result, valid, R_NilValue, NULL);
  UNPROTECT(2);
  return out;
}

/* ── chr -> duration ──────────────────────────────────────────────────── */

/* Parse a run of digits (at least one) with R's number parser. */
static double parse_digit_run(const char* start, size_t len) {
  char stack_buf[64];
  char* buf = stack_buf;
  if (len + 1 > sizeof(stack_buf)) {
    buf = R_alloc(len + 1, sizeof(char));
  }
  memcpy(buf, start, len);
  buf[len] = '\0';
  return R_strtod(buf, NULL);
}

/*
 * Parse an RFC 3339 duration into its six components (year, month, day,
 * hour, minute, second). Returns 0 if `s` isn't a valid duration.
 *
 * Grammar: "P" then either a stand-alone weeks form ("PnW"), or optional
 * nY, nM, nD followed by an optional "T" block with optional nH, nM, nS.
 * At least one component must be present, and a "T" must be followed by at
 * least one time component. Components are plain digit strings.
 */
static int parse_duration(const char* s, double* comp) {
  for (int k = 0; k < 6; k++) comp[k] = 0.0;
  if (s[0] != 'P') return 0;
  const char* p = s + 1;
  int any_component = 0;
  int in_time = 0;
  int seen_t = 0;
  int time_component = 0;
  /* Stage: date part letters must appear in order Y, M, D; time part in order
   * H, M, S. `next_date` / `next_time` track the earliest letter allowed. */
  int next_date = 0; /* 0 = Y, 1 = M, 2 = D, 3 = done */
  int next_time = 0; /* 0 = H, 1 = M, 2 = S, 3 = done */

  while (*p != '\0') {
    if (*p == 'T') {
      if (seen_t) return 0;
      seen_t = 1;
      in_time = 1;
      p++;
      continue;
    }
    const char* start = p;
    while (is_digit(*p)) p++;
    if (p == start) return 0;
    double value = parse_digit_run(start, (size_t)(p - start));
    char unit = *p;
    if (unit == '\0') return 0;
    p++;
    if (!in_time) {
      if (unit == 'W') {
        /* Weeks cannot be mixed with anything else. */
        if (any_component || *p != '\0') return 0;
        comp[2] = value * 7.0;
        return 1;
      }
      int idx = unit == 'Y' ? 0 : unit == 'M' ? 1 : unit == 'D' ? 2 : -1;
      if (idx < 0 || idx < next_date) return 0;
      comp[idx] = value;
      next_date = idx + 1;
      any_component = 1;
    } else {
      int idx = unit == 'H' ? 0 : unit == 'M' ? 1 : unit == 'S' ? 2 : -1;
      if (idx < 0 || idx < next_time) return 0;
      comp[3 + idx] = value;
      next_time = idx + 1;
      any_component = 1;
      time_component = 1;
    }
  }
  if (!any_component) return 0;
  if (seen_t && !time_component) return 0;
  return 1;
}

/*
 * stbl_chr_to_dur: RFC 3339 durations to their components.
 *
 * Returns list(result = <list of six double vectors: year, month, day, hour,
 * minute, second>, valid = <logical>).
 */
SEXP stbl_chr_to_dur(SEXP x) {
  R_xlen_t n = XLENGTH(x);
  SEXP parts = PROTECT(Rf_allocVector(VECSXP, 6));
  double* p_part[6];
  for (int k = 0; k < 6; k++) {
    SEXP v = Rf_allocVector(REALSXP, n);
    SET_VECTOR_ELT(parts, k, v);
    p_part[k] = REAL(v);
  }
  SEXP valid = PROTECT(Rf_allocVector(LGLSXP, n));
  int* p_valid = LOGICAL(valid);

  const void* vmax = vmaxget();
  for (R_xlen_t i = 0; i < n; i++) {
    SEXP xi = STRING_ELT(x, i);
    double comp[6];
    if (xi == NA_STRING) {
      for (int k = 0; k < 6; k++) p_part[k][i] = NA_REAL;
      p_valid[i] = 1;
      continue;
    }
    if (parse_duration(CHAR(xi), comp)) {
      for (int k = 0; k < 6; k++) p_part[k][i] = comp[k];
      p_valid[i] = 1;
    } else {
      for (int k = 0; k < 6; k++) p_part[k][i] = NA_REAL;
      p_valid[i] = 0;
    }
  }
  vmaxset(vmax);

  SEXP out = build_result_list(parts, valid, R_NilValue, NULL);
  UNPROTECT(2);
  return out;
}

/* ── chr -> *ish ──────────────────────────────────────────────────────── */

/*
 * The are_*ish entry points run the same cores as the chr_to_* parsers, so the
 * two can never disagree about what is convertible, but they pass NULL output
 * pointers and allocate only the logical result.
 */

/*
 * stbl_chr_are_dateish: logical vector, TRUE for each element of `x` that
 * stbl_chr_to_date() would parse with `formats` (NA is TRUE). Returns NULL if
 * `formats` contains an unsupported format.
 */
SEXP stbl_chr_are_dateish(SEXP x, SEXP formats) {
  R_xlen_t n = XLENGTH(x);
  const void* vmax = vmaxget();
  fmt_t* fmts = compile_formats(formats, 1);
  if (fmts == NULL) {
    vmaxset(vmax);
    return R_NilValue;
  }
  SEXP valid = PROTECT(Rf_allocVector(LGLSXP, n));
  date_parse_formats(x, n, fmts, XLENGTH(formats), NULL, LOGICAL(valid));
  vmaxset(vmax);
  UNPROTECT(1);
  return valid;
}

/*
 * stbl_chr_are_dttmish: logical vector, TRUE for each element of `x` that
 * stbl_chr_to_dttm() would parse with `formats` (NA is TRUE). Wall-clock times
 * parsed with `formats` are not checked against a time zone (a reading that
 * falls in a daylight-saving gap is still TRUE), because the C code doesn't
 * know the time zone. Returns NULL if `formats` contains an unsupported
 * format.
 */
SEXP stbl_chr_are_dttmish(SEXP x, SEXP formats) {
  R_xlen_t n = XLENGTH(x);
  const void* vmax = vmaxget();
  fmt_t* fmts = NULL;
  if (formats != R_NilValue) {
    fmts = compile_formats(formats, 0);
    if (fmts == NULL) {
      vmaxset(vmax);
      return R_NilValue;
    }
  }
  SEXP valid = PROTECT(Rf_allocVector(LGLSXP, n));
  dttm_parse_formats(x, n, fmts, formats == R_NilValue ? 0 : XLENGTH(formats),
            NULL, LOGICAL(valid), NULL);
  vmaxset(vmax);
  UNPROTECT(1);
  return valid;
}

/* stbl_chr_are_timeish: logical vector of RFC 3339 full-time validity. */
SEXP stbl_chr_are_timeish(SEXP x) {
  R_xlen_t n = XLENGTH(x);
  SEXP valid = PROTECT(Rf_allocVector(LGLSXP, n));
  int* p_valid = LOGICAL(valid);
  for (R_xlen_t i = 0; i < n; i++) {
    SEXP xi = STRING_ELT(x, i);
    p_valid[i] = xi == NA_STRING || parse_time(CHAR(xi), NULL);
  }
  UNPROTECT(1);
  return valid;
}

/* stbl_chr_are_durish: logical vector of RFC 3339 duration validity. */
SEXP stbl_chr_are_durish(SEXP x) {
  R_xlen_t n = XLENGTH(x);
  SEXP valid = PROTECT(Rf_allocVector(LGLSXP, n));
  int* p_valid = LOGICAL(valid);
  double comp[6];
  for (R_xlen_t i = 0; i < n; i++) {
    SEXP xi = STRING_ELT(x, i);
    p_valid[i] = xi == NA_STRING || parse_duration(CHAR(xi), comp);
  }
  UNPROTECT(1);
  return valid;
}
