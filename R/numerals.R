# CJK numerals: spelling numbers out, and reading them back.
#
# All three languages count in myriads. Above ten thousand the units step by
# four powers of ten (10^4, 10^8, 10^12, 10^16), not by three as English does,
# so a number is read as groups of four digits, each group spelled with the
# small units ten, hundred and thousand and followed by its big unit. Where
# the languages differ is in the small print: whether "one" is said before
# ten, hundred and thousand, whether a gap of zeros is read aloud, and where
# the spaces go.
#
# Japanese and Korean follow CLDR's spellout rules exactly, and the tests
# compare them with ICU's RuleBasedNumberFormat output. Chinese departs from
# CLDR in two places, deliberately, to follow the conventions taught and used
# in China; ?cjk_numerals sets both out.
#
# The tables are written as \u escapes, as everywhere in this package, and
# split into characters with utf8ToInt(), which reads the bytes whatever the
# session locale.

.cjk_chars <- function(s) intToUtf8(utf8ToInt(s), multiple = TRUE)

.cjk_numeral_spec <- function(language, style) {
  key <- paste(language, style)
  cached <- .cjk_cache[[paste0("numspec_", key)]]
  if (!is.null(cached)) {
    return(cached)
  }
  zh_big <- .cjk_chars("\u4e07\u4ebf\u5146\u4eac")       # 10^4 .. 10^16
  hant_big <- .cjk_chars("\u842c\u5104\u5146\u4eac")
  ja_big <- .cjk_chars("\u4e07\u5104\u5146\u4eac")
  small <- .cjk_chars("\u5341\u767e\u5343")             # 10, 100, 1000
  fin_small <- .cjk_chars("\u62fe\u4f70\u4edf")
  minus_ja <- "\u30de\u30a4\u30ca\u30b9"
  minus_ko <- "\ub9c8\uc774\ub108\uc2a4 "
  ko_digits <- .cjk_chars("\uc601\uc77c\uc774\uc0bc\uc0ac\uc624\uc721\uce60\ud314\uad6c")
  ko_small <- .cjk_chars("\uc2ed\ubc31\ucc9c")
  ko_big <- .cjk_chars("\ub9cc\uc5b5\uc870\uacbd")
  spec <- switch(key,
    "zh cardinal" = list(
      rule = "zh", digits = .cjk_chars("\u96f6\u4e00\u4e8c\u4e09\u56db\u4e94\u516d\u4e03\u516b\u4e5d"),
      small = small, big = zh_big, minus = "\u8d1f", point = "\u70b9"),
    "zh-Hant cardinal" = list(
      rule = "zh", digits = .cjk_chars("\u96f6\u4e00\u4e8c\u4e09\u56db\u4e94\u516d\u4e03\u516b\u4e5d"),
      small = small, big = hant_big, minus = "\u8ca0", point = "\u9ede"),
    "zh financial" = list(
      rule = "zh", head_one = TRUE,
      digits = .cjk_chars("\u96f6\u58f9\u8d30\u53c1\u8086\u4f0d\u9646\u67d2\u634c\u7396"),
      small = fin_small, big = zh_big, minus = "\u8d1f", point = "\u70b9"),
    "zh-Hant financial" = list(
      rule = "zh", head_one = TRUE,
      digits = .cjk_chars("\u96f6\u58f9\u8cb3\u53c3\u8086\u4f0d\u9678\u67d2\u634c\u7396"),
      small = fin_small, big = hant_big, minus = "\u8ca0", point = "\u9ede"),
    "ja cardinal" = list(
      rule = "ja", one_before = c(FALSE, FALSE, FALSE),
      digits = .cjk_chars("\u3007\u4e00\u4e8c\u4e09\u56db\u4e94\u516d\u4e03\u516b\u4e5d"),
      small = small, big = ja_big, minus = minus_ja, point = "\u30fb"),
    "ja financial" = list(
      rule = "ja", one_before = c(FALSE, TRUE, TRUE),
      digits = .cjk_chars("\u96f6\u58f1\u5f10\u53c2\u56db\u4f0d\u516d\u4e03\u516b\u4e5d"),
      small = .cjk_chars("\u62fe\u767e\u5343"), big = hant_big,
      minus = minus_ja, point = "\u70b9"),
    "ko cardinal" = list(
      rule = "ko", one_before = c(FALSE, FALSE, FALSE), spaced = TRUE,
      digits = ko_digits, small = ko_small, big = ko_big, minus = minus_ko,
      point = "\uc810"),
    "ko financial" = list(
      rule = "ko", one_before = c(TRUE, TRUE, TRUE), spaced = FALSE,
      one_before_man = TRUE, digits = ko_digits, small = ko_small,
      big = ko_big, minus = minus_ko, point = "\uc810"),
    "ko native" = list(
      rule = "ko-native", one_before = c(FALSE, FALSE, FALSE), spaced = TRUE,
      digits = ko_digits, small = ko_small, big = ko_big, minus = minus_ko,
      point = "\uc810",
      units = strsplit("\ud558\ub098 \ub458 \uc14b \ub137 \ub2e4\uc12f \uc5ec\uc12f \uc77c\uacf1 \uc5ec\ub35f \uc544\ud649", " ")[[1L]],
      tens = strsplit("\uc5f4 \uc2a4\ubb3c \uc11c\ub978 \ub9c8\ud754 \uc270 \uc608\uc21c \uc77c\ud754 \uc5ec\ub4e0 \uc544\ud754", " ")[[1L]]),
    NULL
  )
  if (is.null(spec)) {
    stop("`style = \"", style, "\"` is not available for `language = \"",
         language, "\"`: \"native\" numerals are Korean only.",
         call. = FALSE)
  }
  .cjk_cache[[paste0("numspec_", key)]] <- spec
  spec
}

# The digits of a number below 10,000 as four integers, thousands first.
.cjk_group_digits <- function(g) {
  c(g %/% 1000, (g %/% 100) %% 10, (g %/% 10) %% 10, g %% 10)
}

# Chinese. Each myriad group is read as a number below 10,000 followed by
# its big unit. A run of zeros between two non-zero digits, inside a group
# or across groups, is read as one zero; zeros at the end of a group are not
# read. A leading "one" before ten is dropped at the head of the number only
# (10 is ten, 110 is one hundred one ten), and kept in the financial style,
# where the head is written in full.
.cjk_spell_zh <- function(n, spec) {
  if (n == 0) {
    return(spec$digits[[1L]])
  }
  groups <- .cjk_myriad_groups(n)
  k <- length(groups)
  out <- character(0)
  started <- FALSE
  pending <- FALSE
  for (i in seq_len(k)) {
    g <- groups[[i]]
    if (g == 0) {
      pending <- pending || started
      next
    }
    d <- .cjk_group_digits(g)
    for (j in 1:4) {
      if (d[[j]] == 0) {
        pending <- pending || started
        next
      }
      if (pending) {
        out <- c(out, spec$digits[[1L]])
        pending <- FALSE
      }
      head_ten <- !started && j == 3L && d[[j]] == 1 && !isTRUE(spec$head_one)
      if (!head_ten) {
        out <- c(out, spec$digits[[d[[j]] + 1L]])
      }
      if (j < 4L) {
        out <- c(out, spec$small[[4L - j]])
      }
      started <- TRUE
    }
    # Zeros at the end of a group are not read: 103,000 is ten-wan
    # three-thousand, with no zero after the wan.
    pending <- FALSE
    if (i < k) {
      out <- c(out, spec$big[[k - i]])
    }
  }
  paste(out, collapse = "")
}

# Myriad groups of a non-negative whole number, most significant first.
.cjk_myriad_groups <- function(n) {
  groups <- numeric(0)
  while (n > 0) {
    groups <- c(n %% 10000, groups)
    n <- n %/% 10000
  }
  groups
}

# Japanese and Korean. No zero is read anywhere; "one" before ten, hundred
# and thousand is dropped or kept per style; a big unit is always preceded
# by its multiplier, except that Korean says man for 10,000 and not il-man.
# Korean puts a space after each big unit that is followed by more, which
# is its orthography (the Hangul Orthography, article 44, spaces numbers at
# each myriad).
.cjk_spell_group_jako <- function(g, spec) {
  d <- .cjk_group_digits(g)
  out <- character(0)
  for (j in 1:3) {
    if (d[[j]] == 0) next
    if (d[[j]] != 1 || spec$one_before[[4L - j]]) {
      out <- c(out, spec$digits[[d[[j]] + 1L]])
    }
    out <- c(out, spec$small[[4L - j]])
  }
  if (d[[4L]] != 0) out <- c(out, spec$digits[[d[[4L]] + 1L]])
  paste(out, collapse = "")
}

.cjk_spell_jako <- function(n, spec) {
  if (n == 0) {
    return(spec$digits[[1L]])
  }
  if (identical(spec$rule, "ko-native") && n < 100) {
    tens <- n %/% 10
    unit <- n %% 10
    return(paste0(if (tens > 0) spec$tens[[tens]] else "",
                  if (unit > 0) spec$units[[unit]] else ""))
  }
  groups <- .cjk_myriad_groups(n)
  k <- length(groups)
  # Korean says man, not il-man, for exactly one myriad; the financial
  # style writes the il.
  bare_man <- spec$rule %in% c("ko", "ko-native") &&
    !isTRUE(spec$one_before_man)
  parts <- character(0)
  for (i in seq_len(k)) {
    g <- groups[[i]]
    if (g == 0) next
    level <- k - i
    word <- if (level == 0L) {
      .cjk_spell_group_jako(g, spec)
    } else if (g == 1 && level == 1L && bare_man) {
      ""
    } else if (g == 1) {
      spec$digits[[2L]]
    } else {
      .cjk_spell_group_jako(g, spec)
    }
    parts <- c(parts, paste0(word, if (level > 0L) spec$big[[level]] else ""))
  }
  paste(parts, collapse = if (isTRUE(spec$spaced)) " " else "")
}


#' Spell numbers out as CJK numerals
#'
#' `cjk_numerals()` writes numbers the way Chinese, Japanese and Korean write
#' them in words: 12345 becomes U+4E00 U+4E07 U+4E8C U+5343 U+4E09 U+767E
#' U+56DB U+5341 U+4E94 in Chinese and Japanese, and the Hangul *man
#' icheon-sambaek-sasibo* in Korean.
#'
#' @details
#' All three languages group digits in fours. 10,000 is one unit, U+4E07
#' (*wan*, *man*, *man*), 10^8 the next (U+4EBF, U+5104, Hangul *eok*), then
#' 10^12 and 10^16. Within a group the units are ten, hundred and thousand.
#'
#' # Styles
#'
#' * `"cardinal"`, the default: ordinary numerals.
#' * `"financial"`: the anti-fraud forms used on cheques and contracts in
#'   Chinese and Japanese, where a stroke cannot turn one digit into another:
#'   U+58F9 for one rather than U+4E00. In Korean it writes *il* before every
#'   unit, the form used in amounts.
#' * `"digits"`: digit by digit, the way years are written,
#'   U+4E8C U+3007 U+4E8C U+516D for 2026. Korean uses *gong* for zero here, as
#'   in a telephone number.
#' * `"native"`: native Korean numerals, *hana*, *dul*, *set*, up to 99,
#'   then Sino-Korean as Korean itself does. Korean only.
#'
#' # Conventions, and where they come from
#'
#' Japanese and Korean follow the CLDR spellout rules, the data behind ICU's
#' `RuleBasedNumberFormat`, and agree with ICU's output: Japanese drops "one"
#' before ten, hundred and thousand (10,000,000 is U+5343 U+4E07) and reads
#' no zeros; Korean likewise, says *man* rather than *il-man* for 10,000,
#' and puts a space after each myriad, as its orthography requires. One
#' detail differs from CLDR, to follow Korean orthography: native numerals
#' from eleven to nineteen are written as one word (*yeolhana*, where CLDR
#' writes *yeol hana*).
#'
#' Chinese follows the reading rules taught in Chinese schools, which CLDR
#' only approximates. A run of zeros between non-zero digits is read as one
#' U+96F6, *across* myriad groups as well as inside them, and zeros at the end
#' of a group are not read. So 100,010,000 is U+4E00 U+4EBF U+96F6 U+4E00
#' U+4E07, where ICU drops the zero. And `"financial"` writes the digit before
#' ten even at the head of the number, as the People's Bank of China's
#' examples for filling in bills do (100,000 is U+58F9 U+62FE U+4E07), where
#' ICU writes the bare unit. Everywhere else the output matches ICU's.
#'
#' Decimals are read digit by digit after the decimal word (U+70B9 in
#' Chinese, U+30FB in Japanese, as CLDR has it). Negative numbers take the
#' minus word.
#'
#' # Input
#'
#' `x` is numeric, or character holding plain decimal numbers such as
#' `"2026"` or `"-3.05"`. Character input keeps what a double cannot:
#' leading zeros, which `"digits"` spells, and trailing zeros after the
#' point. A double is written out to 15 significant digits first, which is
#' as far as one can be trusted, so 0.1 is read as 0.1. Integer parts must
#' be below 2^53 (about 9 x 10^15), beyond which a double no longer holds
#' every integer and the spelled number would be one the caller never had.
#'
#' @param x A numeric vector, or a character vector of decimal numbers.
#' @param language `"zh"` (simplified Chinese), `"zh-Hant"` (traditional
#'   Chinese), `"ja"` or `"ko"`.
#' @param style `"cardinal"`, `"financial"`, `"digits"` or `"native"`
#'   (Korean only). See Details.
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @references Unicode CLDR, *Rule-Based Number Format* data,
#'   <https://github.com/unicode-org/cldr/tree/main/common/rbnf>.
#' @seealso [cjk_parse_numerals()] for the reverse.
#' @examples
#' cjk_numerals(c(10, 110, 1015, 12345))
#' cjk_numerals(12345, language = "ja")
#' cjk_numerals(12345, language = "ko")
#'
#' # financial forms, and a year written digit by digit
#' cjk_numerals(107000, style = "financial")
#' cjk_numerals(2026, style = "digits")
#'
#' # decimals, negatives, and native Korean
#' cjk_numerals(c(3.14, -5), language = "zh-Hant")
#' cjk_numerals(c(3, 21), language = "ko", style = "native")
#' @export
cjk_numerals <- function(x, language = c("zh", "zh-Hant", "ja", "ko"),
                         style = c("cardinal", "financial", "digits",
                                   "native")) {
  language <- .cjk_arg_match(language, c("zh", "zh-Hant", "ja", "ko"),
                             "language")
  style <- .cjk_arg_match(style, c("cardinal", "financial", "digits",
                                   "native"), "style")
  if (style == "native" && language != "ko") {
    stop("`style = \"native\"` is Korean only; use `language = \"ko\"`.",
         call. = FALSE)
  }
  num <- .cjk_numeral_input(x)
  out <- rep(NA_character_, length(num$int))
  if (!length(out)) {
    return(character(0))
  }
  dig_spec <- .cjk_numeral_spec(language,
                                if (style == "digits") "cardinal" else style)
  digit_names <- dig_spec$digits
  if (style == "digits") {
    digit_names <- switch(language,
      zh = , "zh-Hant" = .cjk_chars("\u3007\u4e00\u4e8c\u4e09\u56db\u4e94\u516d\u4e03\u516b\u4e5d"),
      ja = dig_spec$digits,
      ko = c("\uacf5", dig_spec$digits[-1L])
    )
  }
  ok <- which(!is.na(num$int))
  for (i in ok) {
    int <- num$int[[i]]
    frac <- num$frac[[i]]
    if (style == "digits") {
      body <- paste(digit_names[utf8ToInt(int) - 47L], collapse = "")
    } else {
      n <- as.numeric(int)
      if (n >= 2^53) {
        stop("`x` must have an integer part below 2^53 for this style: ",
             "element ", i, " is ", num$text[[i]], ".", call. = FALSE)
      }
      spec_i <- dig_spec
      if (language == "ko" && style != "cardinal" && nzchar(frac)) {
        # CLDR reads a Korean native or financial number that has a
        # fraction in plain Sino-Korean
        spec_i <- .cjk_numeral_spec("ko", "cardinal")
      }
      body <- if (spec_i$rule == "zh") .cjk_spell_zh(n, spec_i) else
        .cjk_spell_jako(n, spec_i)
    }
    if (nzchar(frac)) {
      fd <- if (style == "digits") digit_names else dig_spec$digits
      body <- paste0(body, dig_spec$point,
                     paste(fd[utf8ToInt(frac) - 47L], collapse = ""))
    }
    out[[i]] <- if (num$negative[[i]]) paste0(dig_spec$minus, body) else body
  }
  out
}

# Validate and decompose `x` into sign, integer digits and fraction digits,
# as strings, so nothing is lost to floating point after this point.
.cjk_numeral_input <- function(x) {
  if (is.factor(x) || !(is.numeric(x) || is.character(x) ||
                          (is.logical(x) && all(is.na(x))))) {
    stop("`x` must be numeric, or character holding decimal numbers.",
         call. = FALSE)
  }
  n <- length(x)
  text <- rep(NA_character_, n)
  if (is.numeric(x)) {
    bad <- which(!is.na(x) & !is.finite(x))
    if (length(bad)) {
      stop("`x` must be finite: element ", bad[[1L]], " is ", x[[bad[[1L]]]],
           ".", call. = FALSE)
    }
    present <- which(!is.na(x))
    if (length(present)) {
      v <- x[present]
      if (any(abs(v) >= 2^53)) {
        i <- present[which(abs(v) >= 2^53)[[1L]]]
        stop("`x` must be below 2^53 in absolute value: element ", i,
             " is ", format(x[[i]]), ", which a double cannot hold ",
             "exactly.", call. = FALSE)
      }
      txt <- formatC(v, digits = 15, format = "fg", flag = "")
      txt <- trimws(txt)
      # formatC() switches to exponent notation for tiny numbers
      sci <- grepl("e", txt, fixed = TRUE)
      if (any(sci)) {
        txt[sci] <- sub("0+$", "", sub("\\.?0+$", "", format(
          v[sci], scientific = FALSE, digits = 15, trim = TRUE)))
      }
      text[present] <- txt
    }
  } else if (is.character(x)) {
    x <- .cjk_as_text(x)
    text <- trimws(x)
    present <- which(!is.na(text))
    bad <- present[!grepl("^[-+]?[0-9]+(\\.[0-9]+)?$", text[present])]
    if (length(bad)) {
      stop("`x` must hold plain decimal numbers such as \"2026\" or ",
           "\"-3.05\": element ", bad[[1L]], " is \"", x[[bad[[1L]]]],
           "\". Use cjk_parse_numerals() to read CJK numerals.",
           call. = FALSE)
    }
  }
  negative <- !is.na(text) & startsWith(text, "-")
  body <- sub("^[-+]", "", text)
  int <- sub("\\..*$", "", body)
  frac <- ifelse(grepl(".", body, fixed = TRUE), sub("^[^.]*\\.", "", body),
                 "")
  frac[is.na(body)] <- NA_character_
  # "-0" and "-0.0" have no sign worth reading
  zero <- !is.na(body) & !grepl("[1-9]", body)
  negative[zero] <- FALSE
  list(text = text, negative = negative, int = int, frac = frac)
}


# Reading numerals back.
#
# The value tables are Unihan's: every ideograph with a kPrimaryNumeric or
# kAccountingNumeric value, which covers the ordinary digits and units and
# the financial forms of all three languages, plus the four kOtherNumeric
# characters that ordinary text uses as numerals (U+4E24 and U+5169 for two,
# U+5EFF and U+5345 for twenty and thirty). The other kOtherNumeric entries
# are archaic, regional or radio codes, and reading U+62D0 ("turn") as seven
# would turn words into numbers. U+79ED is left out because Unihan gives it
# two values. U+3007, the ideographic zero, is not an ideograph and so not in
# Unihan; it is added by hand, as are the Sino-Korean numerals in Hangul.
.cjk_numeral_values <- function() {
  cached <- .cjk_cache$numeral_values
  if (!is.null(cached)) {
    return(cached)
  }
  num <- unihan$numeric
  keep <- num$kind %in% c("primary", "accounting") |
    num$cp %in% c(0x4E24L, 0x5169L, 0x5EFFL, 0x5345L)
  keep <- keep & num$cp != 0x79EDL
  cp <- c(num$cp[keep], 0x3007L,
          utf8ToInt("\uc601\uacf5\uc77c\uc774\uc0bc\uc0ac\uc624\uc721\uce60\ud314\uad6c\uc2ed\ubc31\ucc9c\ub9cc\uc5b5\uc870\uacbd"))
  value <- c(num$value[keep], 0,
             c(0, 0, 1:9, 10, 100, 1000, 1e4, 1e8, 1e12, 1e16))
  out <- list(cp = cp, value = value)
  .cjk_cache$numeral_values <- out
  out
}

# Native Korean numerals, read as one word: tens then units, either form.
# Words and values are parallel vectors, not a named vector: R translates
# the names written in a c(name = value) call to the session's native
# encoding when the code is parsed, so Hangul names come out mangled in a
# C locale and the lookup silently fails.
.CJK_NATIVE_TENS <- list(
  word = c("\uc5f4", "\uc2a4\ubb3c", "\uc2a4\ubb34", "\uc11c\ub978",
           "\ub9c8\ud754", "\uc270", "\uc608\uc21c", "\uc77c\ud754",
           "\uc5ec\ub4e0", "\uc544\ud754"),
  value = c(10, 20, 20, 30, 40, 50, 60, 70, 80, 90)
)
.CJK_NATIVE_UNITS <- list(
  word = c("\ud558\ub098", "\ud55c", "\ub458", "\ub450", "\uc14b",
           "\uc138", "\ub137", "\ub124", "\ub2e4\uc12f", "\uc5ec\uc12f",
           "\uc77c\uacf1", "\uc5ec\ub35f", "\uc544\ud649"),
  value = c(1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 7, 8, 9)
)

.cjk_parse_native_ko <- function(s) {
  tens <- .CJK_NATIVE_TENS
  units <- .CJK_NATIVE_UNITS
  s <- gsub("\\s+", "", s)
  hit <- which(startsWith(s, tens$word))
  v <- 0
  if (length(hit)) {
    hit <- hit[which.max(nchar(tens$word[hit]))]
    v <- tens$value[[hit]]
    s <- substring(s, nchar(tens$word[[hit]]) + 1L)
  }
  if (nzchar(s)) {
    u <- match(s, units$word)
    if (is.na(u)) {
      return(NA_real_)
    }
    v <- v + units$value[[u]]
  }
  if (v == 0) NA_real_ else v
}

# One numeral string, already trimmed, to a number or NA.
.cjk_parse_one <- function(s, tab) {
  sign <- 1
  minus <- "^(-|\u2212|\uff0d|\u8d1f|\u8ca0|\u30de\u30a4\u30ca\u30b9|\ub9c8\uc774\ub108\uc2a4)\\s*"
  if (grepl(minus, s, perl = TRUE)) {
    sign <- -1
    s <- sub(minus, "", s, perl = TRUE)
  }
  s <- sub("^[+\uff0b]", "", s)
  if (!nzchar(s)) {
    return(NA_real_)
  }
  # Fullwidth digits, points and commas to ASCII, on code points so the
  # session locale cannot matter, then drop the grouping commas between
  # digits.
  cp <- utf8ToInt(s)
  fw <- (cp >= 0xFF10L & cp <= 0xFF19L) | cp == 0xFF0EL | cp == 0xFF0CL
  cp[fw] <- cp[fw] - 0xFEE0L
  s <- intToUtf8(cp)
  s <- gsub("(?<=[0-9]),(?=[0-9]{3})", "", s, perl = TRUE)
  native <- .cjk_parse_native_ko(s)
  if (!is.na(native)) {
    return(sign * native)
  }
  # Korean writes spaces between myriads; nothing else may contain one.
  s <- gsub("(?<=\\S)\\s+(?=\\S)", "", s, perl = TRUE)
  # The decimal word ends the integer part; what follows is read digit by
  # digit. U+30FB is Japanese CLDR's decimal point. A full stop in the
  # middle of Arabic digits is an ordinary decimal point and is handled by
  # the token reader instead, so "1.5" before a unit stays one number.
  frac <- ""
  m <- regexpr("[\u70b9\u9ede\u30fb\uc810]", s)
  if (m > 0) {
    frac <- substring(s, m + 1L)
    s <- substring(s, 1L, m - 1L)
    if (!nzchar(frac)) return(NA_real_)
  }
  int <- .cjk_parse_integer(s, tab)
  if (is.na(int)) {
    return(NA_real_)
  }
  if (nzchar(frac)) {
    fcp <- utf8ToInt(frac)
    fv <- tab$value[match(fcp, tab$cp)]
    ascii <- fcp >= 0x30 & fcp <= 0x39
    fv[ascii] <- fcp[ascii] - 0x30
    if (anyNA(fv) || any(fv > 9)) {
      return(NA_real_)
    }
    int <- int + sum(fv * 10^-seq_along(fv))
  }
  sign * int
}

# The integer part: a run of digits read positionally, or digits and units
# read as myriad groups.
.cjk_parse_integer <- function(s, tab) {
  if (!nzchar(s)) {
    return(0)
  }
  cp <- utf8ToInt(s)
  # Arabic numbers, with any decimal fraction, are single tokens.
  tokens <- list()
  i <- 1L
  n <- length(cp)
  while (i <= n) {
    c1 <- cp[[i]]
    if (c1 >= 0x30 && c1 <= 0x39) {
      j <- i
      while (j < n && ((cp[[j + 1L]] >= 0x30 && cp[[j + 1L]] <= 0x39) ||
                       (cp[[j + 1L]] == 0x2E && j + 1L < n &&
                        cp[[j + 2L]] >= 0x30 && cp[[j + 2L]] <= 0x39))) {
        j <- j + 1L
      }
      tokens[[length(tokens) + 1L]] <- list(kind = "digits",
                                           value = as.numeric(intToUtf8(cp[i:j])),
                                           len = j - i + 1L)
      i <- j + 1L
      next
    }
    v <- tab$value[match(c1, tab$cp)]
    if (is.na(v)) {
      return(NA_real_)
    }
    kind <- if (v < 10) "digit" else if (v %in% c(20, 30, 40)) "tens" else
      if (v < 1e4) "small" else "big"
    tokens[[length(tokens) + 1L]] <- list(kind = kind, value = v, len = 1L)
    i <- i + 1L
  }
  kinds <- vapply(tokens, `[[`, character(1), "kind")
  if (all(kinds %in% c("digit", "digits")) &&
      any(kinds == "digit") && length(kinds) > 1L) {
    # A run of digit characters with no unit is positional: 2026 written
    # digit by digit. Mixed Arabic and CJK digits are not a numeral.
    if (any(kinds == "digits")) return(NA_real_)
    vals <- vapply(tokens, `[[`, numeric(1), "value")
    return(sum(vals * 10^rev(seq_along(vals) - 1L)))
  }
  total <- 0
  section <- 0
  pending <- NA_real_
  last_small <- Inf
  last_big <- Inf
  for (t in tokens) {
    if (t$kind %in% c("digit", "digits")) {
      if (!is.na(pending)) {
        # two numbers in a row: positional only inside a digit run, and a
        # zero digit between units marks a gap rather than a value
        if (t$kind == "digit" && pending == 0) {
          pending <- t$value
          next
        }
        if (t$kind == "digit" && t$value == 0) next
        return(NA_real_)
      }
      pending <- t$value
    } else if (t$kind == "tens") {
      if (!is.na(pending) && pending != 0) return(NA_real_)
      section <- section + t$value
      pending <- NA_real_
      last_small <- 10
    } else if (t$kind == "small") {
      if (t$value >= last_small) return(NA_real_)
      section <- section + (if (is.na(pending) || pending == 0) 1 else pending) *
        t$value
      pending <- NA_real_
      last_small <- t$value
    } else {
      v <- section + (if (is.na(pending)) 0 else pending)
      # A bare big unit means one of it at the start, and after a larger
      # unit (Korean writes il-eok man, one hundred million and one myriad,
      # with no il before man). After a smaller one it compounds instead:
      # U+4E07 U+4EBF is ten thousand times a hundred million.
      if (v == 0 && (total == 0 || t$value < last_big)) {
        v <- 1
      }
      if (v == 0) {
        total <- total * t$value
      } else if (t$value >= last_big) {
        # a unit larger than one already applied multiplies all of it
        total <- (total + v) * t$value
      } else {
        total <- total + v * t$value
      }
      last_big <- t$value
      section <- 0
      pending <- NA_real_
      last_small <- Inf
    }
  }
  total + section + (if (is.na(pending)) 0 else pending)
}


#' Read CJK numerals as numbers
#'
#' `cjk_parse_numerals()` turns numerals written in Chinese, Japanese or
#' Korean into numbers: U+4E09 U+5343 U+4E94 U+767E becomes 3500, the
#' financial U+58F9 U+4F70 becomes 100, U+4E8C U+3007 U+4E8C U+516D becomes
#' 2026 and the Korean *sam-cheon* becomes 3000.
#'
#' @details
#' Each element must be a numeral and nothing else, apart from surrounding
#' whitespace. That is deliberate: a numeral inside a sentence cannot be
#' found by character alone, because the same characters are words too.
#' U+4E00 is "one" and also starts the word for "together"; U+5341 U+5206
#' is "ten minutes" and also "very". Extract the numeral first, then read it.
#' An element that does not parse gives `NA` and a warning, as
#' `as.numeric()` does.
#'
#' What is read:
#'
#' * Digits and units in all three languages, including the myriad units
#'   up to 10^16, and numbers built from them however large.
#' * The financial forms of Chinese and Japanese, U+58F9 for one and so on,
#'   which is every character Unihan gives an accounting value.
#' * Digit-by-digit numerals, read positionally, with U+3007 or U+96F6 for
#'   zero: U+4E8C U+96F6 U+4E8C U+516D is 2026 as well.
#' * Arabic digits mixed with units, as Japanese and Chinese news write
#'   large numbers: `"1.5"` followed by U+4E07 is 15,000, and fullwidth
#'   digits and grouping commas are read too.
#' * Sino-Korean numerals in Hangul, with or without the spaces Korean puts
#'   between myriads, and native Korean numerals to 99 (*seumul-daseot*).
#' * A decimal part after U+70B9, U+9EDE, U+30FB or the Korean *jeom*, and
#'   a leading minus sign or minus word.
#'
#' Every string [cjk_numerals()] writes is read back to the number it came
#' from, in every language and style.
#'
#' # What is read literally
#'
#' Spoken Chinese shortens a round number by dropping its last unit: two
#' wan five, U+4E24 U+4E07 U+4E94, means 25,000. Read literally, the same
#' characters are 20,005, which is how Japanese reads such a string, and the
#' parser cannot tell the languages apart by the characters alone, so it
#' reads them literally. Write the last unit out when you mean the round
#' number.
#'
#' @param x A character vector of numerals.
#'
#' @return A numeric vector the same length as `x`. `NA` gives `NA`, and so
#'   does an element that is not a numeral, with a warning.
#' @seealso [cjk_numerals()] for the reverse, [to_halfwidth()] for fullwidth
#'   digits on their own.
#' @examples
#' # Chinese, financial, digit by digit, and Japanese with Arabic digits
#' cjk_parse_numerals(c("\u4e09\u5343\u4e94\u767e", "\u58f9\u4f70",
#'                      "\u4e8c\u3007\u4e8c\u516d", "1.5\u4e07"))
#'
#' # Korean, Sino-Korean and native
#' cjk_parse_numerals(c("\uc0bc\ucc9c", "\ub9cc \uc774\ucc9c",
#'                      "\uc2a4\ubb3c\ub2e4\uc12f"))
#'
#' # the round trip
#' n <- c(0, 7, 10, 1015, 100010000, 2^40)
#' cjk_parse_numerals(cjk_numerals(n, "ja")) == n
#'
#' # not a numeral: a warning and NA
#' cjk_parse_numerals("\u4e00\u7dd2")
#' @export
cjk_parse_numerals <- function(x) {
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(numeric(0))
  }
  tab <- .cjk_numeral_values()
  s <- trimws(x, whitespace = "[\\h\\v]")
  out <- vapply(s, function(e) {
    if (is.na(e)) NA_real_ else .cjk_parse_one(e, tab)
  }, numeric(1), USE.NAMES = FALSE)
  # The empty string is missing rather than malformed, as it is to
  # as.numeric(), so it gives NA without a warning.
  failed <- which(is.na(out) & !is.na(s) & nzchar(s))
  if (length(failed)) {
    warning(length(failed), " element(s) could not be read as numerals, ",
            "the first being element ", failed[[1L]], ", \"", x[[failed[[1L]]]],
            "\"; they are NA.", call. = FALSE)
  }
  out
}
