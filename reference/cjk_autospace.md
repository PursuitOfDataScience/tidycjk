# Put spaces between CJK and Latin text

`cjk_autospace()` inserts a space wherever a Han or kana character
touches a Latin letter or a digit with nothing between them, so a
Chinese sentence with an English word in it reads as the house styles of
most Chinese publishers write it.

## Usage

``` r
cjk_autospace(x)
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

## Value

A character vector the same length as `x`. `NA` gives `NA`.

## Details

Chinese and Japanese typesetting puts a gap between an ideograph and an
adjacent Latin letter or digit; in plain text that gap is a space, and
text typed without it reads cramped and segments badly. The W3C's
`text-autospace` property in CSS Text Level 4 defines where the gap
goes, and this follows its classes:

- an *ideograph* is a kana letter or a letter or number with the Han
  script extension: Han, U+3005, U+3007, the prolonged sound mark;

- the other side is a letter that is neither an ideograph, nor East
  Asian Wide or Fullwidth, nor Hangul, or a decimal digit that is not
  fullwidth. Combining marks go with the character before them, so a
  variation selector stays on its ideograph and an accent on its letter.

A space goes between the two only where they are directly adjacent. A
character already between them, a space, a bracket or a quotation mark,
means no space is added, so running the function twice changes nothing.
Two departures from the letter of CSS: CJK punctuation is never treated
as an ideograph, because a fullwidth comma or full stop already carries
its own space; and halfwidth katakana counts as kana.

Hangul gets no space: Korean already writes spaces between words, and
what touches Hangul is usually a particle attached to a Latin word.
Symbols such as `%` and `$` are not letters, so `"50%"` keeps its
percent sign against the number while the number is spaced from the Han
before it.

## References

W3C, *CSS Text Module Level 4*, section 8.4,
<https://www.w3.org/TR/css-text-4/>.

## See also

[`cjk_squish()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_squish.md)
for collapsing whitespace.

## Examples

``` r
# "I use R and Python for data analysis, accuracy 95%"
cjk_autospace(paste0("\u6211\u7528R\u548cPython\u505a\u6570\u636e",
                     "\u5206\u6790\uff0c\u51c6\u786e\u7387\u4e3a95%"))
#> [1] "我用 R 和 Python 做数据分析，准确率为 95%"

# Japanese, and a string that already has its spaces
cjk_autospace("iPhone\u3092\u8cb7\u3063\u305f")
#> [1] "iPhone を買った"
cjk_autospace("\u4f7f\u7528 R \u8a9e\u8a00")
#> [1] "使用 R 語言"
```
