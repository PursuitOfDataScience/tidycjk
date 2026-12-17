# Romanise CJK text

Transliterates Han, kana and Hangul into the Latin alphabet. By default
this is ICU's `Any-Latin`, as it was before 0.3.0: pinyin for Chinese,
ICU's own spelling of kana, and the letter-for-letter variant of the
Revised Romanization for Korean. The `chinese`, `japanese` and `korean`
arguments choose a named system for each script instead.

## Usage

``` r
cjk_romanize(
  x,
  ascii = FALSE,
  chinese = c("pinyin", "pinyin_names", "jyutping"),
  tone = c("mark", "number", "none"),
  japanese = c("icu", "hepburn", "kunrei", "nihon"),
  korean = c("icu", "rr")
)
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

- ascii:

  If `TRUE`, strip diacritics so the result is plain ASCII: pinyin tone
  marks and Hepburn macrons are removed, so *Tokyo* with macrons becomes
  plain `Tokyo`. Defaults to `FALSE`.

- chinese:

  `"pinyin"`, `"pinyin_names"` or `"jyutping"`.

- tone:

  How pinyin writes tones: `"mark"`, `"number"` or `"none"`.

- japanese:

  System for kana: `"icu"`, `"hepburn"`, `"kunrei"` or `"nihon"`.

- korean:

  System for Hangul: `"icu"` (the letter-for-letter variant of the
  Revised Romanization) or `"rr"` (the pronounced form).

## Value

A character vector the same length as `x`. `NA` gives `NA`.

## Systems

- `chinese = "pinyin"`, the default, is Hanyu Pinyin from ICU.
  `"pinyin_names"` uses ICU's reading of characters as surnames, so
  U+5355 is *Shan* rather than *dan* and U+66FE *Zeng* rather than
  *ceng*. `"jyutping"` is Cantonese, from the first Unihan `kCantonese`
  reading of each character.

- `tone` writes pinyin tones as marks (the default), as numbers after
  each syllable (*zhong1 wen2*, ICU's `Latin-NumericPinyin`), or not at
  all. Jyutping writes its tones as numbers, and `tone = "none"` drops
  them.

- `japanese = "hepburn"` is modified Hepburn, the system of passports,
  road signs and most English-language writing: *shi*, *chi*, *tsu*,
  *fu*, *ji*, long vowels with a macron (*Toukyou* becomes *Tokyo* with
  macrons over both o), *n'* before a vowel or *y*, and a doubled
  consonant for the small *tsu* (*matcha*). `"kunrei"` is Kunrei-shiki,
  the system of ISO 3602 (*si*, *ti*, *tu*, *hu*, long vowels with a
  circumflex), and `"nihon"` Nihon-shiki, which differs from
  Kunrei-shiki only in keeping the old distinctions (*di*, *du*, *wo*).
  Katakana and halfwidth katakana are read the same way as hiragana, and
  the katakana-only syllables of loanwords (*ti*, *fa*, *va*, *che*) are
  spelled as the Cabinet's 1991 rules for loanwords write them, in every
  system.

- `korean = "rr"` is the Revised Romanization as the Ministry of Culture
  and Tourism published it in 2000: the romanisation of what is said,
  with the sound changes of standard pronunciation written in. *Silla*,
  *Jongno*, *dongnip*, *gachi*, where the default `"icu"` gives the
  letter-for-letter *sinla*, *jonglo*, *doglib*, *gat-i*. Each run of
  syllables between spaces is one word.

Hangul syllables, kana and Han are each sent to their own system and
everything else, Bopomofo included, to `Any-Latin`. When a system other
than ICU's is chosen for any script, romanised Han is separated by a
space from letters on either side, as ICU separates it from Latin.

## What romanisation by character cannot know

Romanisation is not a function of the code point alone. The systems
above apply every rule that can be decided from the characters, and
these are the ones that cannot:

- **Han is always read as Chinese.** Japanese kanji come back in pinyin,
  U+65E5 U+672C U+8A9E giving *ri ben yu* rather than *nihongo*,
  whatever `japanese` is set to: the Japanese systems apply to kana. Use
  a morphological analyser such as
  [gibasa](https://CRAN.R-project.org/package=gibasa) for kanji
  readings.

- **A Han character with two readings gets one**, its most common, so
  U+94F6 U+884C ("bank") is *yin xing* rather than *yin hang*, and the
  Jyutping is likewise the first reading.

- **Kana is spelled, not parsed.** The particles U+306F and U+3078 come
  back *ha* and *he*, as they are written; and Hepburn's macron is put
  on every *ou* and *oo*, which is right inside a word (*Tokyo*) and
  wrong across a morpheme boundary (the verb U+304A U+3082 U+3046 is
  *omou*).

- **The Revised Romanization needs to know the word.** The rules that
  depend on morphology are not applied: the *n* inserted in compounds
  (U+D559 U+C5EC U+C6B8 is *Hangnyeoul* officially, *hagyeoul* here) and
  the exceptions to *l* + *n* assimilation (U+C2E0 U+BB38 U+B85C is
  *Sinmunno* officially, *Sinmullo* here). After *k*, *t* and *p* an *h*
  is kept, as the rules prescribe for nouns (*Bukhan*, *Mukho*); verbs
  aspirate instead (U+C7A1 U+D600 is *japyeo* officially, *japhyeo*
  here). Personal names, which the rules romanise without sound changes
  between syllables, are not recognised either. Capitalise proper nouns
  yourself.

## Speed

ICU's transliterator is the most expensive thing this package calls. On
a column of 5,000 twenty-character Chinese documents, romanising ran at
a median of about 45,000 characters a second (95% CI 43,500 to 45,600)
and took about 27 times as long as `cjk_segment(engine = "icu")` on the
same column (95% CI 24 to 29; the closest of the pairs was 17 times).
The cost is ICU's: a bare `stringi::stri_trans_general(x, "Any-Latin")`
takes the same time (ratio 1.01, 95% CI 0.99 to 1.02). Those figures are
medians of 30 paired, interleaved runs on one machine (an AMD EPYC 7702,
ICU 74.1) and will move with the CPU, the load and the ICU build.
Romanise once into a column you keep rather than inside a loop.

## References

Ministry of Culture and Tourism (2000), *The Romanization of Korean*,
notice 2000-8, published by the National Institute of Korean Language;
summarised at
<https://en.wikipedia.org/wiki/Revised_Romanization_of_Korean>.

Cabinet notice No. 1 of 1954, *Romaji no tsuzurikata* (Kunrei-shiki),
and ISO 3602:1989.

## See also

[`cjk_zhuyin()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_zhuyin.md)
for Bopomofo,
[`cjk_simplify()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_simplify.md)
for Han script conversion,
[`cjk_segment()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_segment.md)
for word boundaries.

## Examples

``` r
# ICU by default: pinyin, kana, letter-for-letter Korean
cjk_romanize(c("\u4e2d\u6587", "\u3068\u3046\u304d\u3087\u3046",
               "\uc885\ub85c"))
#> [1] "zhōng wén" "toukyou"   "jonglo"   

# named systems: Hepburn for kana, the pronounced Revised Romanization
cjk_romanize(c("\u3068\u3046\u304d\u3087\u3046", "\u307e\u3063\u3061\u3083"),
             japanese = "hepburn")
#> [1] "tōkyō"  "matcha"
cjk_romanize(c("\uc885\ub85c", "\uc2e0\ub77c", "\ub3c5\ub9bd\ubb38"),
             korean = "rr")
#> [1] "jongno"     "silla"      "dongnimmun"

# pinyin with tone numbers, Jyutping, and surnames
cjk_romanize("\u4e2d\u6587", tone = "number")
#> [1] "zhong1 wen2"
cjk_romanize("\u5ee3\u6771\u8a71", chinese = "jyutping")
#> [1] "gwong2 dung1 waa6"
cjk_romanize("\u66fe", chinese = "pinyin_names")
#> [1] "zēng"

# plain ASCII, for a sort key or a file name
cjk_romanize("\u3068\u3046\u304d\u3087\u3046", japanese = "hepburn",
             ascii = TRUE)
#> [1] "tokyo"
```
