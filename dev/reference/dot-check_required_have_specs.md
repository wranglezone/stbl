# Check that required names without specs are compatible with `.extra_named`

A required name that has no spec can only be present if extra named
elements are allowed, so an explicit `FALSE` is an inconsistent call.

## Usage

``` r
.check_required_have_specs(
  required,
  spec_names,
  extra_named,
  extra_named_arg,
  call
)
```

## Arguments

- required:

  A canonical requirements list.

- spec_names:

  `(character)` Names that have a spec.

- extra_named:

  The extra-element control (`.extra_named` or `.extra_cols`).

- extra_named_arg:

  (`character(1)`) Name of the `extra_named` argument.

- call:

  `(environment)` The execution environment to mention as the source of
  error messages.

## Value

`NULL`, invisibly, if the check passes.
