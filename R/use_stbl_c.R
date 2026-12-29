#' Use the stbl C API in another package
#'
#' `use_stbl_c()` copies the stbl C API (the header `stbl.h` and its companion
#' source file `stbl.c`) into the `src` directory of another package, and adds
#' stbl to the `LinkingTo` field of that package's `DESCRIPTION`. The routines
#' are then available to the C code of that package. stbl's R functions have
#' the same behavior as these routines, so C code can convert and check objects
#' the same way R code does.
#'
#' This function requires the fs and desc packages.
#'
#' @section Using the API:
#' After running `use_stbl_c()`:
#'
#' 1. Make sure stbl is loaded when your package is. For example, import
#'    something from stbl in your `NAMESPACE` (or add stbl to `Imports` and call
#'    `requireNamespace("stbl")` from your `.onLoad()`).
#' 2. Call `stbl_init_api()` once from your package's `R_init_<pkg>()` function
#'    (usually in `src/init.c`). This looks up every routine in stbl.
#' 3. `#include "stbl.h"` in any C file that uses a routine.
#'
#' ```c
#' #include <R.h>
#' #include <Rinternals.h>
#' #include <R_ext/Rdynload.h>
#' #include "stbl.h"
#'
#' void R_init_mypkg(DllInfo *dll) {
#'   stbl_init_api();
#'   R_registerRoutines(dll, NULL, NULL, NULL, NULL);
#'   R_useDynamicSymbols(dll, FALSE);
#' }
#' ```
#'
#' Routines are function pointers, so a routine is called like a function:
#' `SEXP out = stbl_chr_to_int(x);`. Routines allocate their results, so
#' `PROTECT()` them as usual. Most routines don't signal errors for values that
#' can't be converted. Instead, they report which values failed, and the
#' calling code decides what to do. The exceptions are `stbl_to()` and
#' `stbl_stabilize()` (see below), which signal the same classed errors as `to()`
#' and `stabilize()`.
#'
#' Run `use_stbl_c()` again after updating stbl to update the files in your
#' package.
#'
#' @eval .c_api_docs()
#'
#' @param target_pkg_root (`character(1)`) The root directory of the package to
#'   add the C API to. The files are saved in the `src` directory of this
#'   package, which is created if it doesn't exist.
#' @param ask (`logical(1)`) Should the user be asked to confirm before files
#'   are written or updated? Defaults to `TRUE` for interactive sessions.
#'
#' @returns A character vector of the paths of the files that were written or
#'   updated (including `DESCRIPTION` if it was updated), invisibly. It is empty
#'   if everything was already up to date. Errors if the user declines to
#'   continue, or if `target_pkg_root` is not the root of an R package.
#' @export
#'
#' @examplesIf rlang::is_installed(c("desc", "fs"))
#' # Create a minimal package in a temporary directory.
#' pkg <- file.path(tempdir(), "mypkg")
#' dir.create(pkg)
#' writeLines(c("Package: mypkg", "Version: 0.0.1"), file.path(pkg, "DESCRIPTION"))
#'
#' use_stbl_c(pkg, ask = FALSE)
#' list.files(file.path(pkg, "src"))
#'
#' unlink(pkg, recursive = TRUE)
use_stbl_c <- function(
  target_pkg_root = ".",
  ask = rlang::is_interactive()
) {
  rlang::check_installed(c("desc", "fs"), "to install the stbl C API.")
  target_pkg_root <- stabilize_chr_scalar(target_pkg_root)
  ask <- stabilize_lgl_scalar(ask)

  desc_path <- fs::path(target_pkg_root, "DESCRIPTION")
  if (!fs::file_exists(desc_path)) {
    .stbl_abort(
      c(
        "{.arg target_pkg_root} must be the root of an R package.",
        x = "Can't find {.file {desc_path}}."
      ),
      c("use_stbl_c", "bad_package_root")
    )
  }

  target_src_dir <- fs::path(target_pkg_root, "src")
  api_files <- fs::dir_ls(.c_api_dir(), type = "file")
  target_files <- fs::path(target_src_dir, fs::path_file(api_files))
  needs_copy <- !fs::file_exists(target_files) |
    !.files_identical(api_files, target_files)

  pkg_desc <- desc::desc(file = desc_path)
  needs_linking <- !.has_linking_to(pkg_desc)

  if (!any(needs_copy) && !needs_linking) {
    .stbl_inform(
      c(
        v = "The stbl C API is already up to date in {.file {target_pkg_root}}."
      ),
      c("use_stbl_c", "current")
    )
    return(invisible(character()))
  }

  changes <- c(
    target_files[needs_copy],
    if (needs_linking) desc_path
  )
  if (ask && !.confirm_changes(changes, needs_linking)) {
    .stbl_abort("Canceled by the user.", c("use_stbl_c", "canceled"))
  }

  if (any(needs_copy)) {
    fs::dir_create(target_src_dir)
    fs::file_copy(api_files[needs_copy], target_files[needs_copy], TRUE)
  }
  if (needs_linking) {
    pkg_desc$set_dep("stbl", "LinkingTo")
    pkg_desc$write()
  }

  .stbl_inform(
    c(
      v = "Wrote {.file {changes}}.",
      i = "Call {.code stbl_init_api()} from {.code R_init_<pkg>()}, and make sure stbl is loaded with your package. See {.code ?stbl::use_stbl_c}."
    ),
    c("use_stbl_c", "wrote")
  )
  invisible(as.character(changes))
}

#' Find the directory of the installed C API
#'
#' @returns (`character(1)`) The path to the directory that contains `stbl.h`
#'   and `stbl.c`.
#' @keywords internal
.c_api_dir <- function() {
  rlang::check_installed("fs", "to find the stbl C API.")
  fs::path_package("stbl", "include")
}

#' Check whether pairs of files have identical content
#'
#' @param a,b (`character`) Paths of the same length. Elements of `b` that don't
#'   exist are never identical.
#' @returns (`logical`) `TRUE` for each pair with identical content. Line endings
#'   are ignored, because git may change them.
#' @keywords internal
.files_identical <- function(a, b) {
  vapply(
    seq_along(a),
    function(i) {
      file.exists(b[[i]]) &&
        identical(
          readLines(a[[i]], warn = FALSE),
          readLines(b[[i]], warn = FALSE)
        )
    },
    logical(1)
  )
}

#' Check whether a package already links to stbl
#'
#' @param pkg_desc A [desc::desc()] object.
#' @returns (`logical(1)`)
#' @keywords internal
.has_linking_to <- function(pkg_desc) {
  deps <- pkg_desc$get_deps()
  any(deps$package == "stbl" & deps$type == "LinkingTo")
}

#' Ask the user to confirm changes
#'
#' @param changes (`character`) Paths that will be written.
#' @param needs_linking (`logical(1)`) Is `DESCRIPTION` going to be updated?
#' @returns (`logical(1)`) `TRUE` if the user agrees.
#' @keywords internal
.confirm_changes <- function(changes, needs_linking) {
  .stbl_inform(
    c(
      "stbl will write or update:",
      stats::setNames(
        paste0("{.file ", changes, "}"),
        rep("*", length(changes))
      )
    ),
    c("use_stbl_c", "confirm")
  )
  if (needs_linking) {
    .stbl_inform(
      c(i = "{.file DESCRIPTION} will get stbl in {.field LinkingTo}."),
      c("use_stbl_c", "confirm_linking")
    )
  }
  utils::menu(c("Yes", "No"), title = "Continue?") == 1L
}

#' Build the C API section of the `use_stbl_c()` documentation
#'
#' The documentation of each routine comes from the doxygen-style comments in
#' `inst/include/stbl.h`, so the documentation and the header can't drift
#' apart. This function is evaluated by roxygen2 (with `@eval`) when the
#' documentation is built.
#'
#' @returns (`character`) Roxygen lines.
#' @keywords internal
.c_api_docs <- function() {
  header <- readLines(fs::path(.c_api_dir(), "stbl.h"), warn = FALSE)
  items <- .parse_c_api(header)
  sections <- unique(vapply(items, \(x) x$section, character(1)))
  body <- unlist(lapply(sections, function(section) {
    in_section <- items[vapply(items, \(x) x$section == section, logical(1))]
    c(
      "",
      paste0("## `", section, "`"),
      unlist(lapply(in_section, .c_api_item_docs))
    )
  }))
  c(
    "@section C API reference:",
    "The routines and constants below are declared in `stbl.h`.",
    "Arguments are `SEXP`s unless noted otherwise.",
    body
  )
}

#' Format the documentation for one item of the C API
#'
#' @param item (`list`) One element of the result of `.parse_c_api()`.
#' @returns (`character`) Markdown lines.
#' @keywords internal
.c_api_item_docs <- function(item) {
  out <- c("", paste0("### `", item$signature, "`"), "")
  if (!is.null(item$brief)) {
    out <- c(out, .escape_roxygen(item$brief), "")
  }
  if (length(item$details)) {
    out <- c(out, unlist(lapply(item$details, \(x) c(.escape_roxygen(x), ""))))
  }
  if (length(item$params)) {
    out <- c(
      out,
      "Arguments:",
      "",
      paste0(
        "* `",
        names(item$params),
        "`: ",
        vapply(item$params, .escape_roxygen, character(1))
      ),
      ""
    )
  }
  if (!is.null(item$return)) {
    out <- c(out, paste("Returns:", .escape_roxygen(item$return)), "")
  }
  out
}

#' Escape text for roxygen2 markdown
#'
#' Text inside backticks is left alone. Elsewhere, `@` would start a roxygen2
#' tag. (roxygen2 escapes `%` itself.)
#'
#' @param x (`character(1)`) Text.
#' @returns (`character(1)`) Escaped text.
#' @keywords internal
.escape_roxygen <- function(x) {
  pieces <- strsplit(x, "`", fixed = TRUE)[[1]]
  is_text <- seq_along(pieces) %% 2 == 1
  pieces[is_text] <- gsub("@", "@@", pieces[is_text], fixed = TRUE)
  out <- paste(pieces, collapse = "`")
  if (endsWith(x, "`")) {
    out <- paste0(out, "`")
  }
  out
}

#' Parse the doxygen-style comments of `stbl.h`
#'
#' Each documented item is a `/** ... */` comment followed by either a routine
#' declaration (`extern SEXP (*name)(SEXP x);` or `void name(void);`) or a
#' `#define`. A comment on its own line like `/* chr -> * */` starts a new
#' section. The recognized tags are `@brief`, `@param`, and `@return`; other
#' text before the first tag is the details.
#'
#' @param header (`character`) The lines of the header.
#' @returns (`list`) One element per documented item, each a list with
#'   `section`, `name`, `signature`, `brief`, `details`, `params`, and `return`.
#' @keywords internal
.parse_c_api <- function(header) {
  items <- list()
  section <- NA_character_
  i <- 1L
  while (i <= length(header)) {
    line <- header[[i]]
    if (grepl("^/\\* .* \\*/$", line)) {
      section <- sub("^/\\* (.*) \\*/$", "\\1", line)
      i <- i + 1L
      next
    }
    if (!startsWith(line, "/**")) {
      i <- i + 1L
      next
    }
    start <- i
    while (!grepl("\\*/\\s*$", header[[i]])) {
      i <- i + 1L
    }
    comment <- header[start:i]
    decl <- header[[i + 1L]]
    i <- i + 2L
    parsed <- .parse_c_comment(comment)
    if (grepl("^extern SEXP \\(\\*", decl)) {
      name <- sub("^extern SEXP \\(\\*([A-Za-z0-9_]+)\\).*$", "\\1", decl)
      args <- sub("^.*\\)\\((.*)\\);$", "\\1", decl)
      signature <- paste0("SEXP ", name, "(", args, ")")
    } else if (grepl("^void ", decl)) {
      name <- sub("^void ([A-Za-z0-9_]+)\\(.*$", "\\1", decl)
      signature <- sub(";$", "", decl)
    } else if (grepl("^#define ", decl)) {
      name <- sub("^#define\\s+(\\S+).*$", "\\1", decl)
      signature <- paste0(
        "#define ",
        name,
        " ",
        sub("^#define\\s+\\S+\\s+", "", decl)
      )
    } else {
      .stbl_abort(
        "Can't parse the declaration after the comment on line {start}.",
        c("use_stbl_c", "bad_declaration")
      )
    }
    items[[length(items) + 1L]] <- c(
      list(section = section, name = name, signature = signature),
      parsed
    )
  }
  items
}

#' Parse one doxygen-style comment
#'
#' @param comment (`character`) The lines of the comment, from `/**` to `*/`.
#' @returns (`list`) `brief`, `details` (one element per paragraph), `params`
#'   (a named character vector), and `return`.
#' @keywords internal
.parse_c_comment <- function(comment) {
  text <- sub("\\s*\\*/\\s*$", "", comment)
  text <- sub("^/\\*\\*\\s?", "", text)
  text <- sub("^\\s*\\*\\s?", "", text)
  text <- trimws(text)

  brief <- NULL
  return_text <- NULL
  params <- character()
  details <- character()
  current <- "details"
  current_param <- NULL

  append <- function(old, new) {
    if (is.null(old) || !nzchar(old)) new else paste(old, new)
  }
  for (line in text) {
    if (grepl("^@brief\\s", line)) {
      current <- "brief"
      brief <- sub("^@brief\\s+", "", line)
    } else if (grepl("^@param\\s", line)) {
      current <- "param"
      pieces <- regmatches(
        line,
        regexec("^@param\\s+(\\S+)\\s*(.*)$", line)
      )[[1]]
      current_param <- pieces[[2]]
      params[[current_param]] <- pieces[[3]]
    } else if (grepl("^@return\\s", line)) {
      current <- "return"
      return_text <- sub("^@return\\s+", "", line)
    } else if (!nzchar(line)) {
      if (current == "details" || current == "brief") {
        current <- "details"
        details <- c(details, "")
      }
    } else if (current == "brief") {
      brief <- append(brief, line)
    } else if (current == "param") {
      params[[current_param]] <- append(params[[current_param]], line)
    } else if (current == "return") {
      return_text <- append(return_text, line)
    } else {
      details <- if (
        length(details) == 0L || !nzchar(details[[length(details)]])
      ) {
        c(details, line)
      } else {
        c(details[-length(details)], append(details[[length(details)]], line))
      }
    }
  }
  list(
    brief = brief,
    details = details[nzchar(details)],
    params = params,
    return = return_text
  )
}
