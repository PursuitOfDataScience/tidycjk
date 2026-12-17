# A visual tour

``` r

library(tidycjk)
```

Every image below is generated, and the scripts sit beside them in
`data-raw/`: `make-figures.R` for the panels, and `make-hero.R` with
`merge-hero.py` for the animation at the top. All of them call the
package to lay themselves out (the terminal grids are positioned by
[`cjk_width()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_width.md)),
so a figure cannot drift from what the functions actually return.

## Width is not character count

![Padding by character count leaves a CJK column ragged; padding by
display width aligns it.](../reference/figures/hero-width.svg)

[`nchar()`](https://rdrr.io/r/base/nchar.html) counts characters. A
terminal counts columns, and a CJK character takes two of them. That
single mismatch is why CJK tables print ragged.

``` r

labels <- c("中文", "abcd", "日本語")

nchar(labels)
#> [1] 2 4 3
cjk_width(labels)
#> [1] 4 4 6

cat(paste0("|", cjk_pad(labels, 8), "|"), sep = "\n")
#> |中文    |
#> |abcd    |
#> |日本語  |
```

Truncation follows the same rule: a cut at eight columns, not eight
characters.

``` r

cjk_truncate("我今天很開心", 8)
#> [1] "我今..."
```

## Which script, which language

![cjk_script and cjk_detect_language over five sample
strings.](../reference/figures/fig-scripts.png)

``` r

txt <- c("我今天很開心", "こんにちは", "안녕하세요", "東京都", "no CJK here")

cjk_script(txt)
#> [1] "han"      "hiragana" "hangul"   "han"      NA
cjk_detect_language(txt)
#> [1] NA         "japanese" "korean"   NA         NA
```

Rows one, four and five come back `NA`. Row five is uninteresting: it
has no CJK in it at all. Rows one and four are the point: both are
written entirely in Han characters, and nothing in the script separates
Japanese from Chinese there. A library that answers `"chinese"` is
guessing, and it will be wrong on Japanese input in a way you cannot
detect downstream. Opt in if you want it:

``` r

cjk_detect_language(txt, han_only = "chinese")
#> [1] "chinese"  "japanese" "korean"   "chinese"  NA
```

## How much of it is CJK

![cjk_ratio over four sample strings, shown as filled
bars.](../reference/figures/fig-ratio.png)

``` r

cjk_ratio(c("我今天很開心", "hello 中文 world", "東京都 2024", "no CJK here"))
#> [1] 1.0000000 0.1428571 0.3750000 0.0000000
```

The denominator is every code point, spaces and Latin punctuation
included. At the column level:

``` r

posts <- data.frame(id = 1:5, text = txt)

cjk_summary(posts, text)
#> # A tibble: 1 × 4
#>   n_docs n_with_cjk prop_with_cjk mean_ratio
#>    <int>      <int>         <dbl>      <dbl>
#> 1      5          4           0.8        0.8
cjk_char_counts(posts, text)
#> # A tibble: 19 × 5
#>    char  codepoint script   block                      n
#>    <chr>     <int> <chr>    <chr>                  <int>
#>  1 我        25105 han      CJK Unified Ideographs     1
#>  2 今        20170 han      CJK Unified Ideographs     1
#>  3 天        22825 han      CJK Unified Ideographs     1
#>  4 很        24456 han      CJK Unified Ideographs     1
#>  5 開        38283 han      CJK Unified Ideographs     1
#>  6 心        24515 han      CJK Unified Ideographs     1
#>  7 こ        12371 hiragana Hiragana                   1
#>  8 ん        12435 hiragana Hiragana                   1
#>  9 に        12395 hiragana Hiragana                   1
#> 10 ち        12385 hiragana Hiragana                   1
#> 11 は        12399 hiragana Hiragana                   1
#> 12 안        50504 hangul   Hangul Syllables           1
#> 13 녕        45397 hangul   Hangul Syllables           1
#> 14 하        54616 hangul   Hangul Syllables           1
#> 15 세        49464 hangul   Hangul Syllables           1
#> 16 요        50836 hangul   Hangul Syllables           1
#> 17 東        26481 han      CJK Unified Ideographs     1
#> 18 京        20140 han      CJK Unified Ideographs     1
#> 19 都        37117 han      CJK Unified Ideographs     1
```

## Segmentation

![One sentence under both engines: four word tokens with icu, six
character tokens with character.](../reference/figures/fig-tokens.png)

`"icu"` is a real word segmenter, built on ICU’s dictionary-based break
iterators, which ship inside stringi:

``` r

cjk_segment("我今天很開心", engine = "icu")
#> [[1]]
#> [1] "我"   "今天" "很"   "開心"
cjk_segment("今日は良い天気ですね", engine = "icu", locale = "ja")
#> [[1]]
#> [1] "今日" "は"   "良い" "天気" "です" "ね"
```

`"character"` is the dictionary-free baseline, and the contrast is the
reason segmenters exist:

``` r

cjk_segment("我今天很開心", engine = "character")
#> [[1]]
#> [1] "我" "今" "天" "很" "開" "心"

cjk_tokens(posts[1:2, ], text, engine = "icu")
#> # A tibble: 5 × 3
#>      id text         token     
#>   <int> <chr>        <chr>     
#> 1     1 我今天很開心 我        
#> 2     1 我今天很開心 今天      
#> 3     1 我今天很開心 很        
#> 4     1 我今天很開心 開心      
#> 5     2 こんにちは   こんにちは
```

`engine` is still required because `"character"` answers a different
question and would otherwise be the answer you got by accident. Note
that `locale` does *not* pick the dictionary: ICU applies one combined
Chinese-Japanese word list to Han and kana runs, chosen by the script of
the text, so the two calls above segment the same way under any locale.

``` r

cjk_segmenters()
#> [1] "character" "icu"
```

## Wrapping

[`cjk_wrap()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_wrap.md)
completes the layout set. Break positions follow the Unicode line
breaking algorithm, so no line begins with `。` or `）`:

``` r

cat(cjk_wrap("他說（今天天氣很好）。我們去公園散步。", 12))
#> 他說（今天天
#> 氣很好）。我
#> 們去公園散
#> 步。
```

``` r

x <- "我今天很開心，因為天氣非常好而且朋友來看我"
cjk_width(strsplit(cjk_wrap(x, 14), "\n", fixed = TRUE)[[1]])
#> [1] 14 14 14
```

## Sentences, n-grams and cleaning

A regular expression on `[.!?]` finds no sentence boundary in Chinese:
the terminator is `。`. Character bigrams are the dictionary-free
baseline for Chinese retrieval, and punctuation has to come out first or
it ends up inside a token.

``` r

cjk_sentences("我今天很開心。你呢？天氣很好！")
#> [[1]]
#> [1] "我今天很開心。" "你呢？"         "天氣很好！"

cjk_ngrams("中文很好")
#> [[1]]
#> [1] "中文" "文很" "很好"
```

[`cjk_strip_punct()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_strip_punct.md)
removes punctuation by Unicode category rather than by `[[:punct:]]`,
which resolves through the C library and so removes nothing under
`LC_ALL=C`, and nothing at all from CJK when `perl = TRUE`. The default
replaces each mark with a space, so a bigram cannot span a full stop:

``` r

cjk_strip_punct("他說（今天）。真好")
#> [1] "他說 今天  真好"

cjk_ngrams(cjk_strip_punct("好。天"))       # nothing spans the stop
#> [[1]]
#> character(0)
cjk_ngrams(cjk_strip_punct("好。天", ""))   # deleting it invents 好天
#> [[1]]
#> [1] "好天"
```

It keeps `ー`, the prolonged sound mark, which is a modifier letter
rather than a dash and carries the long vowel in most Japanese
loanwords:

``` r

cjk_strip_punct("コーヒー、ラーメン")
#> [1] "コーヒー ラーメン"
```

## Sorting

[`sort()`](https://rdrr.io/r/base/sort.html) reads `LC_COLLATE`, so the
order it gives Han depends on the machine: code point order under `C`,
pinyin under `zh_CN.utf8`, something else again under `ja_JP.utf8`.
Naming a collation makes the answer the same everywhere.

``` r

x <- c("張", "王", "李")   # Zhang, Wang, Li

cjk_sort(x, locale = "zh")             # pinyin
#> [1] "李" "王" "張"
cjk_sort(x, locale = "zh-u-co-stroke") # stroke count
#> [1] "王" "李" "張"
cjk_order(x, locale = "zh")            # the permutation, for a data frame
#> [1] 3 2 1
```

## Normalisation

Two strings can render identically and still differ as data.
[`cjk_normalize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_normalize.md)
is the Unicode forms, and the surprise is that plain `"nfc"` is not a
no-op on Han: compatibility ideographs have singleton canonical
mappings, so it rewrites them exactly as `"nfkc"` does.

``` r

ga <- c("\u304c", "\u304b\u3099")   # composed, then KA + voiced mark
nchar(ga)
#> [1] 1 2
nchar(cjk_normalize(ga))
#> [1] 1 1

cjk_normalize("ＡＢ　①", form = "nfkc")
#> [1] "AB 1"

block <- vapply(c(0xF900:0xFA6D, 0xFA70:0xFAD9), intToUtf8, character(1))
sum(cjk_normalize(block, "nfc") != block)   # folded away by plain NFC
#> [1] 460
sum(cjk_normalize(block, "nfc") == block)   # and the survivors
#> [1] 12
```

Variation selectors survive every form but `"nfkc_casefold"`, and are
dropped before the form is applied rather than after:

``` r

ivs <- "辻\U000E0100"
nchar(cjk_normalize(ivs))
#> [1] 2
nchar(cjk_normalize(ivs, drop_variation_selectors = TRUE))
#> [1] 1
```

## Romanisation, script and kana

Kana conversion is a normalisation, the jamo round trip is exact, Han
conversion resolves ambiguity from context but not regional vocabulary,
and romanisation reads each Han character alone, and as Chinese.
[`vignette("transliteration")`](https://pursuitofdatascience.github.io/tidycjk/articles/transliteration.md)
is explicit about each.

``` r

cjk_romanize("中文")
#> [1] "zhōng wén"
cjk_romanize("中文", ascii = TRUE)
#> [1] "zhong wen"

cjk_simplify("漢字")
#> [1] "汉字"
cjk_traditionalize("汉字")
#> [1] "漢字"

to_hiragana("カタカナ")
#> [1] "かたかな"
to_katakana("ｶﾞ")        # halfwidth in, composed out
#> [1] "ガ"

cjk_jamo("한글")
#> [[1]]
#> [1] "ᄒ" "ᅡ"   "ᆫ"   "ᄀ" "ᅳ"   "ᆯ"
```

Where they break, stated plainly:

``` r

cjk_traditionalize("软件")   # characters right, Taiwanese word (軟體) wrong
#> [1] "軟件"
cjk_romanize("日本語")       # Han read as Chinese, not nihongo
#> [1] "rì běn yǔ"
```

## Romanisation in the named systems

ICU’s spelling is the default; the systems in the standards are one
argument away. Hepburn and Kunrei-shiki for kana, the Revised
Romanization as it is pronounced (and as road signs spell it), Jyutping
for Cantonese.

``` r

kana <- c("とうきょう", "まっちゃ", "コーヒー")
cjk_romanize(kana, japanese = "hepburn")
#> [1] "tōkyō"  "matcha" "kōhī"
cjk_romanize(kana, japanese = "kunrei")
#> [1] "tôkyô"  "mattya" "kôhî"

ko <- c("종로", "신라", "독립문", "같이")
cjk_romanize(ko)                  # letter for letter
#> [1] "jonglo"    "sinla"     "doglibmun" "gat-i"
cjk_romanize(ko, korean = "rr")   # as pronounced
#> [1] "jongno"     "silla"      "dongnimmun" "gachi"

cjk_romanize("廣東話", chinese = "jyutping")
#> [1] "gwong2 dung1 waa6"
cjk_romanize("中文", tone = "number")
#> [1] "zhong1 wen2"
cjk_zhuyin("中文")
#> [1] "ㄓㄨㄥ ㄨㄣˊ"
```

## Characters and numerals

``` r

cjk_han_info(c("學", "学", "红"))[, c("char", "radical_char",
                                      "total_strokes", "mandarin",
                                      "korean", "tgh_level", "joyo")]
#> # A tibble: 3 × 7
#>   char  radical_char total_strokes mandarin korean tgh_level joyo 
#>   <chr> <chr>                <int> <chr>    <chr>      <int> <lgl>
#> 1 學    子                      16 xué      학            NA FALSE
#> 2 学    子                       8 xué      학             1 TRUE 
#> 3 红    纟                       6 hóng     NA             1 FALSE
cjk_han_script(c("我们", "我們", "中文"))
#> [1] "simplified"  "traditional" "both"
to_shinjitai("舊字體")
#> [1] "旧字体"
to_hangul("大韓民國")
#> [1] "대한민국"
```

``` r

cjk_numerals(c(10, 1015, 100010000))
#> [1] "十"           "一千零一十五" "一亿零一万"
cjk_numerals(12345, "ja")
#> [1] "一万二千三百四十五"
cjk_numerals(12345, "ko")
#> [1] "만 이천삼백사십오"
cjk_numerals(107000, style = "financial")
#> [1] "壹拾万柒仟"
cjk_parse_numerals(c("三千五百", "1.5万", "二〇二六", "만 이천"))
#> [1]  3500 15000  2026 12000
```

## Korean particles and initials

``` r

cjk_josa(c("사과", "책", "서울", "3"), "을/를")
#> [1] "사과를" "책을"   "서울을" "3을"
cjk_choseong("대한민국")
#> [1] "ㄷㅎㅁㄱ"
```

## Spacing, ruby and vertical text

``` r

cjk_squish("這個段落是那麼長，\n在一行寫不行。")
#> [1] "這個段落是那麼長，在一行寫不行。"
cjk_autospace("我用R和Python做数据分析")
#> [1] "我用 R 和 Python 做数据分析"
cjk_strip_ruby("青空文庫《あおぞらぶんこ》")
#> [1] "青空文庫"
cjk_strip_ruby("青空文庫《あおぞらぶんこ》", keep = "ruby")
#> [1] "あおぞらぶんこ"
cjk_extract("ジョン・スミスはコーヒーが好き", "katakana")
#> [[1]]
#> [1] "ジョン・スミス" "コーヒー"
cjk_expand_iteration("時々")
#> [1] "時時"
cat(cjk_vertical("「東京、12月」"), "\n")
#> ﹁
#> 東
#> 京
#> ︑
#> 12
#> 月
#> ﹂
```

## Width forms

![to_halfwidth narrows width forms and leaves everything else
alone.](../reference/figures/fig-normalize.png)

``` r

to_halfwidth("１２３")
#> [1] "123"
as.numeric(to_halfwidth("１２３"))
#> [1] 123

# NFKC would rewrite all three of these; to_halfwidth leaves them alone
to_halfwidth("½ Ⅸ ①")
#> [1] "½ Ⅸ ①"

# halfwidth katakana: two code points composed into one
x <- "ｶﾞ"
nchar(x)
#> [1] 2
nchar(to_halfwidth(x))
#> [1] 1
to_halfwidth(x) == "ガ"
#> [1] TRUE
```

## The block table

![The first rows of the cjk_blocks
table.](../reference/figures/fig-blocks.png)

``` r

head(cjk_blocks(), 10)
#> # A tibble: 10 × 5
#>    block                              script      start   end n_codepoints
#>    <chr>                              <chr>       <int> <int>        <int>
#>  1 Hangul Jamo                        hangul       4352  4607          256
#>  2 CJK Symbols and Punctuation        punctuation 12288 12351           64
#>  3 Hiragana                           hiragana    12352 12447           96
#>  4 Katakana                           katakana    12448 12543           96
#>  5 Bopomofo                           bopomofo    12544 12591           48
#>  6 Hangul Compatibility Jamo          hangul      12592 12687           96
#>  7 Kanbun                             kanbun      12688 12703           16
#>  8 Bopomofo Extended                  bopomofo    12704 12735           32
#>  9 Katakana Phonetic Extensions       katakana    12784 12799           16
#> 10 CJK Unified Ideographs Extension A han         13312 19903         6592

nrow(cjk_blocks())
#> [1] 35
```
