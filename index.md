# tidycjk

**Chinese, Japanese and Korean text in R: measured in columns, split
into words, and kept in tibbles.**

![Padding by character count leaves a CJK column ragged; padding by
display width aligns it.](reference/figures/hero-width.svg)

## 📦 Install

1.  `install.packages("tidycjk")`
2.  [`library(tidycjk)`](https://pursuitofdatascience.github.io/tidycjk/)
3.  `cjk_width("中文")` prints `4`: two characters, four terminal
    columns.

## ✨ What you get

| Task | Verbs |
|----|----|
| Detect | [`has_cjk()`](https://pursuitofdatascience.github.io/tidycjk/reference/has_cjk.md) · [`cjk_script()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_script.md) · [`cjk_detect_language()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_detect_language.md) · [`cjk_han_script()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_han_script.md) · [`cjk_ratio()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_ratio.md) |
| Lay out | [`cjk_width()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_width.md) · [`cjk_pad()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_pad.md) · [`cjk_truncate()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_truncate.md) · [`cjk_wrap()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_wrap.md) · [`cjk_vertical()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_vertical.md) |
| Segment | [`cjk_segment()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_segment.md) · [`cjk_tokens()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_tokens.md) · [`cjk_sentences()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_sentences.md) · [`cjk_ngrams()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_ngrams.md) · [`cjk_extract()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_extract.md) |
| Clean | [`cjk_squish()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_squish.md) · [`cjk_autospace()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_autospace.md) · [`cjk_strip_punct()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_strip_punct.md) · [`cjk_strip_ruby()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_strip_ruby.md) · [`cjk_normalize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_normalize.md) · [`to_halfwidth()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_halfwidth.md) |
| Romanise | [`cjk_romanize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_romanize.md) (pinyin, Jyutping, Hepburn, Kunrei, Revised Romanization) · [`cjk_zhuyin()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_zhuyin.md) |
| Convert | [`cjk_simplify()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_simplify.md) · [`to_shinjitai()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_shinjitai.md) · [`to_hangul()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_hangul.md) · [`to_hiragana()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_hiragana.md) · [`cjk_jamo()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_jamo.md) · [`cjk_josa()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_josa.md) |
| Numbers, characters | [`cjk_numerals()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_numerals.md) · [`cjk_parse_numerals()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_parse_numerals.md) · [`cjk_han_info()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_han_info.md) · [`cjk_blocks()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_blocks.md) |
| Summarise, sort | [`cjk_summary()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_summary.md) · [`cjk_char_counts()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_char_counts.md) · [`cjk_sort()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_sort.md) |

Every verb is vectorised and keeps `NA`; the three that take
`(data, column)` return a tibble for a dplyr pipeline.

## 🔍 Examples

``` r

cjk_detect_language(c("こんにちは", "안녕하세요", "東京都"))
#> [1] "japanese" "korean"   NA
cjk_segment("我今天很開心", engine = "icu")
#> [[1]]
#> [1] "我"   "今天" "很"   "開心"
cjk_romanize(c("とうきょう", "종로"), japanese = "hepburn", korean = "rr")
#> [1] "tōkyō"  "jongno"
cjk_numerals(12345, "ja")
#> [1] "一万二千三百四十五"
```

`東京都` is Tokyo: Japanese written only in Han characters, which no
script test can tell from Chinese, so the answer is `NA` rather than a
guess.

## 💡 Good to know

| When | Do |
|----|----|
| Han-only text has no detectable language | pass `han_only = "chinese"` if you know the corpus |
| `engine` has no default | `"icu"` for words, `"character"` for characters |
| Kanji need Japanese readings | romanise kana with `japanese = "hepburn"`; use gibasa for kanji |
| [`sort()`](https://rdrr.io/r/base/sort.html) on Han depends on `LC_COLLATE` | `cjk_sort(x, locale = "zh")` |
| A PDF broke Chinese lines apart | [`cjk_squish()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_squish.md) joins them without stray spaces |
| A file in GBK, Big5 or Shift_JIS | name it when reading: `read.csv(f, fileEncoding = "GBK")` |

## 📚 Learn more

Five vignettes and a [visual
tour](https://pursuitofdatascience.github.io/tidycjk/articles/gallery.html).
For more than ICU gives:
[gibasa](https://CRAN.R-project.org/package=gibasa) (MeCab),
[udpipe](https://CRAN.R-project.org/package=udpipe),
[jiebaR](https://github.com/qinwf/jiebaR) and
[OpenCC](https://github.com/BYVoid/OpenCC).
