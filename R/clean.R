# Spacing and cleanup that ordinary string tools get wrong on CJK.
#
# Chinese and Japanese put no spaces between words, Korean does, and the
# Latin mixed into all three is spaced the Latin way. So "collapse the
# whitespace" and "put a space between words" both depend on which two
# characters sit either side of the gap. The rules below are the W3C's: the
# segment break transformation of CSS Text Level 3 for joining broken lines,
# and the inter-script spacing of CSS Text Level 4 for separating Latin from
# ideographs.

# Code point ranges whose characters do not want a space between them: the
# space-discarding set of CSS Text Level 3 (Working Draft of 29 April 2020,
# appendix F). Han, kana, CJK punctuation, the fullwidth forms and the
# radical, stroke, compatibility and Yi blocks. Hangul is not in it: Korean
# separates words with spaces. Appendix F names U+3130..U+318F (Hangul
# Compatibility Jamo) "Kanbun", an evident slip for U+3190..U+319F, which it
# also lists; the jamo are left out here with the rest of Hangul, as is the
# halfwidth Hangul inside the fullwidth block. Blocks added since, under
# the appendix's own rule for new blocks that are mostly Han or kana, are
# included: Extensions H, I and J and the later kana blocks.
.CJK_SPACE_DISCARDING <- paste0(
  "[\\u2E80-\\u2FDF\\u2FF0-\\u2FFF\\u3000-\\u303F\\u3040-\\u309F",
  "\\u30A0-\\u30FF\\u3190-\\u319F\\u31C0-\\u31EF\\u31F0-\\u31FF",
  "\\u3300-\\u33FF\\u3400-\\u4DBF\\u4E00-\\u9FFF\\uA000-\\uA4CF",
  "\\uF900-\\uFAFF\\uFE10-\\uFE1F\\uFE30-\\uFE4F\\uFE50-\\uFE6F",
  "\\uFF00-\\uFF9F\\uFFE0-\\uFFEF",
  "\\x{1AFF0}-\\x{1B16F}\\x{20000}-\\x{2FA1F}\\x{30000}-\\x{3347F}]"
)

# Whitespace that collapses: ICU's White_Space without the ideographic
# space, which CJK typesetting uses deliberately (to indent a paragraph,
# or between a family name and a given name) and which CSS does not
# collapse either.
.CJK_COLLAPSIBLE <- "[\\p{White_Space}-[\\u3000]]"
.CJK_BREAK <- "[\\n\\r\\u000B\\u000C\\u0085\\u2028\\u2029]"


#' Collapse whitespace the way CJK text needs
#'
#' `cjk_squish()` trims whitespace from both ends of each string and
#' collapses every run inside it to a single space, like
#' `stringr::str_squish()`, except that a line break between two Chinese or
#' Japanese characters is removed rather than turned into a space.
#'
#' @details
#' Text that has been broken into lines, by a PDF extractor, an e-mail
#' client or a person hard-wrapping a file, has to be joined again before
#' it is counted or segmented. Joining English lines needs a space; joining
#' Chinese or Japanese lines must not leave one, or every line break becomes
#' a false word boundary in the middle of a sentence. The W3C's segment
#' break transformation rules (CSS Text Level 3) say exactly when to do
#' which, and this follows them: a run of whitespace containing a line break
#' is removed when the characters on both sides are space-discarding (Han,
#' kana, CJK punctuation, fullwidth forms) or when either is the zero-width
#' space, and becomes one space otherwise. Korean is not space-discarding,
#' because Korean puts spaces between words, so a line break between two
#' Hangul syllables still becomes a space.
#'
#' A run of spaces with no line break in it is collapsed to one space even
#' between CJK characters, as CSS collapses it: such a space was typed, not
#' introduced by line wrapping. Set `breaks_only = FALSE` to remove those
#' too, which is what text from a PDF that spaces out every character needs.
#'
#' The ideographic space U+3000 is left alone, inside the string and at its
#' ends. Japanese uses it on purpose, to indent a paragraph and between a
#' family name and a given name, and CSS does not collapse it either. Use
#' [to_halfwidth()] first, which turns it into an ordinary space, if it
#' should be squished with the rest.
#'
#' @inheritParams has_cjk
#' @param breaks_only If `TRUE`, the default, only whitespace that contains
#'   a line break is removed between CJK characters. If `FALSE`, any
#'   whitespace between them is.
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @references W3C, *CSS Text Module Level 3*, Working Draft 29 April 2020,
#'   section 4.1.3 and appendix F,
#'   <https://www.w3.org/TR/2020/WD-css-text-3-20200429/>.
#' @seealso [cjk_autospace()] for the opposite problem, a missing space
#'   between CJK and Latin; [cjk_sentences()], which this usually precedes.
#' @examples
#' # The W3C's own example: a Chinese paragraph hard-wrapped in the source
#' x <- paste0("\u9019\u500b\u6bb5\u843d\u662f\u90a3\u9ebc\u9577\uff0c\n",
#'             "\u5728\u4e00\u884c\u5beb\u4e0d\u884c\u3002\u6700\u597d\n",
#'             "\u7528\u4e09\u884c\u5beb\u3002")
#' cjk_squish(x)
#'
#' # English and Korean lines are joined with a space
#' cjk_squish(c("broken\n  line", "\uc548\ub155\n\ud558\uc138\uc694"))
#'
#' # spaced-out text from a PDF
#' cjk_squish("\u4e2d \u6587 \u6587 \u672c", breaks_only = FALSE)
#' @export
cjk_squish <- function(x, breaks_only = TRUE) {
  if (!is.logical(breaks_only) || length(breaks_only) != 1L ||
      is.na(breaks_only)) {
    stop("`breaks_only` must be TRUE or FALSE.", call. = FALSE)
  }
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  bom <- .cjk_leading_bom(x)
  x <- .cjk_strip_bom(x, bom)
  w <- .CJK_COLLAPSIBLE
  sd <- .CJK_SPACE_DISCARDING
  out <- .cjk_stri(stringi::stri_replace_all_regex(
    x, paste0("^", w, "+|", w, "+$"), ""))
  has_break <- if (breaks_only) paste0("(?=", w, "*", .CJK_BREAK, ")") else ""
  out <- stringi::stri_replace_all_regex(
    out, c(paste0("(?<=", sd, ")", has_break, w, "+(?=", sd, ")"),
           paste0("(?<=\\u200B)", has_break, w, "+"),
           paste0(has_break, w, "+(?=\\u200B)"),
           paste0(w, "+")),
    c("", "", "", " "), vectorize_all = FALSE)
  .cjk_restore_bom(out, bom)
}


# Ideographs for inter-script spacing (CSS Text Level 4, section 8.4.1):
# kana from U+3041 to U+30FF, the CJK strokes and katakana extensions, and
# letters and numbers with the Han script extension. Punctuation is left
# out, though CSS's wording would take in the CJK punctuation that lists
# Han among its scripts: a fullwidth comma already carries its own space.
# Halfwidth katakana is added, which CSS's list omits by its code point
# range rather than by intent.
.CJK_AUTOSPACE_IDEO <- paste0(
  "[[\\u3041-\\u30FF\\u31C0-\\u31FF\\uFF66-\\uFF9F]",
  "[\\p{scx=Hani}&&[\\p{L}\\p{N}]]-[\\p{P}\\p{S}]]"
)
.CJK_AUTOSPACE_ALNUM <- paste0(
  "[[\\p{L}\\p{Nd}]-[\\u3041-\\u30FF\\u31C0-\\u31FF\\uFF66-\\uFF9F]",
  "-[\\p{scx=Hani}]-[\\p{ea=W}\\p{ea=F}]-[\\p{Hangul}]]"
)


#' Put spaces between CJK and Latin text
#'
#' `cjk_autospace()` inserts a space wherever a Han or kana character touches
#' a Latin letter or a digit with nothing between them, so a Chinese
#' sentence with an English word in it reads as the house styles of most
#' Chinese publishers write it.
#'
#' @details
#' Chinese and Japanese typesetting puts a gap between an ideograph and an
#' adjacent Latin letter or digit; in plain text that gap is a space, and
#' text typed without it reads cramped and segments badly. The W3C's
#' `text-autospace` property in CSS Text Level 4 defines where the gap goes,
#' and this follows its classes:
#'
#' * an *ideograph* is a kana letter or a letter or number with the Han
#'   script extension: Han, U+3005, U+3007, the prolonged sound mark;
#' * the other side is a letter that is neither an ideograph, nor East Asian
#'   Wide or Fullwidth, nor Hangul, or a decimal digit that is not
#'   fullwidth. Combining marks go with the character before them, so a
#'   variation selector stays on its ideograph and an accent on its letter.
#'
#' A space goes between the two only where they are directly adjacent. A
#' character already between them, a space, a bracket or a quotation mark,
#' means no space is added, so running the function twice changes nothing.
#' Two departures from the letter of CSS: CJK punctuation is never treated
#' as an ideograph, because a fullwidth comma or full stop already carries
#' its own space; and halfwidth katakana counts as kana.
#'
#' Hangul gets no space: Korean already writes spaces between words, and
#' what touches Hangul is usually a particle attached to a Latin word.
#' Symbols such as `%` and `$` are not letters, so `"50%"` keeps its
#' percent sign against the number while the number is spaced from the
#' Han before it.
#'
#' @inheritParams has_cjk
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @references W3C, *CSS Text Module Level 4*, section 8.4,
#'   <https://www.w3.org/TR/css-text-4/>.
#' @seealso [cjk_squish()] for collapsing whitespace.
#' @examples
#' # "I use R and Python for data analysis, accuracy 95%"
#' cjk_autospace(paste0("\u6211\u7528R\u548cPython\u505a\u6570\u636e",
#'                      "\u5206\u6790\uff0c\u51c6\u786e\u7387\u4e3a95%"))
#'
#' # Japanese, and a string that already has its spaces
#' cjk_autospace("iPhone\u3092\u8cb7\u3063\u305f")
#' cjk_autospace("\u4f7f\u7528 R \u8a9e\u8a00")
#' @export
cjk_autospace <- function(x) {
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  bom <- .cjk_leading_bom(x)
  x <- .cjk_strip_bom(x, bom)
  i <- .CJK_AUTOSPACE_IDEO
  a <- .CJK_AUTOSPACE_ALNUM
  # Marks belong to the character before them (a variation selector to its
  # ideograph, an accent to its letter), so the space goes after them, and
  # never between a character and its own mark.
  m <- "\\p{M}{0,8}"
  out <- .cjk_stri(stringi::stri_replace_all_regex(
    x, paste0("(?<=", i, m, ")(?=", a, ")|(?<=", a, m, ")(?=", i, ")"),
    " "))
  .cjk_restore_bom(out, bom)
}


#' Extract runs of CJK text
#'
#' `cjk_extract()` returns, for each string, the runs of consecutive
#' characters that belong to the scripts asked for: every stretch of Han, or
#' of katakana, or of any CJK at all.
#'
#' @details
#' Scripts are the labels of [cjk_blocks()], so the definition is the same
#' one every other verb here uses: `"han"`, `"hiragana"`, `"katakana"`,
#' `"hangul"`, `"bopomofo"`, `"kanbun"`, `"punctuation"` and `"fullwidth"`,
#' plus `"kana"` as shorthand for the two syllabaries. With `script = NULL`
#' every CJK character counts, punctuation and fullwidth forms included.
#' Characters of any of the named scripts join one run, so
#' `script = c("han", "kana")` keeps a Japanese word of kanji and okurigana
#' together.
#'
#' Pulling out the katakana runs of Japanese text is the classic way to list
#' its loanwords and foreign names. The prolonged sound mark U+30FC and the
#' middle dot U+30FB sit in the Katakana block, so a long vowel and a
#' two-part name stay in one run.
#'
#' @inheritParams has_cjk
#' @param script Which scripts to extract: `NULL` for all CJK, or one or
#'   more of the labels above.
#'
#' @return A list the same length as `x`, each element a character vector of
#'   runs in order. `NA` gives `NA_character_`; a string with no matching
#'   characters gives `character(0)`.
#' @seealso [cjk_script()] for the dominant script, [cjk_char_counts()] for
#'   single characters.
#' @examples
#' x <- paste0("\u30b8\u30e7\u30f3\u30fb\u30b9\u30df\u30b9\u306f",
#'             "\u30b3\u30fc\u30d2\u30fc\u304c\u597d\u304d")
#' cjk_extract(x, "katakana")
#' cjk_extract(x, "han")
#' cjk_extract("R \u3068 Python \u3067 NLP", NULL)
#' @export
cjk_extract <- function(x, script = NULL) {
  labels <- c("han", "hiragana", "katakana", "hangul", "bopomofo", "kanbun",
              "punctuation", "fullwidth")
  if (!is.null(script)) {
    if (!is.character(script) || !length(script) || anyNA(script) ||
        !all(script %in% c(labels, "kana"))) {
      stop("`script` must be NULL or one or more of ",
           paste0("\"", c(labels, "kana"), "\"", collapse = ", "), ".",
           call. = FALSE)
    }
    script <- unique(c(setdiff(script, "kana"),
                       if ("kana" %in% script) c("hiragana", "katakana")))
  } else {
    script <- labels
  }
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(list())
  }
  lapply(.cjk_codepoints(x), function(cp) {
    if (is.null(cp)) {
      return(NA_character_)
    }
    keep <- .cjk_scripts_of(cp) %in% script
    if (!any(keep)) {
      return(character(0))
    }
    r <- rle(keep)
    ends <- cumsum(r$lengths)
    starts <- ends - r$lengths + 1L
    on <- which(r$values)
    stringi::stri_enc_fromutf32(lapply(on, function(k) {
      cp[starts[[k]]:ends[[k]]]
    }))
  })
}


#' Remove or extract ruby annotations
#'
#' `cjk_strip_ruby()` removes the reading aids (ruby, *furigana*) that
#' Japanese text marks up over its kanji, keeping either the text or the
#' readings. It understands the notation of Aozora Bunko, the largest corpus
#' of Japanese public-domain literature, and HTML `<ruby>` markup.
#'
#' @details
#' Aozora Bunko writes ruby in double angle brackets after the text it
#' annotates. Without a marker, the annotated text is the run of characters
#' of one kind just before the brackets: kanji (with U+3005, U+3006, U+3007,
#' U+30F6 and U+4EDD, which Aozora counts as kanji), hiragana, katakana or
#' Latin letters. A vertical bar, U+FF5C or `|`, marks where the annotated
#' text begins when it mixes kinds. These are the rules of Aozora Bunko's
#' annotation manual. Its editorial notes, in fullwidth square brackets
#' opening with U+FF03, are removed too when `notes = TRUE`, the default;
#' the U+203B placeholder Aozora writes for a character outside JIS is kept
#' where it stands.
#'
#' HTML ruby is `<ruby>base<rt>reading</rt></ruby>`, optionally with `<rb>`
#' and `<rp>` elements, and is handled the same way.
#'
#' Do not run this on Chinese: Chinese uses the same double angle brackets,
#' U+300A and U+300B, as quotation marks around titles, and they would be
#' taken for ruby.
#'
#' @inheritParams has_cjk
#' @param keep `"base"`, the default, keeps the annotated text and drops the
#'   readings; `"ruby"` puts each reading in place of the text it annotates.
#' @param notes Also remove Aozora's bracketed editorial notes. Defaults to
#'   `TRUE`.
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @references Aozora Bunko, *Annotation manual*,
#'   <https://www.aozora.gr.jp/annotation/>.
#' @seealso [cjk_squish()], the usual next step for text from a corpus.
#' @examples
#' # Aozora notation: one kind of character, and a mixed run with a bar
#' x <- paste0("\u9752\u7a7a\u6587\u5eab\u300a\u3042\u304a\u305e\u3089",
#'             "\u3076\u3093\u3053\u300b")
#' cjk_strip_ruby(x)
#' cjk_strip_ruby(x, keep = "ruby")
#' bar <- paste0("\u9727\u306e\uff5c\u30ed\u30f3\u30c9\u30f3\u8b66\u8996",
#'               "\u5e81\u300a\u30b9\u30b3\u30c3\u30c8\u30e9\u30f3\u30c9",
#'               "\u30e4\u30fc\u30c9\u300b")
#' cjk_strip_ruby(bar)
#'
#' # HTML
#' cjk_strip_ruby("<ruby>\u6f22\u5b57<rt>\u304b\u3093\u3058</rt></ruby>",
#'                keep = "ruby")
#' @export
cjk_strip_ruby <- function(x, keep = c("base", "ruby"), notes = TRUE) {
  keep <- .cjk_arg_match(keep, c("base", "ruby"), "keep")
  if (!is.logical(notes) || length(notes) != 1L || is.na(notes)) {
    stop("`notes` must be TRUE or FALSE.", call. = FALSE)
  }
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  out <- x
  ok <- !is.na(x)
  out[ok] <- vapply(x[ok], .cjk_strip_ruby_one, character(1), keep = keep,
                    notes = notes, USE.NAMES = FALSE)
  out
}

.cjk_strip_ruby_one <- function(s, keep, notes) {
  # HTML first, one <ruby> element at a time: <rp> holds fallback brackets
  # and is always dropped, <rt> holds the reading, and the rest is the base.
  if (grepl("<ruby", s, fixed = TRUE)) {
    m <- gregexpr("<ruby[^>]*>.*?</ruby>", s, perl = TRUE)
    regmatches(s, m) <- list(vapply(regmatches(s, m)[[1L]], function(el) {
      el <- gsub("<rp[^>]*>.*?</rp>", "", el, perl = TRUE)
      if (keep == "base") {
        el <- gsub("<rt[^>]*>.*?</rt>", "", el, perl = TRUE)
      } else {
        rt <- regmatches(el, gregexpr("<rt[^>]*>.*?</rt>", el, perl = TRUE))[[1L]]
        el <- paste(rt, collapse = "")
      }
      gsub("<[^>]+>", "", el)
    }, character(1), USE.NAMES = FALSE))
  }
  cp <- utf8ToInt(s)
  open <- 0x300AL
  close <- 0x300BL
  if (!any(cp == open)) {
    return(if (notes) .cjk_drop_aozora_notes(s) else s)
  }
  # Gaiji annotations count as one kanji; hide each behind a private-use
  # code point while the bases are found.
  gaiji <- regmatches(s, gregexpr("\u203b\uff3b\uff03[^\uff3d]*\uff3d", s))[[1L]]
  if (length(gaiji)) {
    for (k in seq_along(gaiji)) {
      s <- sub(gaiji[[k]], intToUtf8(0xF0000L + k), s, fixed = TRUE)
    }
    cp <- utf8ToInt(s)
  }
  kind <- .cjk_aozora_kind(cp)
  res <- integer(0)
  i <- 1L
  n <- length(cp)
  seg_start <- 1L
  while (i <= n) {
    if (cp[[i]] == open) {
      j <- i + 1L
      while (j <= n && cp[[j]] != close) j <- j + 1L
      if (j > n) break
      ruby <- if (j > i + 1L) cp[(i + 1L):(j - 1L)] else integer(0)
      pre <- if (i > seg_start) cp[seg_start:(i - 1L)] else integer(0)
      bar <- which(pre %in% c(0xFF5CL, 0x7CL))
      if (length(bar)) {
        b <- bar[[length(bar)]]
        before <- pre[seq_len(b - 1L)]
        base <- pre[-seq_len(b)]
      } else if (length(pre)) {
        pk <- kind[seg_start:(i - 1L)]
        k <- length(pre)
        while (k > 1L && pk[[k - 1L]] == pk[[length(pre)]] &&
               !is.na(pk[[k - 1L]])) {
          k <- k - 1L
        }
        if (is.na(pk[[length(pre)]])) k <- length(pre) + 1L
        before <- pre[seq_len(k - 1L)]
        base <- if (k <= length(pre)) pre[k:length(pre)] else integer(0)
      } else {
        before <- integer(0)
        base <- integer(0)
      }
      res <- c(res, before, if (keep == "base") base else ruby)
      i <- j + 1L
      seg_start <- i
    } else {
      i <- i + 1L
    }
  }
  if (seg_start <= n) res <- c(res, cp[seg_start:n])
  out <- intToUtf8(res)
  if (length(gaiji)) {
    for (k in seq_along(gaiji)) {
      out <- sub(intToUtf8(0xF0000L + k), gaiji[[k]], out, fixed = TRUE)
    }
  }
  if (notes) .cjk_drop_aozora_notes(out) else out
}

# Aozora's character kinds for finding an unmarked ruby base: kanji (with
# the five characters it counts as kanji, and the hidden gaiji), hiragana,
# katakana, Latin letters; NA for anything else, which ends a base.
.cjk_aozora_kind <- function(cp) {
  sc <- .cjk_scripts_of(cp)
  kind <- rep(NA_character_, length(cp))
  kind[sc %in% "han" | cp %in% c(0x3005L, 0x3006L, 0x3007L, 0x30F6L) |
         cp >= 0xF0001L] <- "kanji"
  kind[sc %in% "hiragana"] <- "hiragana"
  kind[sc %in% "katakana" & cp != 0x30F6L & cp != 0x30FBL] <- "katakana"
  latin <- (cp >= 0x41L & cp <= 0x5AL) | (cp >= 0x61L & cp <= 0x7AL) |
    (cp >= 0xFF21L & cp <= 0xFF3AL) | (cp >= 0xFF41L & cp <= 0xFF5AL)
  kind[latin] <- "latin"
  kind
}

.cjk_drop_aozora_notes <- function(s) {
  # an editorial note is [# ... ] in fullwidth brackets; the U+203B gaiji
  # placeholder before one is kept, since it marks a character
  gsub("\uff3b\uff03[^\uff3d]*\uff3d", "", s)
}


#' Write out iteration marks
#'
#' `cjk_expand_iteration()` replaces the marks that repeat the character
#' before them with that character: U+6642 U+3005 ("sometimes") becomes
#' U+6642 U+6642, and U+3044 U+3059 U+309E becomes U+3044 U+3059 U+305A.
#'
#' @details
#' Japanese writes a repeated character with a mark rather than twice. The
#' marks written out are U+3005 for kanji, with U+303B, its vertical-text
#' form; U+309D and U+309E for hiragana; and U+30FD and U+30FE for katakana,
#' the second of each kana pair repeating the character with a voiced mark.
#' Writing them out lets the two spellings of a word match: a search for
#' U+4EBA U+4EBA finds U+4EBA U+3005. The vertical kana repeat marks U+3031
#' and U+3032, which repeat a whole word rather than one character, are left
#' as they are.
#'
#' Two kanji marks in a row repeat the two characters before them, as
#' U+90E8 U+5206 U+3005 U+3005 ("part by part") is U+90E8 U+5206 U+90E8
#' U+5206. A kana mark after a voiced kana repeats it unvoiced, and the
#' voiced mark voices it again, which is how U+3059 U+309E reads as *suzu*.
#' A mark with nothing before it to repeat is left as it is.
#'
#' @inheritParams has_cjk
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @seealso [cjk_normalize()] for Unicode normalisation, which leaves these
#'   marks alone.
#' @examples
#' # "people", "sometimes", "Isuzu", and a doubled mark
#' cjk_expand_iteration(c("\u4eba\u3005", "\u6642\u3005", "\u3044\u3059\u309e",
#'                        "\u90e8\u5206\u3005\u3005"))
#' @export
cjk_expand_iteration <- function(x) {
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  cps <- .cjk_codepoints(x)
  vm <- .cjk_voiced_map()
  plain <- c(vm$from, vm$from - 0x60L)
  voiced <- c(vm$to, vm$to - 0x60L)
  out <- stringi::stri_enc_fromutf32(lapply(cps, function(cp) {
    if (is.null(cp)) {
      return(NULL)
    }
    kanji <- which(cp %in% c(0x3005L, 0x303BL))
    if (length(kanji)) {
      # a pair of marks repeats the pair before it
      i <- 1L
      while (i <= length(kanji)) {
        k <- kanji[[i]]
        if (i < length(kanji) && kanji[[i + 1L]] == k + 1L && k > 2L &&
            !(cp[[k - 1L]] %in% c(0x3005L, 0x303BL))) {
          cp[[k]] <- cp[[k - 2L]]
          cp[[k + 1L]] <- cp[[k - 1L]]
          i <- i + 2L
        } else {
          if (k > 1L) cp[[k]] <- cp[[k - 1L]]
          i <- i + 1L
        }
      }
    }
    kana <- which(cp %in% c(0x309DL, 0x309EL, 0x30FDL, 0x30FEL))
    for (k in kana) {
      if (k == 1L) next
      prev <- cp[[k - 1L]]
      base <- if (prev %in% voiced) plain[match(prev, voiced)] else prev
      if (cp[[k]] %in% c(0x309EL, 0x30FEL)) {
        if (base %in% plain) cp[[k]] <- voiced[match(base, plain)]
      } else {
        cp[[k]] <- base
      }
    }
    cp
  }))
  out[vapply(cps, is.null, logical(1))] <- NA_character_
  out
}
