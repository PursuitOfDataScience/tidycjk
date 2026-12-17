## Submission

This is an update to tidycjk, from 0.2.0 to 0.3.0.

0.3.0 adds sixteen exported functions: a lookup into the Unicode Han
Database, numeral spelling and parsing, the Hepburn, Kunrei-shiki,
Nihon-shiki and Revised Romanization systems, Jyutping and Bopomofo,
simplified/traditional detection, Japanese old/new character forms, Hanja to
Hangul, Korean particle selection, CJK-aware whitespace and spacing, ruby
stripping and vertical layout. `Imports` is unchanged and there is still no
compiled code. One vignette is new.

## Bundled data

R/sysdata.rda (about 860 KB) holds fields of the Unicode Han Database
(Unihan) and CJKRadicals.txt, Unicode 18.0.0, built by a script in the
source repository from the published files. They are Copyright Unicode, Inc.
and distributed under the Unicode License v3, a permissive licence that
allows redistribution with its notice. `Authors@R` lists Unicode, Inc. with
the `cph` role, the `Copyright` field points to `inst/COPYRIGHTS`, and that
file carries the licence text and names the fields used.

## R CMD check results

0 errors | 0 warnings | 1 note on R 4.6.0 (Linux x86_64). The note is the
build host's: HTML Tidy is not installed, so HTML validation of the manual
is skipped.

On R 4.4.1 on the same host: 0 errors | 1 warning | 2 notes, all three
properties of the host: no `qpdf`, no network to verify the clock, no
HTML Tidy.

## Test environments

* Linux (x86_64), R 4.4.1 and R 4.6.0 (ICU 74.1): `R CMD check --as-cran`.
* GitHub Actions: macOS and Windows (R release), Ubuntu (R devel, release
  and oldrel-1).
* The full test suite on R 4.4.1: 2,841 expectations, all passing, with the
  sweeps over every code point of the block table; on the CRAN path those
  sweeps are `skip_on_cran()`, leaving 2,733. The same suite passes under
  eight locales: `C`, `en_US.UTF-8`, `ja_JP.utf8`, `ko_KR.utf8`,
  `zh_CN.utf8`, `ja_JP.eucjp`, `zh_CN.gb18030` and `ko_KR.euckr`; the tests
  about undecodable bytes skip outside a UTF-8 locale, where those bytes
  are ordinary native text.
* `urlchecker::url_check()` finds every URL in the package correct.

## Notes

* Possibly misspelled words in DESCRIPTION are technical terms and proper
  names (CJK, Bopomofo, Hanja, Hangul, Hanyu, Hepburn, Jyutping, Kunrei,
  shiki, Pinyin, Aozora, Bunko, kana, syllabaries, romanises, normalises,
  NA), or British spellings: the package declares `Language: en-GB`.

## Reverse dependencies

None: `tools::package_dependencies("tidycjk", reverse = TRUE)` against the
current CRAN index returns nothing.
