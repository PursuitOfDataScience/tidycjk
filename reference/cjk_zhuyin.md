# Annotate Chinese with Bopomofo

`cjk_zhuyin()` writes the Mandarin reading of each Han character in
Zhuyin Fuhao (Bopomofo), the phonetic script taught in Taiwan, with its
tone marks. Everything that is not Han is left as it was.

## Usage

``` r
cjk_zhuyin(x)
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

The readings are ICU's pinyin, as in
[`cjk_romanize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_romanize.md),
converted to Bopomofo by ICU's `Latin-Bopomofo` transform, so the same
limits apply: each character is read alone, a character with two
readings gets its commoner one, and Japanese kanji are read as Chinese.
Syllables are separated by spaces. The first tone is unmarked, as Zhuyin
writes it; the neutral tone mark U+02D9 is put *before* the syllable,
where the Ministry of Education's standard places it, rather than after
it, where ICU does. Only Han runs are converted: `Latin-Bopomofo` would
otherwise turn Latin letters in the same string into Bopomofo too.

## See also

[`cjk_romanize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_romanize.md)
for pinyin.

## Examples

``` r
# U+4E2D U+6587, "Chinese", and U+7684, a neutral-tone particle
cjk_zhuyin(c("\u4e2d\u6587", "\u6211\u7684"))
#> [1] "ㄓㄨㄥ ㄨㄣˊ" "ㄨㄛˇ ˙ㄉㄜ" 

# Latin text in the same string is left alone
cjk_zhuyin("R \u8a9e\u8a00")
#> [1] "R ㄩˇ ㄧㄢˊ"
```
