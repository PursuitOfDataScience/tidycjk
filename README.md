
<!-- README.md is generated from README.Rmd. Please edit that file -->

# tidycjk <img src="man/figures/logo.png" align="right" height="139" alt="tidycjk hex logo" />

<!-- badges: start -->

[![CRAN
status](https://www.r-pkg.org/badges/version/tidycjk)](https://CRAN.R-project.org/package=tidycjk)
[![CRAN
downloads](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fcranlogs.r-pkg.org%2Fdownloads%2Ftotal%2F1990-01-01%3A2030-01-01%2Ftidycjk&query=%24%5B0%5D.downloads&label=downloads&color=blue)](https://CRAN.R-project.org/package=tidycjk)
[![R-CMD-check](https://github.com/PursuitOfDataScience/tidycjk/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/PursuitOfDataScience/tidycjk/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
<!-- badges: end -->

**Chinese, Japanese and Korean text in R: measured in columns, split
into words, and kept in tibbles.**

<img src="man/figures/hero-width.svg" width="100%" alt="Padding by character count leaves a CJK column ragged; padding by display width aligns it." />

## 📦 Install

1.  `install.packages("tidycjk")`
2.  `library(tidycjk)`
3.  `cjk_width("中文")` prints `4`: two characters, four terminal
    columns.

## ✨ What you get

| Task | Verbs |
|----|----|
| Detect | `has_cjk()` · `cjk_script()` · `cjk_detect_language()` · `cjk_han_script()` · `cjk_ratio()` |
| Lay out | `cjk_width()` · `cjk_pad()` · `cjk_truncate()` · `cjk_wrap()` · `cjk_vertical()` |
| Segment | `cjk_segment()` · `cjk_tokens()` · `cjk_sentences()` · `cjk_ngrams()` · `cjk_extract()` |
| Clean | `cjk_squish()` · `cjk_autospace()` · `cjk_strip_punct()` · `cjk_strip_ruby()` · `cjk_normalize()` · `to_halfwidth()` |
| Romanise | `cjk_romanize()` (pinyin, Jyutping, Hepburn, Kunrei, Revised Romanization) · `cjk_zhuyin()` |
| Convert | `cjk_simplify()` · `to_shinjitai()` · `to_hangul()` · `to_hiragana()` · `cjk_jamo()` · `cjk_josa()` |
| Numbers, characters | `cjk_numerals()` · `cjk_parse_numerals()` · `cjk_han_info()` · `cjk_blocks()` |
| Summarise, sort | `cjk_summary()` · `cjk_char_counts()` · `cjk_sort()` |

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
| `sort()` on Han depends on `LC_COLLATE` | `cjk_sort(x, locale = "zh")` |
| A PDF broke Chinese lines apart | `cjk_squish()` joins them without stray spaces |
| A file in GBK, Big5 or Shift_JIS | name it when reading: `read.csv(f, fileEncoding = "GBK")` |

## 📚 Learn more

Five vignettes and a [visual
tour](https://pursuitofdatascience.github.io/tidycjk/articles/gallery.html).
For more than ICU gives:
[gibasa](https://CRAN.R-project.org/package=gibasa) (MeCab),
[udpipe](https://CRAN.R-project.org/package=udpipe),
[jiebaR](https://github.com/qinwf/jiebaR) and
[OpenCC](https://github.com/BYVoid/OpenCC).
