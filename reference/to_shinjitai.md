# Convert between old and new Japanese character forms

`to_shinjitai()` replaces the old (kyujitai) forms of kanji with the new
(shinjitai) forms Japan standardised in 1949; `to_kyujitai()` goes the
other way. Kana, Latin text and every other character are untouched.

## Usage

``` r
to_shinjitai(x)

to_kyujitai(x)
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

Japan simplified several hundred kanji after the war, separately from
and differently to the simplification in mainland China: U+570B became
U+56FD in both, but U+5EE3 became U+5E83 in Japan and U+5E7F in China.
Old texts, many personal names and some shop signs keep the old forms,
so a search for the modern spelling misses them until they are folded.

The pairs are Unihan's `kJapaneseNewVariant` and `kJapaneseOldVariant`,
new in Unicode 18.0: 364 old characters with a new form and 362 new
characters with an old one. They are one-to-one with a single exception.
U+5F01 replaced three different old characters, U+74E3, U+8FA8 and
U+8FAF, each with its own meaning, so `to_kyujitai()` cannot choose
between them and leaves U+5F01 as it is. `to_shinjitai()` folds all
three.

This is a character map, not a spelling reform. It changes the shape of
a character and nothing else: it does not restore historical kana usage,
and it does not touch the many old forms outside Unihan's list.

A few old forms are CJK compatibility ideographs: the old form of U+8457
is U+FA5F. Unicode normalisation folds every compatibility ideograph
back to its unified form, so
[`cjk_normalize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_normalize.md)
and
[`cjk_wrap()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_wrap.md)
undo that part of `to_kyujitai()`.

## See also

[`cjk_simplify()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_simplify.md)
for the Chinese simplification, which is a different reform;
[`cjk_han_info()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_han_info.md),
whose `japanese_new` and `japanese_old` columns hold the same pairs.

## Examples

``` r
# "old character forms", written in old forms, then folded
to_shinjitai("\u820a\u5b57\u9ad4")
#> [1] "旧字体"

# and back
to_kyujitai("\u65e7\u5b57\u4f53")
#> [1] "舊字體"

# the Japanese and Chinese simplifications differ: U+5EE3 "wide"
c(japanese = to_shinjitai("\u5ee3"), chinese = cjk_simplify("\u5ee3"))
#> japanese  chinese 
#>     "広"     "广" 
```
