# Extract runs of CJK text

`cjk_extract()` returns, for each string, the runs of consecutive
characters that belong to the scripts asked for: every stretch of Han,
or of katakana, or of any CJK at all.

## Usage

``` r
cjk_extract(x, script = NULL)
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

- script:

  Which scripts to extract: `NULL` for all CJK, or one or more of the
  labels above.

## Value

A list the same length as `x`, each element a character vector of runs
in order. `NA` gives `NA_character_`; a string with no matching
characters gives `character(0)`.

## Details

Scripts are the labels of
[`cjk_blocks()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_blocks.md),
so the definition is the same one every other verb here uses: `"han"`,
`"hiragana"`, `"katakana"`, `"hangul"`, `"bopomofo"`, `"kanbun"`,
`"punctuation"` and `"fullwidth"`, plus `"kana"` as shorthand for the
two syllabaries. With `script = NULL` every CJK character counts,
punctuation and fullwidth forms included. Characters of any of the named
scripts join one run, so `script = c("han", "kana")` keeps a Japanese
word of kanji and okurigana together.

Pulling out the katakana runs of Japanese text is the classic way to
list its loanwords and foreign names. The prolonged sound mark U+30FC
and the middle dot U+30FB sit in the Katakana block, so a long vowel and
a two-part name stay in one run.

## See also

[`cjk_script()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_script.md)
for the dominant script,
[`cjk_char_counts()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_char_counts.md)
for single characters.

## Examples

``` r
x <- paste0("\u30b8\u30e7\u30f3\u30fb\u30b9\u30df\u30b9\u306f",
            "\u30b3\u30fc\u30d2\u30fc\u304c\u597d\u304d")
cjk_extract(x, "katakana")
#> [[1]]
#> [1] "ジョン・スミス" "コーヒー"      
#> 
cjk_extract(x, "han")
#> [[1]]
#> [1] "好"
#> 
cjk_extract("R \u3068 Python \u3067 NLP", NULL)
#> [[1]]
#> [1] "と" "で"
#> 
```
