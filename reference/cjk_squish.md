# Collapse whitespace the way CJK text needs

`cjk_squish()` trims whitespace from both ends of each string and
collapses every run inside it to a single space, like
`stringr::str_squish()`, except that a line break between two Chinese or
Japanese characters is removed rather than turned into a space.

## Usage

``` r
cjk_squish(x, breaks_only = TRUE)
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

- breaks_only:

  If `TRUE`, the default, only whitespace that contains a line break is
  removed between CJK characters. If `FALSE`, any whitespace between
  them is.

## Value

A character vector the same length as `x`. `NA` gives `NA`.

## Details

Text that has been broken into lines, by a PDF extractor, an e-mail
client or a person hard-wrapping a file, has to be joined again before
it is counted or segmented. Joining English lines needs a space; joining
Chinese or Japanese lines must not leave one, or every line break
becomes a false word boundary in the middle of a sentence. The W3C's
segment break transformation rules (CSS Text Level 3) say exactly when
to do which, and this follows them: a run of whitespace containing a
line break is removed when the characters on both sides are
space-discarding (Han, kana, CJK punctuation, fullwidth forms) or when
either is the zero-width space, and becomes one space otherwise. Korean
is not space-discarding, because Korean puts spaces between words, so a
line break between two Hangul syllables still becomes a space.

A run of spaces with no line break in it is collapsed to one space even
between CJK characters, as CSS collapses it: such a space was typed, not
introduced by line wrapping. Set `breaks_only = FALSE` to remove those
too, which is what text from a PDF that spaces out every character
needs.

The ideographic space U+3000 is left alone, inside the string and at its
ends. Japanese uses it on purpose, to indent a paragraph and between a
family name and a given name, and CSS does not collapse it either. Use
[`to_halfwidth()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_halfwidth.md)
first, which turns it into an ordinary space, if it should be squished
with the rest.

## References

W3C, *CSS Text Module Level 3*, Working Draft 29 April 2020, section
4.1.3 and appendix F,
<https://www.w3.org/TR/2020/WD-css-text-3-20200429/>.

## See also

[`cjk_autospace()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_autospace.md)
for the opposite problem, a missing space between CJK and Latin;
[`cjk_sentences()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_sentences.md),
which this usually precedes.

## Examples

``` r
# The W3C's own example: a Chinese paragraph hard-wrapped in the source
x <- paste0("\u9019\u500b\u6bb5\u843d\u662f\u90a3\u9ebc\u9577\uff0c\n",
            "\u5728\u4e00\u884c\u5beb\u4e0d\u884c\u3002\u6700\u597d\n",
            "\u7528\u4e09\u884c\u5beb\u3002")
cjk_squish(x)
#> [1] "這個段落是那麼長，在一行寫不行。最好用三行寫。"

# English and Korean lines are joined with a space
cjk_squish(c("broken\n  line", "\uc548\ub155\n\ud558\uc138\uc694"))
#> [1] "broken line" "안녕 하세요"

# spaced-out text from a PDF
cjk_squish("\u4e2d \u6587 \u6587 \u672c", breaks_only = FALSE)
#> [1] "中文文本"
```
