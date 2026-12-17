# Look up Han characters in the Unihan database

`cjk_han_info()` returns one row per character with what the Unicode Han
database records about it: its radical and stroke counts, its readings
in Mandarin, Cantonese, Korean, Japanese and Vietnamese, an English
definition, its simplified and traditional counterparts, and which
national character lists include it.

## Usage

``` r
cjk_han_info(x)
```

## Arguments

- x:

  A character vector holding one character per element. `NA` is allowed
  and gives a row of `NA`.

## Value

A tibble with one row per element of `x` and columns `char`,
`codepoint`, `radical`, `radical_char`, `residual_strokes`,
`total_strokes`, `mandarin`, `cantonese`, `korean`, `japanese_on`,
`japanese_kun`, `vietnamese`, `definition`, `simplified`, `traditional`,
`japanese_new`, `japanese_old`, `tgh_level`, `joyo`, `jinmeiyo`,
`korean_education`, `hk_grade` and `core2020`.

## Details

The data is Unihan 18.0.0, bundled with the package, so the lookup needs
no network and gives the same answer on every machine. Each column is
one Unihan field, reshaped but not edited:

- `radical`, `radical_char`, `residual_strokes`: the KangXi radical
  number (1 to 214), the radical written as an ideograph, and the
  strokes left over once the radical is counted, all from `kRSUnicode`.
  A simplified radical is reported as its simplified form, so U+7EA2 has
  radical 120 and `radical_char` U+7E9F rather than U+7CF8. Where
  `kRSUnicode` gives two analyses, the first is used.

- `total_strokes`: `kTotalStrokes`, by the IRG's stroke-counting
  conventions.

- `mandarin`: `kMandarin`, the customary pinyin with tone marks. Where
  it holds two readings, separated by a space, the first is preferred in
  mainland China and the second in Taiwan.

- `cantonese`: `kCantonese`, in Jyutping.

- `korean`: the Hangul readings from `kHangul`, without their source
  tags.

- `japanese_on` and `japanese_kun`: the readings from `kJapanese`, split
  by script: katakana readings are on'yomi and hiragana readings
  kun'yomi, as UAX \#38 describes them.

- `vietnamese`: `kVietnamese`, in the Vietnamese alphabet.

- `definition`: `kDefinition`, a short English gloss.

- `simplified` and `traditional`: `kSimplifiedVariant` and
  `kTraditionalVariant`, as characters. A character used unchanged in
  both standards has `NA` in both; U+540E lists itself among its
  traditional forms because it is its own traditional form in one sense
  and U+5F8C in another.

- `japanese_new` and `japanese_old`: `kJapaneseNewVariant` and
  `kJapaneseOldVariant`, the post-war shinjitai form of an old character
  and the pre-war kyujitai form of a new one. See
  [`to_shinjitai()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_shinjitai.md).

- `tgh_level`: the level, 1 to 3, of the 2013 Table of General Standard
  Chinese Characters (`kTGH`), whose 8,105 characters are 3,500 in level
  1, 3,000 in level 2 and 1,605 in level 3.

- `joyo`, `jinmeiyo`: membership of the Japanese Joyo Kanji list (2,136
  characters for general use) and the Jinmeiyo list (for personal
  names), from `kJoyoKanji` and `kJinmeiyoKanji`. `joyo` is also `TRUE`
  for the four JIS X 0208 forms that Unihan records as standing in for a
  Joyo character, U+53F1 for U+20B9F among them.

- `korean_education`: membership of the 1,800 basic Hanja for education
  in South Korea (`kKoreanEducationHanja`).

- `hk_grade`: the Hong Kong school grade, 1 to 6, by which a pupil is
  expected to know the character (`kGradeLevel`).

- `core2020`: the regions whose standards put the character in Unihan
  Core 2020, the minimal set of ideographs for East Asia, as IRG source
  letters: G mainland China, H Hong Kong, J Japan, K South Korea, M
  Macao, P North Korea, T Taiwan. `NA` means outside the set.

A character that is not a Han ideograph, or that Unihan says nothing
about for a field, has `NA` there; the four membership columns are
`FALSE` for it rather than `NA`, because "not on the list" is a definite
answer. Readings are listed in Unihan's order and are not ranked by
frequency beyond what the field definitions above say.

The input is one character per element, which keeps the result one row
per element of `x` so it can be bound or joined back onto the data it
came from. A longer string is an error; split it first, or take the
`char` column of
[`cjk_char_counts()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_char_counts.md),
which already holds one character per row. An ideographic variation
sequence is two code points, so drop the selector with
`cjk_normalize(drop_variation_selectors = TRUE)` before looking the base
character up.

## References

Unicode Standard Annex \#38, *Unicode Han Database (Unihan)*,
<https://www.unicode.org/reports/tr38/>.

## See also

[`cjk_char_counts()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_char_counts.md)
for the characters of a text column, to join this onto;
[`cjk_han_script()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_han_script.md)
for simplified against traditional;
[`to_shinjitai()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_shinjitai.md)
and
[`to_hangul()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_hangul.md),
which are built on the same data.

## Examples

``` r
# U+4E2D "middle", U+5B78 "study" (traditional), U+5B66 (simplified)
info <- cjk_han_info(c("\u4e2d", "\u5b78", "\u5b66"))
info[, c("char", "radical", "total_strokes", "mandarin", "definition")]
#> # A tibble: 3 × 5
#>   char  radical total_strokes mandarin definition                               
#>   <chr>   <int>         <int> <chr>    <chr>                                    
#> 1 中          2             4 zhōng    central; center, middle; in the midst of…
#> 2 學         39            16 xué      learning, knowledge; school              
#> 3 学         39             8 xué      learning, knowledge; school              
info[, c("char", "simplified", "traditional", "japanese_new")]
#> # A tibble: 3 × 4
#>   char  simplified traditional japanese_new
#>   <chr> <chr>      <chr>       <chr>       
#> 1 中    NA         NA          NA          
#> 2 學    学         NA          学          
#> 3 学    NA         學          NA          

# readings in four languages
info[, c("char", "cantonese", "korean", "japanese_on", "japanese_kun")]
#> # A tibble: 3 × 5
#>   char  cantonese korean japanese_on           japanese_kun           
#>   <chr> <chr>     <chr>  <chr>                 <chr>                  
#> 1 中    zung1     중     チュウ チュ           なか あたる あてる うち
#> 2 學    hok6      학     ガク カク コウ キョウ まなぶ                 
#> 3 学    hok6      학     ガク カク コウ キョウ まなぶ おしえる        

# join onto a character frequency table
df <- data.frame(text = c("\u5b78\u7fd2", "\u5b66\u4e60"))
counts <- cjk_char_counts(df, text)
cbind(counts[, c("char", "n")],
      cjk_han_info(counts$char)[, c("tgh_level", "joyo")])
#>   char n tgh_level  joyo
#> 1   學 1        NA FALSE
#> 2   習 1        NA  TRUE
#> 3   学 1         1  TRUE
#> 4   习 1         1 FALSE
```
