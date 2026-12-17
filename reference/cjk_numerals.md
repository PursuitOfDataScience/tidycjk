# Spell numbers out as CJK numerals

`cjk_numerals()` writes numbers the way Chinese, Japanese and Korean
write them in words: 12345 becomes U+4E00 U+4E07 U+4E8C U+5343 U+4E09
U+767E U+56DB U+5341 U+4E94 in Chinese and Japanese, and the Hangul *man
icheon-sambaek-sasibo* in Korean.

## Usage

``` r
cjk_numerals(
  x,
  language = c("zh", "zh-Hant", "ja", "ko"),
  style = c("cardinal", "financial", "digits", "native")
)
```

## Arguments

- x:

  A numeric vector, or a character vector of decimal numbers.

- language:

  `"zh"` (simplified Chinese), `"zh-Hant"` (traditional Chinese), `"ja"`
  or `"ko"`.

- style:

  `"cardinal"`, `"financial"`, `"digits"` or `"native"` (Korean only).
  See Details.

## Value

A character vector the same length as `x`. `NA` gives `NA`.

## Details

All three languages group digits in fours. 10,000 is one unit, U+4E07
(*wan*, *man*, *man*), 10^8 the next (U+4EBF, U+5104, Hangul *eok*),
then 10^12 and 10^16. Within a group the units are ten, hundred and
thousand.

## Styles

- `"cardinal"`, the default: ordinary numerals.

- `"financial"`: the anti-fraud forms used on cheques and contracts in
  Chinese and Japanese, where a stroke cannot turn one digit into
  another: U+58F9 for one rather than U+4E00. In Korean it writes *il*
  before every unit, the form used in amounts.

- `"digits"`: digit by digit, the way years are written, U+4E8C U+3007
  U+4E8C U+516D for 2026. Korean uses *gong* for zero here, as in a
  telephone number.

- `"native"`: native Korean numerals, *hana*, *dul*, *set*, up to 99,
  then Sino-Korean as Korean itself does. Korean only.

## Conventions, and where they come from

Japanese and Korean follow the CLDR spellout rules, the data behind
ICU's `RuleBasedNumberFormat`, and agree with ICU's output: Japanese
drops "one" before ten, hundred and thousand (10,000,000 is U+5343
U+4E07) and reads no zeros; Korean likewise, says *man* rather than
*il-man* for 10,000, and puts a space after each myriad, as its
orthography requires. One detail differs from CLDR, to follow Korean
orthography: native numerals from eleven to nineteen are written as one
word (*yeolhana*, where CLDR writes *yeol hana*).

Chinese follows the reading rules taught in Chinese schools, which CLDR
only approximates. A run of zeros between non-zero digits is read as one
U+96F6, *across* myriad groups as well as inside them, and zeros at the
end of a group are not read. So 100,010,000 is U+4E00 U+4EBF U+96F6
U+4E00 U+4E07, where ICU drops the zero. And `"financial"` writes the
digit before ten even at the head of the number, as the People's Bank of
China's examples for filling in bills do (100,000 is U+58F9 U+62FE
U+4E07), where ICU writes the bare unit. Everywhere else the output
matches ICU's.

Decimals are read digit by digit after the decimal word (U+70B9 in
Chinese, U+30FB in Japanese, as CLDR has it). Negative numbers take the
minus word.

## Input

`x` is numeric, or character holding plain decimal numbers such as
`"2026"` or `"-3.05"`. Character input keeps what a double cannot:
leading zeros, which `"digits"` spells, and trailing zeros after the
point. A double is written out to 15 significant digits first, which is
as far as one can be trusted, so 0.1 is read as 0.1. Integer parts must
be below 2^53 (about 9 x 10^15), beyond which a double no longer holds
every integer and the spelled number would be one the caller never had.

## References

Unicode CLDR, *Rule-Based Number Format* data,
<https://github.com/unicode-org/cldr/tree/main/common/rbnf>.

## See also

[`cjk_parse_numerals()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_parse_numerals.md)
for the reverse.

## Examples

``` r
cjk_numerals(c(10, 110, 1015, 12345))
#> [1] "十"                 "一百一十"           "一千零一十五"      
#> [4] "一万二千三百四十五"
cjk_numerals(12345, language = "ja")
#> [1] "一万二千三百四十五"
cjk_numerals(12345, language = "ko")
#> [1] "만 이천삼백사십오"

# financial forms, and a year written digit by digit
cjk_numerals(107000, style = "financial")
#> [1] "壹拾万柒仟"
cjk_numerals(2026, style = "digits")
#> [1] "二〇二六"

# decimals, negatives, and native Korean
cjk_numerals(c(3.14, -5), language = "zh-Hant")
#> [1] "三點一四" "負五"    
cjk_numerals(c(3, 21), language = "ko", style = "native")
#> [1] "셋"       "스물하나"
```
