# use_stbl_c() errors outside of a package (#457)

    Code
      use_stbl_c(root, ask = FALSE)
    Condition <stbl-error-use_stbl_c-bad_package_root>
      Error in `use_stbl_c()`:
      ! `target_pkg_root` must be the root of an R package.
      x Can't find '<root>/DESCRIPTION'.

