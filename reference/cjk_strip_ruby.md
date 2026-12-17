# Remove or extract ruby annotations

`cjk_strip_ruby()` removes the reading aids (ruby, *furigana*) that
Japanese text marks up over its kanji, keeping either the text or the
readings. It understands the notation of Aozora Bunko, the largest
corpus of Japanese public-domain literature, and HTML `<ruby>` markup.

## Usage

``` r
cjk_strip_ruby(x, keep = c("base", "ruby"), notes = TRUE)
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

- keep:

  `"base"`, the default, keeps the annotated text and drops the
  readings; `"ruby"` puts each reading in place of the text it
  annotates.

- notes:

  Also remove Aozora's bracketed editorial notes. Defaults to `TRUE`.

## Value

A character vector the same length as `x`. `NA` gives `NA`.

## Details

Aozora Bunko writes ruby in double angle brackets after the text it
annotates. Without a marker, the annotated text is the run of characters
of one kind just before the brackets: kanji (with U+3005, U+3006,
U+3007, U+30F6 and U+4EDD, which Aozora counts as kanji), hiragana,
katakana or Latin letters. A vertical bar, U+FF5C or `|`, marks where
the annotated text begins when it mixes kinds. These are the rules of
Aozora Bunko's annotation manual. Its editorial notes, in fullwidth
square brackets opening with U+FF03, are removed too when
`notes = TRUE`, the default; the U+203B placeholder Aozora writes for a
character outside JIS is kept where it stands.

HTML ruby is `<ruby>base<rt>reading</rt></ruby>`, optionally with `<rb>`
and `<rp>` elements, and is handled the same way.

Do not run this on Chinese: Chinese uses the same double angle brackets,
U+300A and U+300B, as quotation marks around titles, and they would be
taken for ruby.

## References

Aozora Bunko, *Annotation manual*,
<https://www.aozora.gr.jp/annotation/>.

## See also

[`cjk_squish()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_squish.md),
the usual next step for text from a corpus.

## Examples

``` r
# Aozora notation: one kind of character, and a mixed run with a bar
x <- paste0("\u9752\u7a7a\u6587\u5eab\u300a\u3042\u304a\u305e\u3089",
            "\u3076\u3093\u3053\u300b")
cjk_strip_ruby(x)
#> [1] "青空文庫"
cjk_strip_ruby(x, keep = "ruby")
#> [1] "あおぞらぶんこ"
bar <- paste0("\u9727\u306e\uff5c\u30ed\u30f3\u30c9\u30f3\u8b66\u8996",
              "\u5e81\u300a\u30b9\u30b3\u30c3\u30c8\u30e9\u30f3\u30c9",
              "\u30e4\u30fc\u30c9\u300b")
cjk_strip_ruby(bar)
#> [1] "霧のロンドン警視庁"

# HTML
cjk_strip_ruby("<ruby>\u6f22\u5b57<rt>\u304b\u3093\u3058</rt></ruby>",
               keep = "ruby")
#> [1] "かんじ"
```
