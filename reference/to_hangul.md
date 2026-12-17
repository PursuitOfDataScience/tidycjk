# Read Hanja as Hangul

`to_hangul()` replaces each Han character with its Korean reading in
Hangul: U+5927 U+97D3 U+6C11 U+570B becomes *Daehanminguk*. Hangul,
Latin text and everything else is left as it was.

## Usage

``` r
to_hangul(x, initial_law = TRUE)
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

- initial_law:

  Apply the initial sound law and the *ryeol*, *ryul* rule? Defaults to
  `TRUE`, the South Korean standard.

## Value

A character vector the same length as `x`. `NA` gives `NA`.

## Details

Korean writes Sino-Korean words in Hangul, and older text, newspapers
and personal records write some of them in Hanja. The reading of each
character is Unihan's `kHangul`. Where it lists several, the one on the
Korean list of basic Hanja for education is used, being the reading in
the character's own right, and then the Hangul Orthography's rules for
Sino-Korean syllables are applied:

- the initial sound law (articles 10 to 12): at the start of a word,
  initial *r* becomes *n*, and *n* or *r* before *i* or *y* drops, so
  U+674E is *I* and U+52DE U+52D5 is *nodong*. A run of Han characters
  is treated as one word;

- after a vowel or *n*, *ryeol* and *ryul* are written *yeol* and *yul*
  (article 11), as in U+6BD4 U+7387, *biyul*;

- U+4E0D is *bu* before a syllable beginning with *d* or *j* and *bul*
  elsewhere.

Set `initial_law = FALSE` to keep the readings in their own right, as
North Korean orthography does (U+674E is then *Ri*); the U+4E0D rule
still applies.

A character with more than one reading in different senses gets one:
U+6A02 is *rak* ("pleasure") and also *ak* ("music"), and U+91D1 is
*geum* ("gold") and also *Gim*, the surname. A run of Han inside a
longer word is read as though the word began there, which is wrong for
the second half of a compound. A character Unihan gives no Korean
reading is left as it was.

## See also

[`cjk_romanize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_romanize.md)
to romanise the result,
[`cjk_han_info()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_han_info.md),
whose `korean` column lists every reading.

## Examples

``` r
# "Republic of Korea", "labour", "ratio"
to_hangul(c("\u5927\u97d3\u6c11\u570b", "\u52de\u52d5", "\u6bd4\u7387"))
#> [1] "대한민국" "노동"     "비율"    

# the initial sound law, on and off: the surname U+674E
to_hangul("\u674e")
#> [1] "이"
to_hangul("\u674e", initial_law = FALSE)
#> [1] "리"

# mixed script is fine
to_hangul("\u97d3\u570b\uc758 \u9996\u90fd")
#> [1] "한국의 수도"
```
