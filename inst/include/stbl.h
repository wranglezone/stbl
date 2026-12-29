#ifndef STBL_API_H
#define STBL_API_H

#include <Rinternals.h>
#include <R_ext/Rdynload.h>

/* chr -> * */

/**
 * @brief Convert a character vector to Date.
 *
 * @param x The vector to convert.
 * @param formats A character vector of strptime-style formats, tried in order. Only literals and the specifiers %Y, %y, %m, %d, %H, %M, and %S are supported.
 * @return A list with elements `result` (a double vector of days since 1970-01-01; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information). Returns `NULL` if `formats` contains an unsupported specifier.
 */
extern SEXP (*stbl_chr_to_date)(SEXP x, SEXP formats);

/**
 * @brief Check which elements of a character vector can be converted to Date.
 *
 * @param x The vector to check.
 * @param formats A character vector of strptime-style formats, tried in order. Only literals and the specifiers %Y, %y, %m, %d, %H, %M, and %S are supported.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine). Returns `NULL` if `formats` contains an unsupported specifier.
 */
extern SEXP (*stbl_chr_are_dateish)(SEXP x, SEXP formats);

/**
 * @brief Convert a character vector to double.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a double vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_chr_to_dbl)(SEXP x);

/**
 * @brief Check which elements of a character vector can be converted to double.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_chr_are_dblish)(SEXP x);

/**
 * @brief Convert a character vector to date-time.
 *
 * @param x The vector to convert.
 * @param formats `NULL` to require RFC 3339 date-times, or a character vector of strptime-style formats, tried in order, each with an optional trailing UTC offset. Only literals and the specifiers %Y, %y, %m, %d, %H, %M, and %S are supported.
 * @return A list with elements `result` (a double vector of seconds since the epoch; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information). It also has `local`, a logical vector flagging elements parsed without a UTC offset; their `result` is the wall-clock reading as if it were UTC, and the caller must shift it into the target time zone. Returns `NULL` if `formats` contains an unsupported specifier.
 */
extern SEXP (*stbl_chr_to_dttm)(SEXP x, SEXP formats);

/**
 * @brief Check which elements of a character vector can be converted to date-time.
 *
 * @param x The vector to check.
 * @param formats `NULL` to require RFC 3339 date-times, or a character vector of strptime-style formats, tried in order, each with an optional trailing UTC offset. Only literals and the specifiers %Y, %y, %m, %d, %H, %M, and %S are supported.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine). Returns `NULL` if `formats` contains an unsupported specifier.
 */
extern SEXP (*stbl_chr_are_dttmish)(SEXP x, SEXP formats);

/**
 * @brief Convert a character vector to duration.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a list of six double vectors (year, month, day, hour, minute, second); `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_chr_to_dur)(SEXP x);

/**
 * @brief Check which elements of a character vector can be converted to duration.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_chr_are_durish)(SEXP x);

/**
 * @brief Convert a character vector to factor.
 *
 * @param x The vector to convert.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param ordered A length-1 logical; `TRUE` to produce an ordered factor.
 * @return A list with elements `result` (a factor; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_chr_to_fct)(SEXP x, SEXP levels, SEXP ordered);

/**
 * @brief Check which elements of a character vector can be converted to factor.
 *
 * @param x The vector to check.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param to_na A character vector of values that are treated as `NA` (and so are valid), or `NULL`.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_chr_are_fctish)(SEXP x, SEXP levels, SEXP to_na);

/**
 * @brief Convert a character vector to function.
 *
 * Length checks and `NULL` handling are the caller's responsibility.
 *
 * @param x The vector to convert.
 * @param definition_env The environment in which to look up unqualified function names.
 * @return The function found for `x` (a length-1 string, either `name` or `pkg::name`). Raises a classed error if there is no such function.
 */
extern SEXP (*stbl_chr_to_fn)(SEXP x, SEXP definition_env);

/**
 * @brief Check which elements of a character vector can be converted to function.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_chr_are_fnish)(SEXP x);

/**
 * @brief Convert a character vector to integer.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (an integer vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_chr_to_int)(SEXP x);

/**
 * @brief Check which elements of a character vector can be converted to integer.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_chr_are_intish)(SEXP x);

/**
 * @brief Convert a character vector to logical.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a logical vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_chr_to_lgl)(SEXP x);

/**
 * @brief Check which elements of a character vector can be converted to logical.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_chr_are_lglish)(SEXP x);

/**
 * @brief Convert a character vector to time of day.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a double vector of seconds since UTC midnight; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_chr_to_time)(SEXP x);

/**
 * @brief Check which elements of a character vector can be converted to time of day.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_chr_are_timeish)(SEXP x);

/* cpx -> * */

/**
 * @brief Convert a complex vector to character.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a character vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_cpx_to_chr)(SEXP x);

/**
 * @brief Check which elements of a complex vector can be converted to character.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_cpx_are_chrish)(SEXP x);

/**
 * @brief Convert a complex vector to double.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a double vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_cpx_to_dbl)(SEXP x);

/**
 * @brief Check which elements of a complex vector can be converted to double.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_cpx_are_dblish)(SEXP x);

/**
 * @brief Convert a complex vector to factor.
 *
 * @param x The vector to convert.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param ordered A length-1 logical; `TRUE` to produce an ordered factor.
 * @return A list with elements `result` (a factor; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_cpx_to_fct)(SEXP x, SEXP levels, SEXP ordered);

/**
 * @brief Check which elements of a complex vector can be converted to factor.
 *
 * @param x The vector to check.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param to_na A character vector of values that are treated as `NA` (and so are valid), or `NULL`.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_cpx_are_fctish)(SEXP x, SEXP levels, SEXP to_na);

/**
 * @brief Convert a complex vector to integer.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (an integer vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_cpx_to_int)(SEXP x);

/**
 * @brief Check which elements of a complex vector can be converted to integer.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_cpx_are_intish)(SEXP x);

/**
 * @brief Convert a complex vector to logical.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a logical vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_cpx_to_lgl)(SEXP x);

/**
 * @brief Check which elements of a complex vector can be converted to logical.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_cpx_are_lglish)(SEXP x);

/* dbl -> * */

/**
 * @brief Convert a double vector to character.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a character vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_dbl_to_chr)(SEXP x);

/**
 * @brief Check which elements of a double vector can be converted to character.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_dbl_are_chrish)(SEXP x);

/**
 * @brief Convert a double vector to factor.
 *
 * @param x The vector to convert.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param ordered A length-1 logical; `TRUE` to produce an ordered factor.
 * @return A list with elements `result` (a factor; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_dbl_to_fct)(SEXP x, SEXP levels, SEXP ordered);

/**
 * @brief Check which elements of a double vector can be converted to factor.
 *
 * @param x The vector to check.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param to_na A character vector of values that are treated as `NA` (and so are valid), or `NULL`.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_dbl_are_fctish)(SEXP x, SEXP levels, SEXP to_na);

/**
 * @brief Convert a double vector to integer.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (an integer vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_dbl_to_int)(SEXP x);

/**
 * @brief Check which elements of a double vector can be converted to integer.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_dbl_are_intish)(SEXP x);

/**
 * @brief Convert a double vector to logical.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a logical vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_dbl_to_lgl)(SEXP x);

/**
 * @brief Check which elements of a double vector can be converted to logical.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_dbl_are_lglish)(SEXP x);

/* fct -> * */

/**
 * @brief Convert a factor to character.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a character vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_fct_to_chr)(SEXP x);

/**
 * @brief Check which elements of a factor can be converted to character.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_fct_are_chrish)(SEXP x);

/**
 * @brief Convert a factor to double.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a double vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_fct_to_dbl)(SEXP x);

/**
 * @brief Check which elements of a factor can be converted to double.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_fct_are_dblish)(SEXP x);

/**
 * @brief Convert a factor to factor.
 *
 * @param x The vector to convert.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param ordered A length-1 logical; `TRUE` to produce an ordered factor.
 * @return A list with elements `result` (a factor; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_fct_to_fct)(SEXP x, SEXP levels, SEXP ordered);

/**
 * @brief Check which elements of a factor can be converted to factor.
 *
 * @param x The vector to check.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param to_na A character vector of values that are treated as `NA` (and so are valid), or `NULL`.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_fct_are_fctish)(SEXP x, SEXP levels, SEXP to_na);

/**
 * @brief Convert a factor to integer.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (an integer vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_fct_to_int)(SEXP x);

/**
 * @brief Check which elements of a factor can be converted to integer.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_fct_are_intish)(SEXP x);

/**
 * @brief Convert a factor to logical.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a logical vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_fct_to_lgl)(SEXP x);

/**
 * @brief Check which elements of a factor can be converted to logical.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_fct_are_lglish)(SEXP x);

/* int -> * */

/**
 * @brief Convert an integer vector to character.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a character vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_int_to_chr)(SEXP x);

/**
 * @brief Check which elements of an integer vector can be converted to character.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_int_are_chrish)(SEXP x);

/**
 * @brief Convert an integer vector to double.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a double vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_int_to_dbl)(SEXP x);

/**
 * @brief Check which elements of an integer vector can be converted to double.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_int_are_dblish)(SEXP x);

/**
 * @brief Convert an integer vector to factor.
 *
 * Inferred levels are sorted numerically.
 *
 * @param x The vector to convert.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param ordered A length-1 logical; `TRUE` to produce an ordered factor.
 * @return A list with elements `result` (a factor; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_int_to_fct)(SEXP x, SEXP levels, SEXP ordered);

/**
 * @brief Check which elements of an integer vector can be converted to factor.
 *
 * @param x The vector to check.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param to_na A character vector of values that are treated as `NA` (and so are valid), or `NULL`.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_int_are_fctish)(SEXP x, SEXP levels, SEXP to_na);

/**
 * @brief Convert an integer vector to logical.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a logical vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_int_to_lgl)(SEXP x);

/**
 * @brief Check which elements of an integer vector can be converted to logical.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_int_are_lglish)(SEXP x);

/* lgl -> * */

/**
 * @brief Convert a logical vector to character.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a character vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_lgl_to_chr)(SEXP x);

/**
 * @brief Check which elements of a logical vector can be converted to character.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_lgl_are_chrish)(SEXP x);

/**
 * @brief Convert a logical vector to double.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a double vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_lgl_to_dbl)(SEXP x);

/**
 * @brief Check which elements of a logical vector can be converted to double.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_lgl_are_dblish)(SEXP x);

/**
 * @brief Convert a logical vector to factor.
 *
 * @param x The vector to convert.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param ordered A length-1 logical; `TRUE` to produce an ordered factor.
 * @return A list with elements `result` (a factor; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_lgl_to_fct)(SEXP x, SEXP levels, SEXP ordered);

/**
 * @brief Check which elements of a logical vector can be converted to factor.
 *
 * @param x The vector to check.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param to_na A character vector of values that are treated as `NA` (and so are valid), or `NULL`.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_lgl_are_fctish)(SEXP x, SEXP levels, SEXP to_na);

/**
 * @brief Convert a logical vector to integer.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (an integer vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information).
 */
extern SEXP (*stbl_lgl_to_int)(SEXP x);

/**
 * @brief Check which elements of a logical vector can be converted to integer.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine).
 */
extern SEXP (*stbl_lgl_are_intish)(SEXP x);

/* lst -> * */

/**
 * @brief Convert a list to character.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a character vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information). When `x` is a single vector wrapped in a list, it is unpacked, so the length of the result can differ from `length(x)`.
 */
extern SEXP (*stbl_lst_to_chr)(SEXP x);

/**
 * @brief Check which elements of a list can be converted to character.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine). Its length is that of the converted result, which differs from `length(x)` when a single vector is unpacked.
 */
extern SEXP (*stbl_lst_are_chrish)(SEXP x);

/**
 * @brief Convert a list to double.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a double vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information). When `x` is a single vector wrapped in a list, it is unpacked, so the length of the result can differ from `length(x)`.
 */
extern SEXP (*stbl_lst_to_dbl)(SEXP x);

/**
 * @brief Check which elements of a list can be converted to double.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine). Its length is that of the converted result, which differs from `length(x)` when a single vector is unpacked.
 */
extern SEXP (*stbl_lst_are_dblish)(SEXP x);

/**
 * @brief Convert a list to factor.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a factor; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information). When `x` is a single vector wrapped in a list, it is unpacked, so the length of the result can differ from `length(x)`.
 */
extern SEXP (*stbl_lst_to_fct)(SEXP x);

/**
 * @brief Check which elements of a list can be converted to factor.
 *
 * @param x The vector to check.
 * @param levels A character vector of target levels, or `NULL` to infer the levels from the data.
 * @param to_na A character vector of values that are treated as `NA` (and so are valid), or `NULL`.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine). Its length is that of the converted result, which differs from `length(x)` when a single vector is unpacked.
 */
extern SEXP (*stbl_lst_are_fctish)(SEXP x, SEXP levels, SEXP to_na);

/**
 * @brief Convert a list to integer.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (an integer vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information). When `x` is a single vector wrapped in a list, it is unpacked, so the length of the result can differ from `length(x)`.
 */
extern SEXP (*stbl_lst_to_int)(SEXP x);

/**
 * @brief Check which elements of a list can be converted to integer.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine). Its length is that of the converted result, which differs from `length(x)` when a single vector is unpacked.
 */
extern SEXP (*stbl_lst_are_intish)(SEXP x);

/**
 * @brief Convert a list to logical.
 *
 * @param x The vector to convert.
 * @return A list with elements `result` (a logical vector; `NA` where an element could not be converted) and `valid` (a logical vector, `FALSE` for each element that could not be converted without losing information). When `x` is a single vector wrapped in a list, it is unpacked, so the length of the result can differ from `length(x)`.
 */
extern SEXP (*stbl_lst_to_lgl)(SEXP x);

/**
 * @brief Check which elements of a list can be converted to logical.
 *
 * @param x The vector to check.
 * @return A logical vector, `TRUE` for each element that can be converted without losing information (the `valid` element of the matching `to` routine). Its length is that of the converted result, which differs from `length(x)` when a single vector is unpacked.
 */
extern SEXP (*stbl_lst_are_lglish)(SEXP x);

/* range checks */

/**
 * @brief Find values of `x` below a minimum.
 *
 * @param x A double or integer vector.
 * @param min_val A length-1 double: the minimum allowed value (inclusive).
 * @return `NULL` if all values pass, otherwise an integer vector of the 1-based indices where `x < min_val`. `NA` values pass.
 */
extern SEXP (*stbl_check_min_dbl)(SEXP x, SEXP min_val);

/**
 * @brief Find values of `x` above a maximum.
 *
 * @param x A double or integer vector.
 * @param max_val A length-1 double: the maximum allowed value (inclusive).
 * @return `NULL` if all values pass, otherwise an integer vector of the 1-based indices where `x > max_val`. `NA` values pass.
 */
extern SEXP (*stbl_check_max_dbl)(SEXP x, SEXP max_val);

/**
 * @brief Find values of `x` at or below a lower bound.
 *
 * @param x A double or integer vector.
 * @param min_val A length-1 double: the lower bound, which is itself not allowed (JSON Schema exclusiveMinimum semantics).
 * @return `NULL` if all values pass, otherwise an integer vector of the 1-based indices where `x <= min_val`. `NA` values pass.
 */
extern SEXP (*stbl_check_min_dbl_exclusive)(SEXP x, SEXP min_val);

/**
 * @brief Find values of `x` at or above an upper bound.
 *
 * @param x A double or integer vector.
 * @param max_val A length-1 double: the upper bound, which is itself not allowed (JSON Schema exclusiveMaximum semantics).
 * @return `NULL` if all values pass, otherwise an integer vector of the 1-based indices where `x >= max_val`. `NA` values pass.
 */
extern SEXP (*stbl_check_max_dbl_exclusive)(SEXP x, SEXP max_val);

/**
 * @brief Run any of the four range checks, chosen by arguments.
 *
 * @param x A double or integer vector.
 * @param bound A length-1 double.
 * @param direction `"low"` (fail below the bound) or `"high"` (fail above the bound).
 * @param exclusive A length-1 logical; `TRUE` if the bound itself also fails.
 * @return `NULL` if all values pass, otherwise an integer vector of the 1-based indices of the failures.
 */
extern SEXP (*stbl_check_range_dbl)(SEXP x, SEXP bound, SEXP direction, SEXP exclusive);

/* reconcile */

/** No more specific reason for a mismatch in stbl_reconcile(). */
#define STBL_RECONCILE_NO_REASON    0
/** The values have different lengths. */
#define STBL_RECONCILE_LENGTHS      1
/** The values have different names. */
#define STBL_RECONCILE_NAMES        2
/** One value is a factor and the other is an ordered factor. */
#define STBL_RECONCILE_ORDERING     3
/** The values have different factor levels. */
#define STBL_RECONCILE_LEVELS       4
/** The values have different time zones. */
#define STBL_RECONCILE_TIME_ZONES   5
/** The data frames have different classes. */
#define STBL_RECONCILE_CLASSES      6
/** The data frames have different column names. */
#define STBL_RECONCILE_COLUMN_NAMES 7
/** The data frames have different row names. */
#define STBL_RECONCILE_ROW_NAMES    8
/** The values have different attributes. */
#define STBL_RECONCILE_ATTRIBUTES   9

/**
 * @brief Check that every value in a list is equivalent to every other value.
 *
 * Equivalence is described in the R documentation of `reconcile()`. The
 * caller raises the error, as with the conversion routines. The routine itself
 * only raises an error if `values` is not a non-empty list.
 *
 * @param values A list of at least one value.
 * @return A list with elements `result` and `mismatch`. When the values are equivalent, `result` is their narrowest common representation and `mismatch` is `NULL`. Otherwise `result` is `NULL` and `mismatch` is `list(i, j, at, reason)`: `i` and `j` (integer(1)) are the 1-based positions in `values` of the first pair that are not equivalent; `at` (integer) holds the 1-based positions, from the top, that lead to the first difference inside lists and data frames, following `values[[1]]` (it is `integer(0)` when the values differ at the top level); and `reason` (integer(1)) is one of the `STBL_RECONCILE_*` codes.
 */
extern SEXP (*stbl_reconcile)(SEXP values);

/* to */

/**
 * @brief Convert `x` to the type of `to`.
 *
 * Unclassed logical, integer, double, and character targets (and factor
 * targets) use fast C conversion routines. All other targets (Date, POSIXct,
 * hms, Period, list, and other classed prototypes) are delegated to the
 * R-level `stbl::to()`, which falls back to `vctrs::vec_cast()` for classes
 * stbl does not handle.
 *
 * The C fast paths are used only when they don't depend on `args`: with
 * non-empty `args` only character targets use a fast path (and only for
 * `allow_null` and `coerce_function`), and everything else is handled by
 * `to()`.
 *
 * A bare function `x` can't be converted to its name with
 * `coerce_function = TRUE` because C has no call-site symbol to deparse; that
 * combination raises a classed `stbl-error-coerce-character` error. To convert
 * a function to its name, pass a quosure wrapping the function, with the name
 * (or `pkg::name`) as its expression, as `x`.
 *
 * @param x The object to convert.
 * @param to A prototype of the target type.
 * @param args `R_NilValue` or a fully named list of extra arguments forwarded to the R-level `to()` (for example, `list(coerce_function = TRUE)`). Pass `R_NilValue` (or an empty list) for none. The R-level `to()` validates the names.
 * @param x_arg A string naming `x` in error messages, or `R_NilValue` for the default.
 * @param to_arg A string naming the target in error messages, or `R_NilValue` for the default.
 * @param call A call or environment to mention as the source of errors, or `R_NilValue` for the default.
 * @return The converted object. Failures raise the same classed rlang errors as the R-level `to()`.
 */
extern SEXP (*stbl_to)(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call);

/* stabilize */

/**
 * @brief Convert `x` to the type of `to` and check the result.
 *
 * This is like the R-level `stbl::stabilize()`. Conversion and checks happen in
 * the R-level `stabilize()`, so results and errors match it. As with
 * stbl_to(), a bare function `x` with `coerce_function = TRUE` raises
 * `stbl-error-coerce-character`.
 *
 * @param x The object to stabilize.
 * @param to A prototype of the target type.
 * @param args `R_NilValue` or a fully named list of the extra arguments of `stabilize()`, including `allow_null` and `allow_na` (for example, `list(max_characters = 10L, allow_na = FALSE)`).
 * @param x_arg A string naming `x` in error messages, or `R_NilValue` for the default.
 * @param to_arg A string naming the target in error messages, or `R_NilValue` for the default.
 * @param call A call or environment to mention as the source of errors, or `R_NilValue` for the default.
 * @return The stabilized object. Failures raise the same classed rlang errors as the R-level `stabilize()`.
 */
extern SEXP (*stbl_stabilize)(SEXP x, SEXP to, SEXP args, SEXP x_arg, SEXP to_arg, SEXP call);

/* setup */

/**
 * @brief Look up every stbl routine.
 *
 * Call this once before using any other routine, typically from your package's
 * `R_init_<pkg>()` function. stbl must be loaded (it is when your package
 * imports or depends on it, or you call `loadNamespace("stbl")` first).
 */
void stbl_init_api(void);

#endif /* STBL_API_H */
