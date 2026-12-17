# Lay text out vertically

`cjk_vertical()` stacks each string one character per line, as Chinese
and Japanese are written top to bottom, and swaps the punctuation that
turns sideways in vertical writing for its vertical form. The result is
ready for an axis label or annotation in a plot, or for
[`cat()`](https://rdrr.io/r/base/cat.html).

## Usage

``` r
cjk_vertical(x, combine = 2L, sep = "\n")
```

## Arguments

- x:

  A character vector. Anything else is coerced with
  [`as.character()`](https://rdrr.io/r/base/character.html). That
  coercion is R's, not this package's, so a numeric vector is measured
  as R chooses to write it, which moves with `options(scipen)` and
  `options(OutDec)`, and can therefore differ between sessions. Convert
  deliberately if you mean to measure numbers; these verbs are for text.
  A list is *not* coerced:
  [`as.character()`](https://rdrr.io/r/base/character.html) deparses one
  rather than coercing it, so the text measured would be the R code that
  builds the list. So a list, a data frame or a function is an error
  naming what to do instead.

- combine:

  Keep runs of this many ASCII letters and digits, or fewer, on one
  line. Defaults to `2`, so two-digit numbers read across; `0` stacks
  every character.

- sep:

  The line separator. Defaults to `"\n"`.

## Value

A character vector the same length as `x`. `NA` gives `NA`.

## Details

Brackets, the ideographic comma and full stop, colons, ellipses and
dashes are drawn rotated in vertical text, so stacking them unchanged
puts them on their side. Unicode encodes a vertical presentation form
for each of them, and these replace the horizontal ones: U+3001 becomes
U+FE11, U+300C becomes U+FE41, the fullwidth parenthesis U+FF08 becomes
U+FE35. The pairs are read from the forms' own compatibility
decompositions, so every mark Unicode provides a form for is covered and
none is guessed. The prolonged sound mark U+30FC, which vertical setting
turns upright and Unicode gives no form of its own, becomes U+FE31, a
vertical line.

Characters are user-perceived characters (grapheme clusters), so a base
and its combining marks or variation selector stay on one line. A run of
up to `combine` ASCII letters and digits also stays on one line, the
convention for short numbers in vertical text (*tate-chu-yoko*); longer
runs are stacked like everything else. Spaces are dropped.

## See also

[`cjk_wrap()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_wrap.md)
for horizontal lines.

## Examples

``` r
# "Tokyo, 12 March" written vertically
cat(cjk_vertical("\u6771\u4eac\u3001\u0031\u0032\u6708"), "\n")
#> 東
#> 京
#> ︑
#> 12
#> 月 

# brackets turn to their vertical forms
cjk_vertical("\u300c\u30b3\u30fc\u30d2\u30fc\u300d", sep = " ")
#> [1] "﹁ コ ︱ ヒ ︱ ﹂"

# as a plot label: vertical y-axis title without rotating the text
# ggplot2::labs(y = cjk_vertical("\u4eba\u53e3"))
```
