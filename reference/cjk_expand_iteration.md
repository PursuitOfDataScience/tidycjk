# Write out iteration marks

`cjk_expand_iteration()` replaces the marks that repeat the character
before them with that character: U+6642 U+3005 ("sometimes") becomes
U+6642 U+6642, and U+3044 U+3059 U+309E becomes U+3044 U+3059 U+305A.

## Usage

``` r
cjk_expand_iteration(x)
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

Japanese writes a repeated character with a mark rather than twice. The
marks written out are U+3005 for kanji, with U+303B, its vertical-text
form; U+309D and U+309E for hiragana; and U+30FD and U+30FE for
katakana, the second of each kana pair repeating the character with a
voiced mark. Writing them out lets the two spellings of a word match: a
search for U+4EBA U+4EBA finds U+4EBA U+3005. The vertical kana repeat
marks U+3031 and U+3032, which repeat a whole word rather than one
character, are left as they are.

Two kanji marks in a row repeat the two characters before them, as
U+90E8 U+5206 U+3005 U+3005 ("part by part") is U+90E8 U+5206 U+90E8
U+5206. A kana mark after a voiced kana repeats it unvoiced, and the
voiced mark voices it again, which is how U+3059 U+309E reads as *suzu*.
A mark with nothing before it to repeat is left as it is.

## See also

[`cjk_normalize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_normalize.md)
for Unicode normalisation, which leaves these marks alone.

## Examples

``` r
# "people", "sometimes", "Isuzu", and a doubled mark
cjk_expand_iteration(c("\u4eba\u3005", "\u6642\u3005", "\u3044\u3059\u309e",
                       "\u90e8\u5206\u3005\u3005"))
#> [1] "人人"     "時時"     "いすず"   "部分部分"
```
