# Test package message classes

When you use
[`pkg_inform()`](https://stbl.wrangle.zone/dev/reference/pkg_inform.md)
to signal messages, you can use this function to test that those
messages are generated as expected.

## Usage

``` r
expect_pkg_message_classes(object, package, ...)
```

## Arguments

- object:

  An expression that is expected to throw a message.

- package:

  (`character(1)`) The name of the package to use in classes.

- ...:

  `(character)` Components of the class name, from least-specific to
  most.

## Value

The message condition invisibly. Assignments made inside `object` (e.g.
`result <- fn_that_informs()`) are visible to the caller after this
function returns.

## Details

Only the first message signaled by `object` is checked, and it is
muffled. To check several messages in order, chain the expectations with
`|>`: each expectation checks and muffles one message, and passes the
remaining messages on to the next.

## Examples

``` r
expect_pkg_message_classes(
  pkg_inform("stbl", "This is a test message", "test_subclass"),
  "stbl",
  "test_subclass"
)
try(
  expect_pkg_message_classes(
    pkg_inform("stbl", "This is a test message", "test_subclass"),
    "stbl",
    "different_subclass"
  )
)
#> Error : Expected `captured` to have class "stbl-message-different_subclass"/"stbl-message"/"stbl-condition"/"rlang_message"/"message"/"condition".
#> Actual class: "stbl-message-test_subclass"/"stbl-message"/"stbl-condition"/"rlang_message"/"message"/"condition".

# Check several messages, in order, by chaining the expectations.
{
  pkg_inform("stbl", "First message", "first_subclass")
  pkg_inform("stbl", "Second message", "second_subclass")
} |>
  expect_pkg_message_classes("stbl", "first_subclass") |>
  expect_pkg_message_classes("stbl", "second_subclass")
```
