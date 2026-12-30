# Parse the doxygen-style comments of `stbl.h`

Each documented item is a `/** ... */` comment followed by either a
routine declaration (`extern SEXP (*name)(SEXP x);` or
`void name(void);`) or a `#define`. A comment on its own line like
`/* chr -> * */` starts a new section. The recognized tags are `@brief`,
`@param`, and `@return`; other text before the first tag is the details.

## Usage

``` r
.parse_c_api(header)
```

## Arguments

- header:

  (`character`) The lines of the header.

## Value

(`list`) One element per documented item, each a list with `section`,
`name`, `signature`, `brief`, `details`, `params`, and `return`.
