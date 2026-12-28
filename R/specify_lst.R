#' Create a specified list stabilizer function
#'
#' `specify_lst()` creates a function that will call [stabilize_lst()] with the
#' provided arguments. `specify_list()` is a synonym of `specify_lst()`.
#'
#' @inheritParams stabilize_lst
#'
#' @returns A function of class `"stbl_specified_fn"` that calls
#'   [stabilize_lst()] with the provided arguments. The generated function will
#'   also accept `...` for additional named element specifications to pass to
#'   [stabilize_lst()]. You can copy/paste the body of the resulting function if
#'   you want to provide additional context or functionality.
#' @family list functions
#' @family specification functions
#' @export
#'
#' @examples
#' stabilize_config <- specify_lst(
#'   name = specify_chr_scalar(allow_na = FALSE),
#'   version = stabilize_int_scalar,
#'   debug = specify_lgl_scalar(allow_na = FALSE),
#'   .extra_unnamed = stabilize_chr_scalar
#' )
#' stabilize_config(list(name = "myapp", version = 1L, debug = FALSE, "extra"))
#' try(
#'   stabilize_config(
#'     list(name = "myapp", version = 1L, debug = FALSE, c("a", "b"))
#'   )
#' )
#'
#' # Mark some elements as optional via .required
#' stabilize_settings <- specify_lst(
#'   name = stabilize_chr,
#'   nickname = stabilize_chr,
#'   .required = "name"
#' )
#' stabilize_settings(list(name = "Alice"))
#'
#' # Require an element only when another is present
#' stabilize_payment <- specify_lst(
#'   name = stabilize_chr,
#'   card = stabilize_int,
#'   address = stabilize_chr,
#'   .required = list("name", card = "address")
#' )
#' try(stabilize_payment(list(name = "Alice", card = 1L)))
specify_lst <- function(
  ...,
  .patterns = NULL,
  .extra_named = NULL,
  .extra_unnamed = NULL,
  .allow_duplicate_names = FALSE,
  .unique = FALSE,
  .allow_null = TRUE,
  .allow_na = TRUE,
  .allow_zero_length = TRUE,
  .min_size = NULL,
  .max_size = NULL,
  .required = ...names(),
  .coerce_function = FALSE,
  .simplify = FALSE
) {
  element_specs <- list(...)
  structure(
    function(
      .x,
      ...,
      .x_arg = caller_arg(.x),
      .call = caller_env(),
      .x_class = object_type(.x)
    ) {
      rlang::inject(
        stabilize_lst(
          .x,
          !!!element_specs,
          !!!list(...),
          .patterns = .patterns,
          .extra_named = .extra_named,
          .extra_unnamed = .extra_unnamed,
          .allow_duplicate_names = .allow_duplicate_names,
          .unique = .unique,
          .allow_null = .allow_null,
          .allow_na = .allow_na,
          .allow_zero_length = .allow_zero_length,
          .min_size = .min_size,
          .max_size = .max_size,
          .required = .required,
          .coerce_function = .coerce_function,
          .simplify = .simplify,
          .x_arg = .x_arg,
          .call = .call,
          .x_class = .x_class
        )
      )
    },
    class = c("stbl_specified_fn", "function")
  )
}

#' @export
#' @rdname specify_lst
specify_list <- specify_lst
