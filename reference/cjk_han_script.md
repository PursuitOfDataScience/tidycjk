# Is Chinese text written in simplified or traditional characters?

`cjk_han_script()` reports, for each string, whether its Han characters
are simplified, traditional, compatible with both, or a mixture.

## Usage

``` r
cjk_han_script(x)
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

A character vector the same length as `x`: `"simplified"`,
`"traditional"`, `"both"`, `"mixed"` or `NA`.

## Details

A character settles the question only if it belongs to one standard and
not the other. U+4EEC, the plural suffix, is simplified only:
traditional text writes U+5011. Most characters, U+4E2D among them, are
written the same way in both and settle nothing. The answer for a string
is:

- `"simplified"`: at least one simplified-only character and no
  traditional-only one.

- `"traditional"`: the reverse.

- `"both"`: Han characters, but none specific to either standard, so the
  text is valid as either.

- `"mixed"`: characters specific to each standard at once, as in text
  that has been converted carelessly or quotes the other standard.

- `NA`: no Han characters at all, and `NA` input.

Which characters are specific to a standard comes from the
`kSimplifiedVariant` and `kTraditionalVariant` fields of Unihan 18.0.0,
by the rules in section 3.7.1 of UAX \#38: a character with a simplified
variant and no traditional one is used in traditional text only, and the
reverse holds for simplified. A character listed among its own variants,
such as U+540E, is used in both. That is the same test the Python
package hanzidentifier applies with CC-CEDICT, made here against a
versioned Unicode source.

## What it cannot see

The test is by character, so it is blind to vocabulary: text in
traditional characters that uses mainland words is still
`"traditional"`. Japanese text is judged by the same two standards,
which do not describe it. Japanese shinjitai such as U+5E83 have no
simplified or traditional variant in Unihan and so count as compatible
with both, while a kanji that happens to be a traditional form, such as
U+570B in a personal name, makes a Japanese string look traditional. Use
[`cjk_detect_language()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_detect_language.md)
first if the corpus is not known to be Chinese.

## See also

[`cjk_simplify()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_simplify.md)
and
[`cjk_traditionalize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_simplify.md)
to convert,
[`cjk_han_info()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_han_info.md)
for the variants of one character.

## Examples

``` r
# "we", simplified then traditional; "Chinese writing", the same in
# both; a string mixing the two standards; and no Han at all
cjk_han_script(c("\u6211\u4eec", "\u6211\u5011", "\u4e2d\u6587",
                 "\u4eec\u5011", "abc"))
#> [1] "simplified"  "traditional" "both"        "mixed"       NA           

# conversion moves a string from one answer to the other
cjk_han_script(cjk_traditionalize("\u6211\u4eec"))
#> [1] "traditional"
```
