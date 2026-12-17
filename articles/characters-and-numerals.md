# Han characters, numerals and Korean particles

``` r

library(tidycjk)
```

## The Unicode Han Database, bundled

Everything a dictionary records about a Han character, its radical, its
stroke count, its readings in five languages, its simplified and
traditional forms and which national lists include it, is in the Unicode
Han Database, Unihan (Unicode Consortium 2026b). tidycjk bundles the
fields that matter from Unihan 18.0.0, so a lookup needs no network and
gives the same answer everywhere.

``` r

info <- cjk_han_info(c("中", "學", "学", "红"))
info[, c("char", "radical", "radical_char", "total_strokes", "mandarin",
         "definition")]
#> # A tibble: 4 × 6
#>   char  radical radical_char total_strokes mandarin definition                  
#>   <chr>   <int> <chr>                <int> <chr>    <chr>                       
#> 1 中          2 丨                       4 zhōng    central; center, middle; in…
#> 2 學         39 子                      16 xué      learning, knowledge; school 
#> 3 学         39 子                       8 xué      learning, knowledge; school 
#> 4 红        120 纟                       6 hóng     red, vermillion; blush, flu…
```

A simplified radical is reported in its simplified form: `红` has
radical 120, “silk”, written `纟` rather than `糸`. The readings and the
variant forms sit in their own columns:

``` r

info[, c("char", "cantonese", "korean", "japanese_on", "japanese_kun")]
#> # A tibble: 4 × 5
#>   char  cantonese korean japanese_on           japanese_kun           
#>   <chr> <chr>     <chr>  <chr>                 <chr>                  
#> 1 中    zung1     중     チュウ チュ           なか あたる あてる うち
#> 2 學    hok6      학     ガク カク コウ キョウ まなぶ                 
#> 3 学    hok6      학     ガク カク コウ キョウ まなぶ おしえる        
#> 4 红    hung4     NA     NA                    NA
info[, c("char", "simplified", "traditional", "japanese_new")]
#> # A tibble: 4 × 4
#>   char  simplified traditional japanese_new
#>   <chr> <chr>      <chr>       <chr>       
#> 1 中    NA         NA          NA          
#> 2 學    学         NA          学          
#> 3 学    NA         學          NA          
#> 4 红    NA         紅          NA
```

The input is one character per element, so the result binds or joins
back onto the data it came from. The natural partner is
[`cjk_char_counts()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_char_counts.md),
which already has one character per row:

``` r

docs <- data.frame(text = c("学而时习之，不亦说乎", "學而時習之，不亦說乎"))
counts <- cjk_char_counts(docs, text)
han <- counts[counts$script == "han", ]
cbind(han[, c("char", "n")],
      cjk_han_info(han$char)[, c("tgh_level", "joyo", "hk_grade")])
#>    char n tgh_level  joyo hk_grade
#> 1    而 2         1 FALSE        3
#> 2    之 2         1 FALSE        2
#> 3    不 2         1  TRUE        1
#> 4    亦 2         1 FALSE       NA
#> 5    乎 2         1 FALSE       NA
#> 6    学 1         1  TRUE       NA
#> 7    时 1         1 FALSE       NA
#> 8    习 1         1 FALSE       NA
#> 9    说 1         1 FALSE       NA
#> 10   學 1        NA FALSE        1
#> 11   時 1        NA  TRUE        1
#> 12   習 1        NA  TRUE        1
#> 13   說 1        NA FALSE        1
```

`tgh_level` is the level of the 2013 Table of General Standard Chinese
Characters, where level 1 is the 3,500 most common; `joyo` is the
Japanese list for general use; `hk_grade` the Hong Kong school grade by
which a pupil should know the character. Together they give a quick
measure of how demanding a text’s vocabulary of characters is, in each
region’s terms.

## Simplified or traditional?

``` r

cjk_han_script(c("我们学习", "我們學習", "中文", "我們学习"))
#> [1] "simplified"  "traditional" "both"        "mixed"
```

A string is `"simplified"` if it holds a character used only in
simplified text and none used only in traditional, and the reverse;
`"both"` if every character is shared, and `"mixed"` if it holds
characters specific to each. Which characters are specific to a standard
comes from Unihan’s variant fields, by the four cases UAX \#38 sets out.
It is a test by character, so it says nothing about vocabulary, and it
judges Japanese by two standards that do not describe it.

## Numerals

All three languages count in myriads: 10,000 is a unit of its own, and
so are 10^8, 10^12 and 10^16.
[`cjk_numerals()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_numerals.md)
spells numbers out and
[`cjk_parse_numerals()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_parse_numerals.md)
reads them back.

``` r

n <- c(15, 1015, 100010000)
data.frame(
  n,
  zh = cjk_numerals(n),
  ja = cjk_numerals(n, "ja"),
  ko = cjk_numerals(n, "ko")
)
#>           n           zh       ja      ko
#> 1        15         十五     十五    십오
#> 2      1015 一千零一十五   千十五  천십오
#> 3 100010000   一亿零一万 一億一万 일억 만
cjk_numerals(107000, style = "financial")
#> [1] "壹拾万柒仟"
cjk_numerals(2026, style = "digits")
#> [1] "二〇二六"
```

The Japanese and Korean spellings are CLDR’s (Unicode Consortium 2026a),
and agree with ICU’s own number formatter on every number tested, apart
from native Korean eleven to nineteen, which Korean orthography writes
as one word. Chinese follows the rules taught in Chinese schools, which
read a gap of zeros as one `零` even across an empty myriad: 100,010,000
is `一亿零一万`, where CLDR drops the zero. The financial forms write
the head of the number in full, `壹拾万` for 100,000, as the People’s
Bank of China’s examples do.

Reading accepts what people write, Arabic digits mixed in included:

``` r

cjk_parse_numerals(c("三千五百", "壹佰", "二〇二六", "1.5万", "３億", "만 이천",
                     "스물다섯"))
#> [1]      3500       100      2026     15000 300000000     12000        25
```

Each element has to be a numeral and nothing else, because the same
characters are also words: `一緒` (“together”) starts with “one”. What
does not parse is `NA`, with a warning.

``` r

cjk_parse_numerals("一緒")
#> Warning: 1 element(s) could not be read as numerals, the first being element 1,
#> "一緒"; they are NA.
#> [1] NA
```

## Korean: particles and initials

A Korean particle has one form after a consonant and another after a
vowel, so a template that pastes a word and a particle together is wrong
half the time.
[`cjk_josa()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_josa.md)
picks the form:

``` r

w <- c("사과", "책", "서울", "3", "Excel")
cjk_josa(w, "을/를")
#> [1] "사과를"      "책을"        "서울을"      "3을"         "Excel을(를)"
cjk_josa(w, "으로")
#> [1] "사과로"      "책으로"      "서울로"      "3으로"       "Excel(으)로"
```

Digits are read as they are said (`3` is *sam*, which ends in a
consonant), Hanja by their Korean reading, and a final *l* counts as a
vowel for *(eu)ro*. A Latin word’s pronunciation cannot be read off its
spelling, so there both forms are written, the way Korean software does.

[`cjk_choseong()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_choseong.md)
reduces each syllable to its initial consonant, the key Korean search
boxes match on:

``` r

menu <- c("라면", "냉면", "만두", "라볶이")
menu[cjk_choseong(menu) == "ㄹㅁ"]
#> [1] "라면"
```

## Iteration marks

Japanese writes a repeated character with a mark.
[`cjk_expand_iteration()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_expand_iteration.md)
writes it out, so that both spellings of a word match:

``` r

cjk_expand_iteration(c("人々", "時々", "いすゞ", "部分々々"))
#> [1] "人人"     "時時"     "いすず"   "部分部分"
```

## References

Unicode Consortium. 2026a. *Unicode CLDR: Rule-Based Number Format
data*. <https://github.com/unicode-org/cldr/tree/main/common/rbnf>.

Unicode Consortium. 2026b. *Unicode Standard Annex \#38: Unicode Han
Database (Unihan)*. Unicode Consortium.
<https://www.unicode.org/reports/tr38/>.
