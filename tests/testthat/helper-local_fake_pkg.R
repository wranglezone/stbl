local_fake_pkg <- function(
  linking_to = FALSE,
  env = parent.frame()
) {
  skip_on_cran()
  skip_if_not_installed("fs")
  skip_if_not_installed("desc")
  root <- withr::local_tempdir(.local_envir = env)
  lines <- c("Package: fakepkg", "Version: 0.0.1")
  if (linking_to) {
    lines <- c(lines, "LinkingTo: stbl")
  }
  writeLines(lines, file.path(root, "DESCRIPTION"))
  root
}
