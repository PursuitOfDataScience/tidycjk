# Package index

## Summarise a text column

Verbs taking `(data, column)` and returning a tibble, for a dplyr
pipeline.

- [`cjk_summary()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_summary.md)
  : Summarise CJK content in a text column
- [`cjk_char_counts()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_char_counts.md)
  : Count the CJK characters in a text column
- [`cjk_tokens()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_tokens.md)
  : One row per token

## Segment

Splitting CJK text into words. Where a word ends is a fact about a
language rather than about Unicode, so the engine is a required,
pluggable choice. Dictionary-based segmentation for Chinese and Japanese
ships via ICU; further engines can be registered.

- [`cjk_segment()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_segment.md)
  : Split CJK text into words
- [`cjk_segmenters()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_segmenters.md)
  [`register_cjk_segmenter()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_segmenters.md)
  : Segmentation engines

## Sentences, n-grams and runs

Preprocessing that generic tooling gets wrong on CJK: sentence
terminators are U+3002, U+FF01 and U+FF1F rather than “.!?”, and
character n-grams are the dictionary-free baseline for Chinese.

- [`cjk_sentences()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_sentences.md)
  : Split text into sentences
- [`cjk_ngrams()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_ngrams.md)
  : Character n-grams
- [`cjk_extract()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_extract.md)
  : Extract runs of CJK text

## Clean and space

Punctuation by Unicode category, whitespace by the W3C’s rules for
joining CJK lines, spaces between CJK and Latin, Aozora Bunko ruby, and
iteration marks.

- [`cjk_strip_punct()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_strip_punct.md)
  : Remove punctuation from CJK text
- [`cjk_squish()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_squish.md)
  : Collapse whitespace the way CJK text needs
- [`cjk_autospace()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_autospace.md)
  : Put spaces between CJK and Latin text
- [`cjk_strip_ruby()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_strip_ruby.md)
  : Remove or extract ruby annotations
- [`cjk_expand_iteration()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_expand_iteration.md)
  : Write out iteration marks

## Order

ICU collation. R’s sort() reads LC_COLLATE, so the order it gives Han
depends on the machine it runs on; naming a collation makes it not.

- [`cjk_sort()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_sort.md)
  [`cjk_order()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_sort.md)
  : Sort CJK text by pronunciation or stroke

## Detect & classify

- [`has_cjk()`](https://pursuitofdatascience.github.io/tidycjk/reference/has_cjk.md)
  : Does the text contain CJK characters?
- [`cjk_script()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_script.md)
  : Which CJK script dominates the text?
- [`cjk_detect_language()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_detect_language.md)
  : Which language is the text written in?
- [`cjk_ratio()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_ratio.md)
  : What share of the text is CJK?
- [`cjk_han_script()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_han_script.md)
  : Is Chinese text written in simplified or traditional characters?

## Display width and layout

Terminal columns rather than characters, so CJK tables line up; and
vertical stacking for plot labels.

- [`cjk_width()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_width.md)
  : Display width in terminal columns
- [`cjk_pad()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_pad.md)
  : Pad text to a display width
- [`cjk_truncate()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_truncate.md)
  : Truncate text to a display width
- [`cjk_wrap()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_wrap.md)
  : Wrap text to a display width
- [`cjk_vertical()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_vertical.md)
  : Lay text out vertically

## Normalise

Making strings that look the same compare the same. The width verbs move
text along one axis and touch nothing else;
[`cjk_normalize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_normalize.md)
is the Unicode forms, including the fact that plain NFC rewrites most of
the CJK compatibility ideographs.

- [`to_halfwidth()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_halfwidth.md)
  [`to_fullwidth()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_halfwidth.md)
  : Normalise fullwidth and halfwidth forms
- [`cjk_normalize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_normalize.md)
  : Apply Unicode normalisation

## Romanise and transliterate

ICU’s romanisation by default, and the named systems on request:
Hepburn, Kunrei-shiki and Nihon-shiki for kana, the pronounced Revised
Romanization for Hangul, Jyutping and tone styles for Chinese. Han
script conversion, old and new Japanese forms, Hanja as Hangul, the kana
syllabaries and Hangul jamo.

- [`cjk_romanize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_romanize.md)
  : Romanise CJK text
- [`cjk_zhuyin()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_zhuyin.md)
  : Annotate Chinese with Bopomofo
- [`cjk_simplify()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_simplify.md)
  [`cjk_traditionalize()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_simplify.md)
  : Convert between simplified and traditional Han
- [`to_shinjitai()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_shinjitai.md)
  [`to_kyujitai()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_shinjitai.md)
  : Convert between old and new Japanese character forms
- [`to_hangul()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_hangul.md)
  : Read Hanja as Hangul
- [`to_hiragana()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_hiragana.md)
  [`to_katakana()`](https://pursuitofdatascience.github.io/tidycjk/reference/to_hiragana.md)
  : Convert between hiragana and katakana
- [`cjk_jamo()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_jamo.md)
  [`cjk_compose_jamo()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_jamo.md)
  : Decompose and recompose Hangul syllables

## Korean

- [`cjk_josa()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_josa.md)
  : Attach a Korean particle in the form the word takes
- [`cjk_choseong()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_choseong.md)
  : Initial consonants of Hangul syllables

## Numerals

Writing numbers as Chinese, Japanese and Korean numerals, and reading
them back.

- [`cjk_numerals()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_numerals.md)
  : Spell numbers out as CJK numerals
- [`cjk_parse_numerals()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_parse_numerals.md)
  : Read CJK numerals as numbers

## Character data

The Unicode Han Database, bundled: radicals, strokes, readings,
definitions and national character lists; and the block table the
package is built on.

- [`cjk_han_info()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_han_info.md)
  : Look up Han characters in the Unihan database
- [`cjk_blocks()`](https://pursuitofdatascience.github.io/tidycjk/reference/cjk_blocks.md)
  : The Unicode blocks 'tidycjk' recognises

## Package

- [`tidycjk`](https://pursuitofdatascience.github.io/tidycjk/reference/tidycjk-package.md)
  [`tidycjk-package`](https://pursuitofdatascience.github.io/tidycjk/reference/tidycjk-package.md)
  : tidycjk: Tidy Tools for Chinese, Japanese and Korean Text
