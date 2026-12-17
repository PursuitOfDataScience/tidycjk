# Character-level facts about Han ideographs, from the Unihan database.
#
# Everything here reads `unihan`, the list data-raw/unihan.R builds from one
# pinned Unihan release and saves to R/sysdata.rda. Nothing in it is
# hand-written. Each sparse field is a pair of parallel vectors, `cp` (sorted
# code points) and `value`, so a lookup is one match() over a whole corpus,
# the same once-per-vector shape .cjk_block_index() has.

.cjk_unihan_field <- function(cp, field, what = "value") {
  f <- unihan[[field]]
  f[[what]][match(cp, f$cp)]
}

# One code point per element, or NA. Shared by the verbs whose unit is a
# single character, so the refusal reads the same in all of them.
.cjk_single_codepoints <- function(x, name = "x") {
  cps <- .cjk_codepoints(x)
  n <- lengths(cps)
  present <- !vapply(cps, is.null, logical(1))
  bad <- which(present & n != 1L)
  if (length(bad)) {
    i <- bad[[1L]]
    stop("`", name, "` must hold one character per element: element ", i,
         " has ", n[[i]], ". Split text into characters first: ",
         "unlist(cjk_ngrams(x, 1)) gives one per element, and so does the ",
         "`char` column of cjk_char_counts().", call. = FALSE)
  }
  out <- rep(NA_integer_, length(cps))
  out[present] <- vapply(cps[present], `[[`, integer(1), 1L)
  out
}

# The KangXi radical as the ideograph written with it alone, simplified
# forms included: radical 120 is U+7CF8 and 120' is U+7E9F. From
# CJKRadicals.txt, so a simplified radical is not reported as its
# traditional parent.
.cjk_radical_char <- function(radical, simplified) {
  key <- paste0(radical, strrep("'", simplified))
  out <- unihan$radicals$ideograph[match(key, unihan$radicals$number)]
  out[is.na(radical)] <- NA_character_
  out
}


#' Look up Han characters in the Unihan database
#'
#' `cjk_han_info()` returns one row per character with what the Unicode Han
#' database records about it: its radical and stroke counts, its readings in
#' Mandarin, Cantonese, Korean, Japanese and Vietnamese, an English
#' definition, its simplified and traditional counterparts, and which
#' national character lists include it.
#'
#' @details
#' The data is Unihan 18.0.0, bundled with the package, so the lookup needs no
#' network and gives the same answer on every machine. Each column is one
#' Unihan field, reshaped but not edited:
#'
#' * `radical`, `radical_char`, `residual_strokes`: the KangXi radical number
#'   (1 to 214), the radical written as an ideograph, and the strokes left
#'   over once the radical is counted, all from `kRSUnicode`. A simplified
#'   radical is reported as its simplified form, so U+7EA2 has radical 120
#'   and `radical_char` U+7E9F rather than U+7CF8. Where `kRSUnicode` gives
#'   two analyses, the first is used.
#' * `total_strokes`: `kTotalStrokes`, by the IRG's stroke-counting
#'   conventions.
#' * `mandarin`: `kMandarin`, the customary pinyin with tone marks. Where it
#'   holds two readings, separated by a space, the first is preferred in
#'   mainland China and the second in Taiwan.
#' * `cantonese`: `kCantonese`, in Jyutping.
#' * `korean`: the Hangul readings from `kHangul`, without their source tags.
#' * `japanese_on` and `japanese_kun`: the readings from `kJapanese`, split
#'   by script: katakana readings are on'yomi and hiragana readings kun'yomi,
#'   as UAX #38 describes them.
#' * `vietnamese`: `kVietnamese`, in the Vietnamese alphabet.
#' * `definition`: `kDefinition`, a short English gloss.
#' * `simplified` and `traditional`: `kSimplifiedVariant` and
#'   `kTraditionalVariant`, as characters. A character used unchanged in both
#'   standards has `NA` in both; U+540E lists itself among its traditional
#'   forms because it is its own traditional form in one sense and U+5F8C in
#'   another.
#' * `japanese_new` and `japanese_old`: `kJapaneseNewVariant` and
#'   `kJapaneseOldVariant`, the post-war shinjitai form of an old character
#'   and the pre-war kyujitai form of a new one. See [to_shinjitai()].
#' * `tgh_level`: the level, 1 to 3, of the 2013 Table of General Standard
#'   Chinese Characters (`kTGH`), whose 8,105 characters are 3,500 in level
#'   1, 3,000 in level 2 and 1,605 in level 3.
#' * `joyo`, `jinmeiyo`: membership of the Japanese Joyo Kanji list (2,136
#'   characters for general use) and the Jinmeiyo list (for personal names),
#'   from `kJoyoKanji` and `kJinmeiyoKanji`. `joyo` is also `TRUE` for the
#'   four JIS X 0208 forms that Unihan records as standing in for a Joyo
#'   character, U+53F1 for U+20B9F among them.
#' * `korean_education`: membership of the 1,800 basic Hanja for education
#'   in South Korea (`kKoreanEducationHanja`).
#' * `hk_grade`: the Hong Kong school grade, 1 to 6, by which a pupil is
#'   expected to know the character (`kGradeLevel`).
#' * `core2020`: the regions whose standards put the character in Unihan
#'   Core 2020, the minimal set of ideographs for East Asia, as IRG source
#'   letters: G mainland China, H Hong Kong, J Japan, K South Korea, M Macao,
#'   P North Korea, T Taiwan. `NA` means outside the set.
#'
#' A character that is not a Han ideograph, or that Unihan says nothing about
#' for a field, has `NA` there; the four membership columns are `FALSE` for
#' it rather than `NA`, because "not on the list" is a definite answer.
#' Readings are listed in Unihan's order and are not ranked by frequency
#' beyond what the field definitions above say.
#'
#' The input is one character per element, which keeps the result one row per
#' element of `x` so it can be bound or joined back onto the data it came
#' from. A longer string is an error; split it first, or take the `char`
#' column of [cjk_char_counts()], which already holds one character per row.
#' An ideographic variation sequence is two code points, so drop the selector
#' with `cjk_normalize(drop_variation_selectors = TRUE)` before looking the
#' base character up.
#'
#' @param x A character vector holding one character per element. `NA` is
#'   allowed and gives a row of `NA`.
#'
#' @return A tibble with one row per element of `x` and columns `char`,
#'   `codepoint`, `radical`, `radical_char`, `residual_strokes`,
#'   `total_strokes`, `mandarin`, `cantonese`, `korean`, `japanese_on`,
#'   `japanese_kun`, `vietnamese`, `definition`, `simplified`,
#'   `traditional`, `japanese_new`, `japanese_old`, `tgh_level`, `joyo`,
#'   `jinmeiyo`, `korean_education`, `hk_grade` and `core2020`.
#' @references Unicode Standard Annex #38, *Unicode Han Database (Unihan)*,
#'   <https://www.unicode.org/reports/tr38/>.
#' @seealso [cjk_char_counts()] for the characters of a text column, to join
#'   this onto; [cjk_han_script()] for simplified against traditional;
#'   [to_shinjitai()] and [to_hangul()], which are built on the same data.
#' @examples
#' # U+4E2D "middle", U+5B78 "study" (traditional), U+5B66 (simplified)
#' info <- cjk_han_info(c("\u4e2d", "\u5b78", "\u5b66"))
#' info[, c("char", "radical", "total_strokes", "mandarin", "definition")]
#' info[, c("char", "simplified", "traditional", "japanese_new")]
#'
#' # readings in four languages
#' info[, c("char", "cantonese", "korean", "japanese_on", "japanese_kun")]
#'
#' # join onto a character frequency table
#' df <- data.frame(text = c("\u5b78\u7fd2", "\u5b66\u4e60"))
#' counts <- cjk_char_counts(df, text)
#' cbind(counts[, c("char", "n")],
#'       cjk_han_info(counts$char)[, c("tgh_level", "joyo")])
#' @export
cjk_han_info <- function(x) {
  x <- .cjk_as_text(x)
  cp <- .cjk_single_codepoints(x)
  rs <- match(cp, unihan$rs$cp)
  radical <- unihan$rs$radical[rs]
  present <- !is.na(cp)
  member <- function(field) {
    out <- !is.na(match(cp, unihan[[field]]$cp))
    out[!present] <- NA
    out
  }
  # The four JIS X 0208 stand-ins carry a code point rather than a year;
  # both they and the character each points at are Joyo.
  joyo <- member("joyo")
  tgh <- .cjk_unihan_field(cp, "tgh")
  tibble::tibble(
    char = x,
    codepoint = cp,
    radical = radical,
    radical_char = .cjk_radical_char(radical, unihan$rs$simplified[rs]),
    residual_strokes = unihan$rs$residual[rs],
    total_strokes = unihan$rs$total[rs],
    mandarin = .cjk_unihan_field(cp, "mandarin"),
    cantonese = .cjk_unihan_field(cp, "cantonese"),
    korean = .cjk_unihan_field(cp, "hangul"),
    japanese_on = .cjk_unihan_field(cp, "japanese_on"),
    japanese_kun = .cjk_unihan_field(cp, "japanese_kun"),
    vietnamese = .cjk_unihan_field(cp, "vietnamese"),
    definition = .cjk_unihan_field(cp, "definition"),
    simplified = .cjk_unihan_field(cp, "simplified"),
    traditional = .cjk_unihan_field(cp, "traditional"),
    japanese_new = .cjk_unihan_field(cp, "jp_new"),
    japanese_old = .cjk_unihan_field(cp, "jp_old"),
    tgh_level = as.integer(cut(tgh, c(0, 3500, 6500, 8105), labels = FALSE)),
    joyo = joyo,
    jinmeiyo = member("jinmeiyo"),
    korean_education = member("korean_education"),
    hk_grade = .cjk_unihan_field(cp, "hk_grade"),
    core2020 = .cjk_unihan_field(cp, "core2020")
  )
}


# Simplified-only and traditional-only ideographs, from the four cases
# UAX #38 section 3.7.1 sets out. A character with a kSimplifiedVariant and
# no kTraditionalVariant is used in traditional text only; the reverse is
# used in simplified text only. A character with both is used in both, as
# is one with neither. Built once per session and cached, like the block
# table.
.cjk_han_sets <- function() {
  cached <- .cjk_cache$han_sets
  if (!is.null(cached)) {
    return(cached)
  }
  sv <- unihan$simplified
  tv <- unihan$traditional
  self_listed <- function(f) {
    mapply(function(cp, v) intToUtf8(cp) %in% strsplit(v, " ", TRUE)[[1L]],
           f$cp, f$value)
  }
  out <- list(
    traditional = sv$cp[!(sv$cp %in% tv$cp) & !self_listed(sv)],
    simplified = tv$cp[!(tv$cp %in% sv$cp) & !self_listed(tv)]
  )
  .cjk_cache$han_sets <- out
  out
}


#' Is Chinese text written in simplified or traditional characters?
#'
#' `cjk_han_script()` reports, for each string, whether its Han characters
#' are simplified, traditional, compatible with both, or a mixture.
#'
#' @details
#' A character settles the question only if it belongs to one standard and
#' not the other. U+4EEC, the plural suffix, is simplified only: traditional
#' text writes U+5011. Most characters, U+4E2D among them, are written the
#' same way in both and settle nothing. The answer for a string is:
#'
#' * `"simplified"`: at least one simplified-only character and no
#'   traditional-only one.
#' * `"traditional"`: the reverse.
#' * `"both"`: Han characters, but none specific to either standard, so the
#'   text is valid as either.
#' * `"mixed"`: characters specific to each standard at once, as in text that
#'   has been converted carelessly or quotes the other standard.
#' * `NA`: no Han characters at all, and `NA` input.
#'
#' Which characters are specific to a standard comes from the
#' `kSimplifiedVariant` and `kTraditionalVariant` fields of Unihan 18.0.0, by
#' the rules in section 3.7.1 of UAX #38: a character with a simplified
#' variant and no traditional one is used in traditional text only, and the
#' reverse holds for simplified. A character listed among its own variants,
#' such as U+540E, is used in both. That is the same test the Python package
#' hanzidentifier applies with CC-CEDICT, made here against a versioned
#' Unicode source.
#'
#' # What it cannot see
#'
#' The test is by character, so it is blind to vocabulary: text in
#' traditional characters that uses mainland words is still `"traditional"`.
#' Japanese text is judged by the same two standards, which do not describe
#' it. Japanese shinjitai such as U+5E83 have no simplified or traditional
#' variant in Unihan and so count as compatible with both, while a kanji that
#' happens to be a traditional form, such as U+570B in a personal name, makes
#' a Japanese string look traditional. Use [cjk_detect_language()] first if
#' the corpus is not known to be Chinese.
#'
#' @inheritParams has_cjk
#'
#' @return A character vector the same length as `x`: `"simplified"`,
#'   `"traditional"`, `"both"`, `"mixed"` or `NA`.
#' @seealso [cjk_simplify()] and [cjk_traditionalize()] to convert,
#'   [cjk_han_info()] for the variants of one character.
#' @examples
#' # "we", simplified then traditional; "Chinese writing", the same in
#' # both; a string mixing the two standards; and no Han at all
#' cjk_han_script(c("\u6211\u4eec", "\u6211\u5011", "\u4e2d\u6587",
#'                  "\u4eec\u5011", "abc"))
#'
#' # conversion moves a string from one answer to the other
#' cjk_han_script(cjk_traditionalize("\u6211\u4eec"))
#' @export
cjk_han_script <- function(x) {
  cps <- .cjk_codepoints(x)
  if (length(cps) == 0L) {
    return(character(0))
  }
  sets <- .cjk_han_sets()
  # one pass over every code point of the input, then a count per string
  lens <- lengths(cps)
  cp <- unlist(cps, use.names = FALSE)
  sid <- rep(seq_along(cps), lens)
  han <- .cjk_scripts_of(cp) %in% "han"
  k <- length(cps)
  n_han <- tabulate(sid[han], nbins = k)
  trad <- tabulate(sid[han & cp %in% sets$traditional], nbins = k) > 0L
  simp <- tabulate(sid[han & cp %in% sets$simplified], nbins = k) > 0L
  out <- ifelse(trad & simp, "mixed", ifelse(trad, "traditional",
                ifelse(simp, "simplified", "both")))
  out[n_han == 0L] <- NA_character_
  out
}


# Map code points through a one-to-one table, leaving everything else as it
# was. Returns a character vector; NA stays NA.
.cjk_map_codepoints <- function(x, from, to) {
  cps <- .cjk_codepoints(x)
  out <- stringi::stri_enc_fromutf32(lapply(cps, function(cp) {
    if (is.null(cp)) {
      return(NULL)
    }
    i <- match(cp, from)
    hit <- !is.na(i)
    cp[hit] <- to[i[hit]]
    cp
  }))
  out[vapply(cps, is.null, logical(1))] <- NA_character_
  out
}

.cjk_jp_variant_table <- function(direction) {
  key <- paste0("jp_", direction)
  cached <- .cjk_cache[[key]]
  if (!is.null(cached)) {
    return(cached)
  }
  f <- if (direction == "new") unihan$jp_new else unihan$jp_old
  # kJapaneseOldVariant gives three old forms for U+5F01, one per sense;
  # a character with more than one is left alone rather than guessed at.
  single <- !grepl(" ", f$value, fixed = TRUE)
  tab <- list(from = f$cp[single],
              to = utf8ToInt(paste(f$value[single], collapse = "")))
  stopifnot(length(tab$from) == length(tab$to))
  .cjk_cache[[key]] <- tab
  tab
}


#' Convert between old and new Japanese character forms
#'
#' `to_shinjitai()` replaces the old (kyujitai) forms of kanji with the new
#' (shinjitai) forms Japan standardised in 1949; `to_kyujitai()` goes the
#' other way. Kana, Latin text and every other character are untouched.
#'
#' @details
#' Japan simplified several hundred kanji after the war, separately from and
#' differently to the simplification in mainland China: U+570B became
#' U+56FD in both, but U+5EE3 became U+5E83 in Japan and U+5E7F in China. Old
#' texts, many personal names and some shop signs keep the old forms, so a
#' search for the modern spelling misses them until they are folded.
#'
#' The pairs are Unihan's `kJapaneseNewVariant` and `kJapaneseOldVariant`,
#' new in Unicode 18.0: 364 old characters with a new form and 362 new
#' characters with an old one. They are one-to-one with a single exception.
#' U+5F01 replaced three different old characters, U+74E3, U+8FA8 and U+8FAF,
#' each with its own meaning, so `to_kyujitai()` cannot choose between them
#' and leaves U+5F01 as it is. `to_shinjitai()` folds all three.
#'
#' This is a character map, not a spelling reform. It changes the shape of a
#' character and nothing else: it does not restore historical kana usage,
#' and it does not touch the many old forms outside Unihan's list.
#'
#' A few old forms are CJK compatibility ideographs: the old form of U+8457
#' is U+FA5F. Unicode normalisation folds every compatibility ideograph back
#' to its unified form, so [cjk_normalize()] and [cjk_wrap()] undo that part
#' of `to_kyujitai()`.
#'
#' @inheritParams has_cjk
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @seealso [cjk_simplify()] for the Chinese simplification, which is a
#'   different reform; [cjk_han_info()], whose `japanese_new` and
#'   `japanese_old` columns hold the same pairs.
#' @examples
#' # "old character forms", written in old forms, then folded
#' to_shinjitai("\u820a\u5b57\u9ad4")
#'
#' # and back
#' to_kyujitai("\u65e7\u5b57\u4f53")
#'
#' # the Japanese and Chinese simplifications differ: U+5EE3 "wide"
#' c(japanese = to_shinjitai("\u5ee3"), chinese = cjk_simplify("\u5ee3"))
#' @export
to_shinjitai <- function(x) {
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  tab <- .cjk_jp_variant_table("new")
  .cjk_map_codepoints(x, tab$from, tab$to)
}

#' @rdname to_shinjitai
#' @export
to_kyujitai <- function(x) {
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  tab <- .cjk_jp_variant_table("old")
  .cjk_map_codepoints(x, tab$from, tab$to)
}
