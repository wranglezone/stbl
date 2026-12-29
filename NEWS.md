# stbl (development version)

## Breaking changes

* Names on an atomic `.required` (`stabilize_lst()`, `stabilize_df()`, and their `specify_*()` versions) are now significant: a named element is a conditional requirement (see "New features" below). If you generate `.required` programmatically in a way that produces names (e.g., with `sapply()` over a character vector), wrap it in `unname()` (#291).
* `specify_<vector>()` (and their scalar variants and synonyms), `specify_names()`, and `specify_each()` (other than the `spec` argument) now require named arguments (#402).
* `stabilize_lst()` and `specify_lst()` (and their synonyms) rename `.named` to `.extra_named` and `.unnamed` to `.extra_unnamed`, to avoid overlap with the `named` argument of other functions. The error classes for extra elements are now `<stbl-error-bad_extra_named>` and `<stbl-error-bad_extra_unnamed>` (#461).
* `to_chr()`, `to_chr_scalar()`, `stabilize_chr()`, `stabilize_chr_scalar()`, `specify_chr()`, and `specify_chr_scalar()` (and their synonyms, and so `to()` with a character target) gain a `coerce_function` argument, defaulting to `FALSE`. Use `coerce_function = TRUE` to restore the previous behavior (#393).
* `stbl_to()` (C API) gains an `args` argument for extra arguments such as `coerce_function` that are forwarded to `to()`. Update existing C callers to pass `R_NilValue` for none. A bare function with `coerce_function = TRUE` can't be converted to its name from C and raises a `<stbl-error-coerce-character>` error; pass a quosure wrapping the function instead (#447).
* `to()` with a data frame target now names the column after the variable (rather than `x`). `to_df()` and `stabilize_df()` follow the same rule: a vector is converted to a one-column data frame named `x_arg` if that is a syntactic name, and is otherwise an error. So `stabilize_df()` now accepts a vector passed as a variable (#462).

## New features

* `expect_pkg_error_snapshot()`, `expect_pkg_message_snapshot()`, and `expect_pkg_warning_snapshot()` now document that they evaluate `object` twice (#468).
* `stabilize_df()` and `specify_df()` (and their synonyms) gain `.named` to check column names and `.unique` to require distinct rows (#448).
* `stabilize_lst()` and `stabilize_df()` (and their synonyms) gain a `.to_arg` argument, so `stabilize()` names both `x` and the target when list and data frame conversions fail (#459).
* New `stabilize()` function (and its synonym `stabilise()`) converts `x` to the type of its `.to` argument and checks the result with the matching `stabilize_*()` function, or with `stabilize_arg()` if there is none (#448, #461).
* `stabilize_chr()`, `stabilize_date()`, `stabilize_dbl()`, `stabilize_dttm()`, `stabilize_dur()`, `stabilize_fct()`, `stabilize_int()`, `stabilize_lgl()`, and `stabilize_time()` (and their scalar variants and synonyms) gain a `to_arg` argument to name the conversion target in error messages, as in the `to_*()` functions (#448).
* `stabilize_arg()` with `unique = TRUE` now compares the rows of a data frame, instead of giving wrong results (#448).
* `stabilize_arg()` (and so `stabilize()`) now throws classed stbl errors when `x` can't be checked for `NA` values, size, or uniqueness, and no longer warns when checking a function for `NA` values. Conversion errors from `to()` and the `to_*()` functions now include the underlying error as their parent, which can explain why the conversion failed (#448).
* New `stbl_stabilize()` C callable is the C API equivalent of `stabilize()` (#458).
* New `are_date_ish()`, `are_dttm_ish()` (and its synonym `are_datetime_ish()`), `are_time_ish()`, and `are_dur_ish()` (and its synonym `are_duration_ish()`), and the corresponding `is_*_ish()` functions, check whether each element of an object can be converted to a date, date-time, time-of-day, or duration (#439). The C API gains `stbl_chr_are_dateish()`, `stbl_chr_are_dttmish()`, `stbl_chr_are_timeish()`, and `stbl_chr_are_durish()` for checking character vectors in C.
* New `compile_pkg_error_classes()` builds an error class chain for a package. Use it for the new `new_error_class` argument of `replace_stbl_error()` to create errors that are compatible with `expect_pkg_error_classes()`. `replace_stbl_error()` keeps the original `{stbl}` classes on the new error (so calls can be chained), and `expect_pkg_error_classes()` ignores `{stbl}` classes when testing errors from other packages. The `subclass` argument of `ignore_stbl_error()` and `replace_stbl_error()` is soft-deprecated in favor of `stbl_error_subclass`, and `additional_class` in `replace_stbl_error()` in favor of `new_error_class` (#430).
* New `reconcile()` returns the narrowest common representation of equivalent values, or errors if they are not equivalent (#408).
* `reconcile()` and `stabilize_all_of()` now do their comparisons in C, which is faster for large inputs: in benchmarks on 1e6-element vectors, comparing integer and double vectors was about 9x faster, and comparing nested lists of 1e4 elements was about 150x faster. `stbl_reconcile()` is also registered as a C callable in the public C API (#414).
* `stabilize_all_of()` now accepts specs whose results are equivalent but differ in type (such as integer and double), and returns the same result regardless of spec order (#408).
* `stabilize_lst()`, `stabilize_lst_positional()`, `stabilize_df()`, and their `specify_*()` versions gain `.allow_na` to reject `NA` elements (lists) or values (data frames). `bad_na` errors for data frames now report the column and row of each `NA` instead of matrix indices, including from `stabilize()` (#460).
* `stabilize_lst()`, `stabilize_df()`, `specify_lst()`, and `specify_df()` gain `.patterns` to apply specs to every element or column whose name matches a regular expression (#292).
* `stabilize_lst()` and `specify_lst()` (and their synonyms) gain a `.simplify` argument (default `FALSE`) to combine a list of scalars with a common type into an atomic vector (#407).
* New `stabilize_lst_positional()` (and its synonyms `stabilise_lst_positional()`, `stabilize_list_positional()`, `stabilise_list_positional()`, `stabilize_tuple()`, and `stabilise_tuple()`) and `specify_lst_positional()` (with synonyms `specify_list_positional()` and `specify_tuple()`) validate a list positionally, applying a different spec to each element, like JSON Schema tuple arrays (#284).
* `stabilize_names()`, `stabilize_lst()`, `stabilize_df()`, and their `specify_*()` versions accept a list for `required` / `.required` to express conditional requirements, similar to JSON Schema `dependentRequired` (#291).
* New `stabilize_names()` (and its synonym `stabilise_names()`) and `specify_names()` validate and optionally convert only the names of an object, leaving its class and values alone (#26).
* The C API fills the gaps in its conversion routines. It gains `stbl_cpx_to_chr()`, `stbl_cpx_to_fct()`, `stbl_cpx_to_lgl()`, `stbl_dbl_to_fct()`, `stbl_fct_to_fct()`, `stbl_int_to_lgl()`, and `stbl_lgl_to_fct()`, the matching `stbl_*_are_*ish()` routines, `stbl_int_are_fctish()`, `stbl_lst_are_chrish()`, `stbl_lst_are_dblish()`, `stbl_lst_are_fctish()`, `stbl_lst_are_intish()`, and `stbl_lst_are_lglish()` (#450).
* The C API gains `stbl_chr_to_date()`, `stbl_chr_to_dttm()`, `stbl_chr_to_time()`, and `stbl_chr_to_dur()` for parsing character vectors in C, and `stbl_check_range_dbl()` for checking whether a number falls within a range. All are declared in `stbl.h` (#440, #441).
* `to()` gains an explicit `allow_null` argument. `to_each()` gains `to_arg` and `x_class` arguments (forwarded to `spec` when supplied), and `to_one_of()` and `to_any_of()` gain a `to_arg` argument (#419).
* `to_date()`, `to_dttm()`, `to_date_scalar()`, and `to_dttm_scalar()` (and their synonyms and methods) gain an `accepted_datetime_formats` argument to parse character input with custom `strptime()`-style formats. Defaults preserve the previous behavior (#437, #439).
* `to_date()`, `to_dttm()`, `to_time()`, and `to_dur()` parse character input in C, making them up to about 100 times faster on large vectors. `stabilize_date()`, `stabilize_dttm()`, and `stabilize_time()` use C for range checks, and an `NA` bound is now ignored instead of failing with an obscure error (#440).
* `to_lgl()` and `are_lgl_ish()` (and their synonyms and related functions) now accept complex values with a zero imaginary part (#450).
* New `use_stbl_c()` sets up your package to use the stbl C API. Its documentation also describes every routine of the stbl C API (#457).

## Bug fixes

* `stabilize_lst()` and `stabilize_df()` (and their `specify_*()` versions) now require every name in `.required`, not just names that have a spec in `...`. A call with `.extra_named = FALSE` (or `.extra_cols = FALSE`) and a required name that has no spec now errors early with class `<stbl-error-bad_required>` (#291, #461).
* `specify_lst()` gains the `.allow_duplicate_names` argument of `stabilize_lst()`, so a specified list stabilizer can allow duplicate names (#400).
* `stbl_to()` (C API) now builds factor levels the same way as `to()`: levels inferred from doubles are in numeric order, and a factor input keeps its levels (#450).
* `stbl_to()` (C API) now sends classed input other than factors, such as a `Date`, to `to()`, so it gives the same result or error as `to()` instead of converting by base type (#452).
* `to_chr()` now honors `coerce_function = TRUE` for function and quosure elements in lists, so `to_chr(list(cli::cli_abort), coerce_function = TRUE)` returns `"cli::cli_abort"` (#451).
* `to_lst()` and the `to_df()` and `to_fn()` methods now accept an `x_class` argument, like the other `to_*()` functions, and `to()` now passes `x_class` along to `to_lst()` and `to_df()` (#419).
* `to_date()`, `to_dttm()`, `to_dur()`, `to_time()`, `to_df()`, and `to()` for those classes now convert an empty list to an empty vector of the target type (or a zero-row, zero-column data frame for `to_df()`), consistent with the other `to_*()` functions (#392).
* `to_dttm()` now errors for wall-clock times that fall in a daylight-saving gap (such as `"2024-03-10 02:30:00"` in `America/New_York`) when parsed with `accepted_datetime_formats`, instead of silently returning midnight of that day. A literal `.` (or other regex metacharacter) in `accepted_datetime_formats` is now matched exactly, and (with multiple formats) a nonexistent local time no longer falls through to a later format (#440, #439).
* `to_dttm_scalar()`, `stabilize_dttm_scalar()`, and their synonyms and `specify_*()` versions now apply and validate `tz` for length-1 date-times, consistent with `to_dttm()`. Previously a length-1 date-time was returned unchanged, so `tz` was ignored and an invalid `tz` did not error (#423).
* `specify_chr()` and `specify_chr_scalar()` (and their synonyms) and `to()` now return the function's name instead of `"x"` when `coerce_function = TRUE`, e.g., `specify_chr(coerce_function = TRUE)(mean)` returns `"base::mean"`, as does `to(mean, "a", coerce_function = TRUE)` (#394, #395).
* All functions that accept `...` now give informative errors when unused arguments are supplied, instead of silently discarding them (#444).

## Deprecations

* `stabilize_df(.col_names)` and `specify_df(.col_names)` are deprecated in favor of `.required` (#291).

# stbl 0.6.0

## New features

* `stabilize_arg()`, `stabilize_chr()`, `stabilize_date()`, `stabilize_dbl()`, `stabilize_dttm()`, `stabilize_dur()`, `stabilize_fct()`, `stabilize_int()`, `stabilize_lgl()`, `stabilize_time()`, their `*_scalar()` variants, and the corresponding `specify_*()` functions gain a `named` argument to require that an object is named (`TRUE`), is not named (`FALSE`), has names drawn from a character vector, or has names that all satisfy a spec such as `specify_chr(regex = "^[a-z_]+$")` (#8).
* `stabilize_lst()` and `specify_lst()` gain a `.coerce_function` argument, so functions can be converted to lists from the wrappers (#380).
* `to_date()`, `to_dttm()`, `to_time()`, and `to_dur()` (and so `to()` with `Date`, `POSIXct`, `hms`, and `Period` targets, their `*_scalar()` variants, and the corresponding `stabilize_*()` and `specify_*()` functions) gain a `treat_number_as` argument to control how numbers are interpreted. `to_date()` now also accepts and respects a `tz` argument for inputs where a timezone makes sense (#372, #381, #382, #387).
* `to()`, all `to_*()` functions, and `stbl_to()` (C API) gain a `to_arg` argument, like `vctrs::vec_cast()`. When supplied, conversion errors name both sides (#371).
* `to()` now dispatches to `to_date()`, `to_dttm()`, `to_time()`, and `to_dur()` for `Date`, `POSIXct`, `hms`, and `Period` prototypes, respectively, and falls back to `vctrs::vec_cast()` for other prototype classes (#366, #367).
* New `resolve_tz()` returns the name of the time zone an object is displayed in, using your local time zone if the object doesn't name one. Use it as the `tz` argument of `to_dttm()`, `stabilize_dttm()`, and related functions to keep an object's time zone instead of converting to UTC (#370).

## Bug fixes

* The `to_*()` functions (and so the `stabilize_*()` and `specify_*()` functions, `to()`, and the C API) no longer drop the names of their input during conversion.
* `to_dttm()`, `stabilize_dttm()`, `specify_dttm()`, and their scalar and `datetime` variants now convert `tz = ""` to the name of your local time zone (such as `"America/Chicago"`) instead of returning a date-time with an empty `tzone`. The instant in time is unchanged. Similarly, `to()` with a `POSIXct` target whose time zone is `""` or missing (such as `Sys.time()`) now returns a date-time in your local time zone, named explicitly, instead of UTC (#370).
* `stbl_to()` (C API) failures now have the same classes, messages, and fields as `to()` errors. `stbl_to()` gains `x_arg` and `call` arguments for error context; pass `R_NilValue` to use the defaults (#369).
* `to_date()`, `to_dbl()`, `to_dttm()`, `to_dur()`, `to_int()`, `to_lst()`, and `to_time()` now raise `<stbl-error-coerce-*>` errors instead of vctrs or base errors when the default method cannot coerce `x` (such as raw vectors) (#369).
* `to_chr()` now has a dedicated condition method that returns a single string including the full condition class hierarchy and message in snapshot-style formatting (#258). It also now converts formulas to a single readable string (for example, `"x ~ y"`) (#259).

# stbl 0.5.0

## Breaking changes

* `stabilize_present()` is now named `assert_present()`, since it doesn't stabilize (coerce) its input; it only asserts that the input is not `NULL`. Calling `stabilize_present()` now throws a "deprecated"-classed error directing you to `assert_present()` (#299).
* `expect_pkg_error_snapshot()`, `expect_pkg_message_snapshot()`, and `expect_pkg_warning_snapshot()` now produce snapshots that mirror `testthat::expect_snapshot()`, showing the bare expression under `Code` and the condition class alongside its message (#301). Error messages for element-wise and incompatible-value failures also now list the failing locations and, where relevant, values, and the condition objects carry matching `locations` and `values` elements (#274, #332). Existing snapshots of these messages must be re-accepted; use `testthat::skip_if_not_installed("stbl", minimum_version = "0.5.0")` to skip such tests with older versions of `{stbl}`.

## New features

* New assertion functions `assert_not()` and `assert_contains()`: `assert_not()` errors when `x` would be accepted (coerced or validated) by a single `spec`, and `assert_contains()` checks that the number of elements matching a `spec` falls within a given range (#289, #290).
* New functions `ignore_stbl_error()` and `replace_stbl_error()` catch a `{stbl}` error of a given `subclass` (defaulting to any `{stbl}` error). `ignore_stbl_error()` returns `NULL`, allowing callers to suppress expected validation failures; `replace_stbl_error()` replaces the error's message with a custom one, with an optional `additional_class` argument to prepend extra classes to the error class list (#178, #334).
* New "meta-stabilizer" functions compose other stabilizers and specs: `stabilize_all_of()` requires every stabilizer in `...` to succeed, `stabilize_any_of()` returns the first successful result, `stabilize_one_of()` requires exactly one success, and `stabilize_each()` applies a single spec to every element. Matching `to_*()` and `specify_*()` variants are also available (#215, #278, #285, #286, #287, #288).
* The `stabilize_*()` and `specify_*()` functions gain new constraint arguments: `min_characters`/`max_characters` for character vectors (#275), `allowed_values` to restrict input to a fixed set of permitted values (#282), `exclusive_min_value`/`exclusive_max_value` for strict numeric bounds (#276), `multiple_of` to require values that are a multiple of a given value (#283), and `unique`/`.unique` to reject duplicate elements (#280). See each function's documentation for details.
* New `date`, `dttm`, `time`, and `dur` function families (`to_date()`, `stabilize_date()`, `to_dttm()`, `stabilize_dttm()`, `to_time()`, `stabilize_time()`, `to_dur()`, `stabilize_dur()`, plus matching `specify_*()` factories) validate and coerce [RFC 3339](https://www.rfc-editor.org/info/rfc3339/) / [ISO 8601](https://en.wikipedia.org/wiki/ISO_8601) temporal values. `stabilize_date()` and `stabilize_dttm()` also accept unambiguous locale-dependent formats via a new `accepted_datetime_formats` argument and the `locale_datetime_formats()` helper (#104, #105, #294, #295, #326).
* `stabilize_df()` and `stabilize_lst()` (and their `specify_*()` factories) are more flexible about named elements: `.required` marks named specs as optional (#279), `.extra_cols`/`.named`/`.unnamed` accept `TRUE` to allow extra or unnamed elements unchecked (#281), and `.allow_zero_length` lets a zero-length input skip the required-element check (#344).

## Bug fixes

* `stabilize_lst()` (and `stabilize_df()`, which delegates to it) now correctly detects missing required named elements even when `.x` has no named elements at all, such as `list()` or `list(1L, 2L)`. Previously, the required-element check was silently skipped whenever `.x` had no named elements (#344).
* `to_chr()`, `to_dbl()`, `to_fct()`, `to_int()`, and `to_lgl()` now throw an informative "incompatible values" error listing the failing locations and values when a list contains elements that can't be converted, instead of a generic "can't coerce" error (#273, #335).
* `to_fct()` and related factor helpers now support an `ordered` argument, preserving ordered factors by default and allowing `to(..., factor(...))` to inherit orderedness from either `x` or `.to` (#246).
* `stabilize_*(NULL, allow_null = TRUE)` always returns `NULL`, without checking other `stabilize_*()` rules. For example, `stabilize_int(NULL, min_value = 1)` now returns `NULL`, rather than erroring (#353).

# stbl 0.4.0

## Breaking changes

* `to_df()` and `to_lst()` now error if extra arguments are passed in `...`. Previously, these extra arguments were silently discarded (#200).
* `to_chr()` now converts named functions to a string representing their name instead of erroring. Package functions are returned as `"pkg::fn"` (e.g., `to_chr(mean)` returns `"base::mean"`). Anonymous functions still produce an informative error. This behavior extends to `to_chr_scalar()`, `stabilize_chr()`, and `stabilize_chr_scalar()` (#251).

## New functions

* New `pkg_inform()` and `pkg_warn()` signal classed messages and warnings, respectively, with an opinionated class hierarchy, mirroring `pkg_abort()`. New `expect_pkg_message_classes()` and `expect_pkg_warning_classes()` test that the expected classes are thrown, and `expect_pkg_message_snapshot()` and `expect_pkg_warning_snapshot()` snapshot-test the full output in one step (#213).
* New function `to()` coerces `x` to the type of its `.to` argument. `stbl_to()` is also registered as a C callable in a new public C API (#182).
* New `to_fn()`, `are_fn_ish()`, and `is_fn_ish()` add the `fn` type family to stbl. `to_fn()` coerces strings and symbols to functions. `is_fn_ish()` checks whether a single object can be safely coerced to a function. `are_fn_ish()` checks each element of a character vector for syntactic fn-ishness (bare name or `"pkg::fn"` form) (#250).

## Bug fixes

* `expect_pkg_error_snapshot()`, `expect_pkg_message_snapshot()`, and `expect_pkg_warning_snapshot()` now produce stable snapshots when run under `devtools::test_coverage_active_file()`. `specify_*()` functions now also produce stable function-body snapshots under coverage (#253).
* `expect_pkg_message_classes()` and `expect_pkg_warning_classes()` now support assignments inside `object` (e.g. `result <- fn_that_warns()`). `expect_pkg_message_snapshot()` and `expect_pkg_warning_snapshot()` inherit the same fix (#234).

## Other changes

* `are_*_ish()`, `to_*()`, `stabilize_dbl()`, and `stabilize_int()` are all significantly faster for large vectors, with benchmarks showing roughly 3–20× throughput improvements (#217, #218, #219, #220, #221, #226, #239).
* The `are_*_ish()`, `to_*()`, and range-check functions are now registered as C callables, as are the `*_to_chr` and `*_to_fct` families (`stbl_chr_to_fct()`, `stbl_dbl_to_chr()`, `stbl_dbl_are_chrish()`, `stbl_fct_to_chr()`, `stbl_fct_are_chrish()`, `stbl_int_to_chr()`, `stbl_int_are_chrish()`, `stbl_int_to_fct()`, `stbl_lgl_to_chr()`, and `stbl_lgl_are_chrish()`) (#235, #237, #241).
* `is_fct_ish()` now accepts a `max_levels` argument to limit the number of unique non-`NA` levels (#231).

# stbl 0.3.0

## Breaking changes

* `to_chr_scalar()`, `to_dbl_scalar()`, `to_fct_scalar()`, `to_int_scalar()`, `to_lgl_scalar()`, `stabilize_chr_scalar()`, `stabilize_dbl_scalar()`, `stabilize_fct_scalar()`, `stabilize_int_scalar()`, `stabilize_lgl_scalar()`, `specify_chr_scalar()`, `specify_dbl_scalar()`, `specify_fct_scalar()`, `specify_int_scalar()`, and `specify_lgl_scalar()` (and their synonyms) now default to `allow_null = FALSE` and `allow_zero_length = FALSE`. Pass `allow_null = TRUE` or `allow_zero_length = TRUE` to restore the previous behavior (#189, #197).

## Potential breaking changes

* Several conditions that formerly included a subclass of "stbl-error-must" no longer include that subclass. This only occurs when "stbl-error-must" was not the most specific subclass (i.e., when a more specific subclass was already included), and therefore should not impact most if any code (#136).

## New features

* New long-form and British-spelling synonym functions for all class functions. For example, `to_character()` is a synonym for `to_chr()`, `specify_logical()` for `specify_lgl()`, and `stabilise_*()` for all `stabilize_*()` functions (#164, #167).
* New `expect_pkg_error_classes()` checks that an error with the expected set of classes is thrown by `pkg_abort()`, and `expect_pkg_error_snapshot()` snapshot-tests the full error output in one step by combining `expect_snapshot()` with `expect_pkg_error_classes()` (#136, #188). New `pkg_abort()` throws errors with a standardized, opinionated collection of classes (#136).
* New specification functions: `specify_*()` creates a `"stbl_specified_fn"`, a call to the corresponding `stabilize_*()` function with arguments pre-filled. For example, `stabilize_email <- specify_chr(regex = "^[^@]+@[^@]+\\.[^@]+$")` creates a `stabilize_email()` function that validates email addresses (#147, #148, #149, #150, #151, #153, #161).
* New `stabilize_df()` and `specify_df()` validate data frame structure and contents (#142).
* New `stabilize_lst()` and `specify_lst()` validate list structure and contents and create pre-configured validators for nested validation (#110, #204).
* New `stabilize_present()` validates that a value is non-`NULL` without imposing any type constraints (#110).
* New `to_df()` (and synonym `to_data_frame()`) coerces compatible objects to a data frame, including named lists and named atomic vectors (e.g., `to_df(letters)`), with informative errors for incompatible inputs such as jagged lists (#142, #201, #203).
* New `to_lst()` (and synonym `to_list()`) coerces an object to a list, with conditional checks for `NULL` and functions (#157, #166).

## Other changes

* Revised the "Getting started with stbl" vignette to clarify what happens at each step (#139, #143, #144).
* Clarified error messages (#176, #177).

# stbl 0.2.0

## New features

* New predicate functions check if an object can be safely coerced to a specific type. The `is_*_ish()` family (`is_chr_ish()`, `is_dbl_ish()`, `is_fct_ish()`, `is_int_ish()`, and `is_lgl_ish()`) checks the entire object at once. The `are_*_ish()` family (`are_chr_ish()`, `are_dbl_ish()`, `are_fct_ish()`, `are_int_ish()`, and `are_lgl_ish()`) checks each element of a vector individually (#23, #93).
* New functions for working with doubles are available: `to_dbl()`, `to_dbl_scalar()`, `stabilize_dbl()`, and `stabilize_dbl_scalar()` (#23).
* `stabilize_chr()` now accepts patterns from `stringr::regex()`, `stringr::fixed()`, and `stringr::coll()` (#87), and can generate more informative error messages for regex failures via the new `regex_must_match()` and `regex_must_not_match()` helper functions (#52, #85, #86, #89).

## Minor improvements and fixes

* Error messages are now clearer and more standardized throughout the package (#95).
* `to_*()` functions now consistently flatten list-like inputs when no information would be lost in the process (#128).
* `to_fct()` now lists the allowed values in its error message when a value is not in the expected set, making it easier to debug (#67).
* `to_lgl()` now coerces character representations of numbers (e.g., "0" and "1") to `FALSE` and `TRUE` respectively (#30).

## Documentation

* The purpose of and vision for this package are now more clearly described in documentation (#56, #77).
* New `vignette("stbl")` provides an overview of the package and its functions (#42).

# stbl 0.1.1

* Update formatting in DESCRIPTION and examples.

# stbl 0.1.0

* Initial CRAN submission.
