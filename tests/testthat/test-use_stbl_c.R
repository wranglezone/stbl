test_that("use_stbl_c() copies the API and updates LinkingTo (#457)", {
  root <- local_fake_pkg()
  expect_pkg_message_classes(
    result <- use_stbl_c(root, ask = FALSE),
    "stbl",
    "use_stbl_c",
    "wrote"
  )
  expect_true(file.exists(file.path(root, "src", "stbl.h")))
  expect_true(file.exists(file.path(root, "src", "stbl.c")))
  expect_identical(
    readLines(file.path(root, "src", "stbl.h")),
    readLines(system.file("include", "stbl.h", package = "stbl"))
  )
  deps <- desc::desc(file.path(root, "DESCRIPTION"))$get_deps()
  expect_true(any(deps$package == "stbl" & deps$type == "LinkingTo"))
  expect_length(result, 3)
})

test_that("use_stbl_c() creates src when it doesn't exist (#457)", {
  root <- local_fake_pkg()
  expect_false(dir.exists(file.path(root, "src")))
  suppressMessages(use_stbl_c(root, ask = FALSE))
  expect_true(dir.exists(file.path(root, "src")))
})

test_that("use_stbl_c() keeps other DESCRIPTION fields (#457)", {
  root <- local_fake_pkg()
  suppressMessages(use_stbl_c(root, ask = FALSE))
  pkg_desc <- desc::desc(file.path(root, "DESCRIPTION"))
  expect_identical(pkg_desc$get_field("Package"), "fakepkg")
  expect_identical(pkg_desc$get_field("Version"), "0.0.1")
  expect_identical(pkg_desc$get_field("LinkingTo"), "stbl")
})

test_that("use_stbl_c() does nothing when everything is current (#457)", {
  root <- local_fake_pkg()
  suppressMessages(use_stbl_c(root, ask = FALSE))
  expect_pkg_message_classes(
    result <- use_stbl_c(root, ask = FALSE),
    "stbl",
    "use_stbl_c",
    "current"
  )
  expect_identical(result, character())
})

test_that("use_stbl_c() doesn't duplicate an existing LinkingTo (#457)", {
  root <- local_fake_pkg(linking_to = TRUE)
  result <- suppressMessages(use_stbl_c(root, ask = FALSE))
  expect_false(any(grepl("DESCRIPTION", result)))
  expect_identical(
    desc::desc(file.path(root, "DESCRIPTION"))$get_field("LinkingTo"),
    "stbl"
  )
})

test_that("use_stbl_c() updates changed files (#457)", {
  root <- local_fake_pkg(linking_to = TRUE)
  suppressMessages(use_stbl_c(root, ask = FALSE))
  header <- file.path(root, "src", "stbl.h")
  writeLines("// old", header)
  result <- suppressMessages(use_stbl_c(root, ask = FALSE))
  expect_length(result, 1)
  expect_identical(
    readLines(header),
    readLines(system.file("include", "stbl.h", package = "stbl"))
  )
})

test_that("use_stbl_c() errors outside of a package (#457)", {
  skip_on_cran()
  skip_if_not_installed("fs")
  skip_if_not_installed("desc")
  root <- withr::local_tempdir()
  expect_pkg_error_snapshot(
    use_stbl_c(root, ask = FALSE),
    "stbl",
    "use_stbl_c",
    "bad_package_root",
    transform = \(x) gsub("'[^']*DESCRIPTION'", "'<root>/DESCRIPTION'", x)
  )
})

test_that("use_stbl_c() writes nothing if the user declines (#457)", {
  root <- local_fake_pkg()
  local_mocked_bindings(.confirm_changes = \(...) FALSE)
  expect_pkg_error_classes(
    use_stbl_c(root, ask = TRUE),
    "stbl",
    "use_stbl_c",
    "canceled"
  )
  expect_false(dir.exists(file.path(root, "src")))
  expect_false(
    desc::desc(file.path(root, "DESCRIPTION"))$has_fields("LinkingTo")
  )
})

test_that("use_stbl_c() writes files if the user agrees (#457)", {
  root <- local_fake_pkg()
  local_mocked_bindings(.confirm_changes = \(...) TRUE)
  suppressMessages(use_stbl_c(root, ask = TRUE))
  expect_true(file.exists(file.path(root, "src", "stbl.h")))
})

test_that(".confirm_changes() asks the user (#457)", {
  local_mocked_bindings(menu = \(...) 1L, .package = "utils")
  expect_true(suppressMessages(.confirm_changes("src/stbl.h", TRUE)))
  local_mocked_bindings(menu = \(...) 2L, .package = "utils")
  expect_false(suppressMessages(.confirm_changes("src/stbl.h", FALSE)))
})

test_that(".confirm_changes() signals classed messages (#457)", {
  local_mocked_bindings(menu = \(...) 1L, .package = "utils")
  expect_pkg_message_classes(
    .confirm_changes("src/stbl.h", FALSE),
    "stbl",
    "use_stbl_c",
    "confirm"
  )
  # Each expectation captures and mutes the first message it sees, so chaining
  # them checks the messages in order.
  .confirm_changes("src/stbl.h", TRUE) |>
    expect_pkg_message_classes("stbl", "use_stbl_c", "confirm") |>
    expect_pkg_message_classes("stbl", "use_stbl_c", "confirm_linking")
})

# Documentation ----------------------------------------------------------------

test_that("the C API documentation covers every routine in stbl.h (#457)", {
  skip_if_not_installed("fs")
  header <- readLines(file.path(.c_api_dir(), "stbl.h"))
  declared <- sub(
    "^extern SEXP \\(\\*(\\w+)\\).*$",
    "\\1",
    grep("^extern SEXP", header, value = TRUE)
  )
  items <- .parse_c_api(header)
  documented <- vapply(items, \(x) x$name, character(1))

  expect_setequal(
    c(declared, "stbl_init_api"),
    documented[!startsWith(documented, "STBL_")]
  )

  # The definitions in stbl.c must match too.
  source_lines <- readLines(file.path(.c_api_dir(), "stbl.c"))
  defined <- sub(
    "^SEXP \\(\\*(\\w+)\\).*$",
    "\\1",
    grep("^SEXP \\(\\*", source_lines, value = TRUE)
  )
  expect_setequal(declared, defined)
})

test_that("every documented routine has a description and its parameters (#457)", {
  skip_if_not_installed("fs")
  items <- .parse_c_api(readLines(file.path(.c_api_dir(), "stbl.h")))
  for (item in items) {
    expect_true(
      !is.null(item$brief) || length(item$details) > 0,
      label = paste(item$name, "has a description")
    )
    if (startsWith(item$name, "stbl_") && item$name != "stbl_init_api") {
      expect_false(
        is.null(item$return),
        label = paste(item$name, "has @return")
      )
      args <- strsplit(
        sub("^.*\\((.*)\\)$", "\\1", item$signature),
        ",\\s*"
      )[[1]]
      arg_names <- sub("^SEXP ", "", args)
      expect_identical(
        names(item$params),
        arg_names,
        label = paste(item$name, "documents its arguments")
      )
    }
  }
})

test_that(".c_api_docs() builds a roxygen section (#457)", {
  skip_if_not_installed("fs")
  docs <- .c_api_docs()
  expect_identical(docs[[1]], "@section C API reference:")
  expect_true(any(grepl("stbl_chr_to_int", docs, fixed = TRUE)))
  # `@` outside of code would start a roxygen2 tag.
  expect_false(any(grepl("^@", docs[-1])))
})

test_that(".parse_c_api() reads routines, constants, and sections (#457)", {
  header <- c(
    "/* group */",
    "",
    "/**",
    " * @brief Do a thing",
    " * with two lines.",
    " *",
    " * Extra details",
    " * on two lines.",
    " *",
    " * @param x The input.",
    " * @param y The other",
    " *   input.",
    " * @return Something.",
    " */",
    "extern SEXP (*stbl_thing)(SEXP x, SEXP y);",
    "",
    "/** A constant. */",
    "#define STBL_CONST 1"
  )
  expect_identical(
    .parse_c_api(header),
    list(
      list(
        section = "group",
        name = "stbl_thing",
        signature = "SEXP stbl_thing(SEXP x, SEXP y)",
        brief = "Do a thing with two lines.",
        details = "Extra details on two lines.",
        params = c(x = "The input.", y = "The other input."),
        return = "Something."
      ),
      list(
        section = "group",
        name = "STBL_CONST",
        signature = "#define STBL_CONST 1",
        brief = NULL,
        details = "A constant.",
        params = character(),
        return = NULL
      )
    )
  )
})

test_that(".parse_c_api() errors for an unrecognized declaration (#457)", {
  expect_pkg_error_classes(
    .parse_c_api(c("/** Doc. */", "int nope;")),
    "stbl",
    "use_stbl_c",
    "bad_declaration"
  )
})

test_that(".escape_roxygen() escapes outside of code only (#457)", {
  expect_identical(.escape_roxygen("a `@y` @x"), "a `@y` @@x")
  expect_identical(.escape_roxygen("`a@`"), "`a@`")
})
