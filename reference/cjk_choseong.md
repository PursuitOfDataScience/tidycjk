# Initial consonants of Hangul syllables

`cjk_choseong()` replaces each Hangul syllable with its initial
consonant, so U+B300 U+D55C U+BBFC U+AD6D (*Daehanminguk*) becomes the
four letters U+3137 U+314E U+3141 U+3131. It is the key Korean search
boxes match on, where typing the initials of a word finds it.

## Usage

``` r
cjk_choseong(x)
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

The initials are returned as Hangul Compatibility Jamo (U+3131 to
U+314E), the letters a Korean keyboard produces, rather than as the
conjoining jamo
[`cjk_jamo()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_jamo.md)
uses, which would recombine with whatever follows them. Everything that
is not a precomposed Hangul syllable, spaces included, is left as it
was, so the result lines up with the input character for character. A
syllable's initial is found by arithmetic on its code point, so all
11,172 modern syllables are covered and none is looked up.

Text in decomposed jamo has to be composed first, with
[`cjk_compose_jamo()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_jamo.md).

## See also

[`cjk_jamo()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_jamo.md)
for the full decomposition.

## Examples

``` r
# "Republic of Korea", and a search term matched on initials
cjk_choseong("\ub300\ud55c\ubbfc\uad6d")
#> [1] "ㄷㅎㅁㄱ"
words <- c("\ub77c\uba74", "\ub0c9\uba74", "\ub9cc\ub450")
words[cjk_choseong(words) == "\u3139\u3141"]
#> [1] "라면"

# everything else is kept, so spaces still separate the words
cjk_choseong("\ub744\uc5b4 \uc4f0\uae30 OK")
#> [1] "ㄸㅇ ㅆㄱ OK"
```
