# Check that every R/stabilize_*.R file declares its target class(es) in a
# `# target class:` header, and that each declared class has a stabilize()
# method in R/stabilize.R which calls that file's stabilize_*() function. Fails
# with a non-zero exit code on any violation.

files <- list.files("R", pattern = "^stabilize_.*\\.R$", full.names = TRUE)

header_re <- "^# target class: (.+)$"

# Top-level `stabilize.<class> <- function` definitions, named by class
exprs <- Filter(
  function(e) {
    is.call(e) &&
      identical(e[[1]], as.name("<-")) &&
      startsWith(deparse(e[[2]])[[1]], "stabilize.")
  },
  as.list(parse("R/stabilize.R", keep.source = FALSE))
)
methods <- lapply(exprs, function(e) all.names(e[[3]][[3]]))
names(methods) <- vapply(
  exprs,
  function(e) sub("^stabilize\\.", "", as.character(e[[2]])),
  character(1)
)

errors <- character()
claimed <- character()

for (f in files) {
  header <- grep(header_re, readLines(f, warn = FALSE), value = TRUE)
  if (length(header) != 1L) {
    errors <- c(
      errors,
      sprintf("%s: missing or duplicated `# target class:` header", f)
    )
    next
  }
  classes <- sub(header_re, "\\1", header)
  classes <- trimws(strsplit(classes, ",", fixed = TRUE)[[1]])
  fn <- sub("\\.R$", "", basename(f))

  for (cls in setdiff(classes, "NA")) {
    if (cls %in% claimed) {
      errors <- c(
        errors,
        sprintf("%s: class %s is already claimed", f, sQuote(cls))
      )
    } else if (!cls %in% names(methods)) {
      errors <- c(
        errors,
        sprintf("%s: no stabilize.%s() method in R/stabilize.R", f, cls)
      )
    } else if (!fn %in% methods[[cls]]) {
      errors <- c(
        errors,
        sprintf("%s: stabilize.%s() does not call %s()", f, cls, fn)
      )
    }
    claimed <- c(claimed, cls)
  }
}

if (length(errors)) {
  message("stabilize() registry check failed:")
  for (e in errors) {
    message("- ", e)
  }
  quit(status = 1L, save = "no")
}

message("stabilize() registry check passed.")
