# Read CJK numerals as numbers

`cjk_parse_numerals()` turns numerals written in Chinese, Japanese or
Korean into numbers: U+4E09 U+5343 U+4E94 U+767E becomes 3500, the
financial U+58F9 U+4F70 becomes 100, U+4E8C U+3007 U+4E8C U+516D becomes
2026 and the Korean *sam-cheon* becomes 3000.

## Usage

``` r
cjk_parse_numerals(x)
```

## Arguments

- x:

  A character vector of numerals.

## Value

A numeric vector the same length as `x`. `NA` gives `NA`, and so does an
element that is not a numeral, with a warning.

## Details

Each element must be a numeral and nothing else, apart from surrounding
whitespace. That is deliberate: a numeral inside a sentence cannot be
found by character alone, because the same characters are words too.
U+4E00 is "one" and also starts the word for "together"; U+5341 U+5206
is "ten minutes" and also "very". Extract the numeral first, then read
it. An element that does not parse gives `NA` and a warning, as
[`as.numeric()`](https://rdrr.io/r/base/numeric.html) does.

What is read:

- Digits and units in all three languages, including the myriad units up
  to 10^16, and numbers built from them however large.

- The financial forms of Chinese and Japanese, U+58F9 for one and so on,
  which is every character Unihan gives an accounting value.

- Digit-by-digit numerals, read positionally, with U+3007 or U+96F6 for
  zero: U+4E8C U+96F6 U+4E8C U+516D is 2026 as well.

- Arabic digits mixed with units, as Japanese and Chinese news write
  large numbers: `"1.5"` followed by U+4E07 is 15,000, and fullwidth
  digits and grouping commas are read too.

- Sino-Korean numerals in Hangul, with or without the spaces Korean puts
  between myriads, and native Korean numerals to 99 (*seumul-daseot*).

- A decimal part after U+70B9, U+9EDE, U+30FB or the Korean *jeom*, and
  a leading minus sign or minus word.

Every string
[`cjk_numerals()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_numerals.md)
writes is read back to the number it came from, in every language and
style.

## What is read literally

Spoken Chinese shortens a round number by dropping its last unit: two
wan five, U+4E24 U+4E07 U+4E94, means 25,000. Read literally, the same
characters are 20,005, which is how Japanese reads such a string, and
the parser cannot tell the languages apart by the characters alone, so
it reads them literally. Write the last unit out when you mean the round
number.

## See also

[`cjk_numerals()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_numerals.md)
for the reverse,
[`to_halfwidth()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_halfwidth.md)
for fullwidth digits on their own.

## Examples

``` r
# Chinese, financial, digit by digit, and Japanese with Arabic digits
cjk_parse_numerals(c("\u4e09\u5343\u4e94\u767e", "\u58f9\u4f70",
                     "\u4e8c\u3007\u4e8c\u516d", "1.5\u4e07"))
#> [1]  3500   100  2026 15000

# Korean, Sino-Korean and native
cjk_parse_numerals(c("\uc0bc\ucc9c", "\ub9cc \uc774\ucc9c",
                     "\uc2a4\ubb3c\ub2e4\uc12f"))
#> [1]  3000 12000    25

# the round trip
n <- c(0, 7, 10, 1015, 100010000, 2^40)
cjk_parse_numerals(cjk_numerals(n, "ja")) == n
#> [1] TRUE TRUE TRUE TRUE TRUE TRUE

# not a numeral: a warning and NA
cjk_parse_numerals("\u4e00\u7dd2")
#> Warning: 1 element(s) could not be read as numerals, the first being element 1, "一緒"; they are NA.
#> [1] NA
```
