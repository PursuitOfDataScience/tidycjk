# Attach a Korean particle in the form the word takes

`cjk_josa()` appends a Korean particle to each word, choosing between
its two forms by the word's final sound: U+C0AC U+ACFC ("apple") takes
the object particle U+B97C, and U+CC45 ("book") takes U+C744.

## Usage

``` r
cjk_josa(x, josa)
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

- josa:

  The particle, a single string: one form or both, separated by a slash.
  Supported, by their consonant and vowel forms: *eun*/*neun* (topic),
  *i*/*ga* (subject), *eul*/*reul* (object), *gwa*/*wa* (and), *a*/*ya*
  (vocative), *iyeo*/*yeo*, *ina*/*na*, *irang*/*rang*, *imyeo*/*myeo*,
  *iya*/*ya*, *ira*/*ra*, *iran*/*ran*, *ieyo*/*yeyo*, and *(eu)ro*,
  *(eu)roseo*, *(eu)rosseo* and *(eu)robuteo*.

## Value

A character vector the same length as `x`, each element `x` with the
particle attached. `NA` gives `NA`.

## Details

A particle has one form after a consonant and another after a vowel: the
topic marker is *eun* after a consonant and *neun* after a vowel, the
subject marker *i* and *ga*, the object marker *eul* and *reul*. Name
the particle by either form or both, as `"\uc744/\ub97c"` or simply
`"\ub97c"`; the right one is attached. For the *(eu)ro* family, a final
*l* counts as a vowel, so U+C11C U+C6B8 (Seoul) takes U+B85C and not
U+C73C U+B85C.

The final sound is read from:

- a Hangul syllable, by its final consonant;

- digits, by how the number is said in Sino-Korean: `"3"` ends on *sam*
  and `"10"` on *sip*, so both take the consonant form, while `"2"` ends
  on *i* and takes the vowel form. A round number ends on its unit, so
  `"10000"` is *man*;

- a Han character, by its Korean reading from Unihan, so U+570B (*guk*)
  takes the consonant form.

Trailing spaces, closing brackets and quotation marks are skipped over.
Anything else, Latin letters among them, has no reading the characters
can settle: an English word is said the way it is said, not the way it
is spelled. There the particle is written in both forms, consonant form
first and the other in brackets, which is how Korean software writes a
particle it cannot resolve: U+C744 followed by U+B97C in brackets, and
*(eu)ro* as U+C73C in brackets followed by U+B85C.

## See also

[`cjk_choseong()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_choseong.md),
[`cjk_jamo()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_jamo.md).

## Examples

``` r
# "apple", "book", "Seoul": object particle, and the (eu)ro particle
w <- c("\uc0ac\uacfc", "\ucc45", "\uc11c\uc6b8")
cjk_josa(w, "\uc744/\ub97c")
#> [1] "사과를" "책을"   "서울을"
cjk_josa(w, "\uc73c\ub85c")
#> [1] "사과로" "책으로" "서울로"

# numbers are read as they are said: sam, i, sip
cjk_josa(c("3", "2", "10"), "\uc774/\uac00")
#> [1] "3이"  "2가"  "10이"

# a Latin word cannot be read off its letters, so both forms are shown
cjk_josa("Excel", "\uc744/\ub97c")
#> [1] "Excel을(를)"
```
