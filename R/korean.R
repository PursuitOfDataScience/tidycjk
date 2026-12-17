# Korean: initial consonants, particle choice, and Hanja read as Hangul.
#
# All three work on the syllable arithmetic in transliterate.R. A modern
# syllable is SBase + (L * 21 + V) * 28 + T, so its initial consonant (L)
# and final consonant (T) are integer division away, and no table of
# syllables is needed.

# Initial consonants L (0-18) as Hangul Compatibility Jamo, the letters a
# Korean keyboard types and a search box receives.
.CJK_CHOSEONG <- c(0x3131L, 0x3132L, 0x3134L, 0x3137L, 0x3138L, 0x3139L,
                   0x3141L, 0x3142L, 0x3143L, 0x3145L, 0x3146L, 0x3147L,
                   0x3148L, 0x3149L, 0x314AL, 0x314BL, 0x314CL, 0x314DL,
                   0x314EL)


#' Initial consonants of Hangul syllables
#'
#' `cjk_choseong()` replaces each Hangul syllable with its initial consonant,
#' so U+B300 U+D55C U+BBFC U+AD6D (*Daehanminguk*) becomes the four letters
#' U+3137 U+314E U+3141 U+3131. It is the key Korean search boxes match on,
#' where typing the initials of a word finds it.
#'
#' @details
#' The initials are returned as Hangul Compatibility Jamo (U+3131 to U+314E),
#' the letters a Korean keyboard produces, rather than as the conjoining jamo
#' [cjk_jamo()] uses, which would recombine with whatever follows them.
#' Everything that is not a precomposed Hangul syllable, spaces included, is
#' left as it was, so the result lines up with the input character for
#' character. A syllable's initial is found by arithmetic on its code point,
#' so all 11,172 modern syllables are covered and none is looked up.
#'
#' Text in decomposed jamo has to be composed first, with
#' [cjk_compose_jamo()].
#'
#' @inheritParams has_cjk
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @seealso [cjk_jamo()] for the full decomposition.
#' @examples
#' # "Republic of Korea", and a search term matched on initials
#' cjk_choseong("\ub300\ud55c\ubbfc\uad6d")
#' words <- c("\ub77c\uba74", "\ub0c9\uba74", "\ub9cc\ub450")
#' words[cjk_choseong(words) == "\u3139\u3141"]
#'
#' # everything else is kept, so spaces still separate the words
#' cjk_choseong("\ub744\uc5b4 \uc4f0\uae30 OK")
#' @export
cjk_choseong <- function(x) {
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  cps <- .cjk_codepoints(x)
  out <- stringi::stri_enc_fromutf32(lapply(cps, function(cp) {
    if (is.null(cp)) {
      return(NULL)
    }
    syl <- cp >= 0xAC00L & cp <= 0xD7A3L
    cp[syl] <- .CJK_CHOSEONG[(cp[syl] - 0xAC00L) %/% 588L + 1L]
    cp
  }))
  out[vapply(cps, is.null, logical(1))] <- NA_character_
  out
}


# Particles that change with the final sound of the word they follow: the
# form after a consonant, then the form after a vowel. For the (eu)ro
# family a final l counts as a vowel.
.CJK_JOSA <- list(
  c("\uc740", "\ub294"),                 # topic
  c("\uc774", "\uac00"),                 # subject
  c("\uc744", "\ub97c"),                 # object
  c("\uacfc", "\uc640"),                 # and, with
  c("\uc544", "\uc57c"),                 # vocative
  c("\uc774\ub098", "\ub098"),           # or
  c("\uc774\ub791", "\ub791"),           # and (spoken)
  c("\uc774\uba70", "\uba70"),           # and, while
  c("\uc774\uc57c", "\uc57c"),           # is (spoken)
  c("\uc774\uc5ec", "\uc5ec"),           # vocative, elevated
  c("\uc774\ub77c", "\ub77c"),           # quotative
  c("\uc774\ub780", "\ub780"),           # topic, defining
  c("\uc774\uc5d0\uc694", "\uc608\uc694"), # is (polite)
  c("\uc73c\ub85c", "\ub85c"),           # to, by means of
  c("\uc73c\ub85c\uc11c", "\ub85c\uc11c"), # as
  c("\uc73c\ub85c\uc368", "\ub85c\uc368"), # by means of
  c("\uc73c\ub85c\ubd80\ud130", "\ub85c\ubd80\ud130") # from
)

# The final consonant (T, 0 = none) of the sound a string ends on, or NA
# when it cannot be read off the characters.
.cjk_final_sound <- function(s) {
  cp <- utf8ToInt(s)
  # trailing spaces, closing brackets and quotes do not end the word
  cp <- cp[!cp %in% c(0x20L, 0x29L, 0x5DL, 0x7DL, 0x22L, 0x27L, 0x300DL,
                      0x300FL, 0xFF09L, 0x201DL, 0x2019L, 0x3009L, 0x300BL)]
  if (!length(cp)) {
    return(NA_integer_)
  }
  last <- cp[[length(cp)]]
  if (last >= 0xAC00L && last <= 0xD7A3L) {
    return((last - 0xAC00L) %% 28L)
  }
  # Fullwidth digits read as their ASCII forms.
  cp[cp >= 0xFF10L & cp <= 0xFF19L] <- cp[cp >= 0xFF10L & cp <= 0xFF19L] -
    0xFEE0L
  last <- cp[[length(cp)]]
  if (last >= 0x30L && last <= 0x39L) {
    # A number is read in Sino-Korean, so it ends on the sound of its last
    # spoken digit or unit: 3 is sam, 10 sip, 100 baek, 10,000 man. A
    # decimal ends on its last digit, read on its own.
    txt <- intToUtf8(cp)
    num <- regmatches(txt, regexpr("[0-9]+(\\.[0-9]+)?$", txt))
    digit_final <- c(21L, 8L, 0L, 16L, 0L, 0L, 1L, 8L, 8L, 0L)
    if (grepl(".", num, fixed = TRUE)) {
      return(digit_final[[utf8ToInt(substring(num, nchar(num))) - 47L]])
    }
    d <- utf8ToInt(num) - 48L
    nz <- which(d != 0L)
    if (!length(nz)) {
      return(21L)                                   # yeong
    }
    p <- length(d) - nz[[length(nz)]]
    if (p == 0L) {
      return(digit_final[[d[[length(d)]] + 1L]])
    }
    if (p %% 4L) {
      return(c(17L, 1L, 4L)[[p %% 4L]])             # sip, baek, cheon
    }
    big <- c(4L, 1L, 0L, 21L)                       # man, eok, jo, gyeong
    return(if (p %/% 4L <= 4L) big[[p %/% 4L]] else NA_integer_)
  }
  if (identical(.cjk_scripts_of(last), "han")) {
    h <- .cjk_unihan_field(last, "hangul", "primary")
    if (!is.na(h)) {
      return((utf8ToInt(h) - 0xAC00L) %% 28L)
    }
  }
  NA_integer_
}


#' Attach a Korean particle in the form the word takes
#'
#' `cjk_josa()` appends a Korean particle to each word, choosing between its
#' two forms by the word's final sound: U+C0AC U+ACFC ("apple") takes the
#' object particle U+B97C, and U+CC45 ("book") takes U+C744.
#'
#' @details
#' A particle has one form after a consonant and another after a vowel: the
#' topic marker is *eun* after a consonant and *neun* after a vowel, the
#' subject marker *i* and *ga*, the object marker *eul* and *reul*. Name the
#' particle by either form or both, as `"\uc744/\ub97c"` or simply
#' `"\ub97c"`; the right one is attached. For the *(eu)ro* family, a final
#' *l* counts as a vowel, so U+C11C U+C6B8 (Seoul) takes U+B85C and not
#' U+C73C U+B85C.
#'
#' The final sound is read from:
#'
#' * a Hangul syllable, by its final consonant;
#' * digits, by how the number is said in Sino-Korean: `"3"` ends on *sam*
#'   and `"10"` on *sip*, so both take the consonant form, while `"2"` ends
#'   on *i* and takes the vowel form. A round number ends on its unit, so
#'   `"10000"` is *man*;
#' * a Han character, by its Korean reading from Unihan, so U+570B
#'   (*guk*) takes the consonant form.
#'
#' Trailing spaces, closing brackets and quotation marks are skipped over.
#' Anything else, Latin letters among them, has no reading the characters
#' can settle: an English word is said the way it is said, not the way it is
#' spelled. There the particle is written in both forms, consonant form
#' first and the other in brackets, which is how Korean software writes a
#' particle it cannot resolve: U+C744 followed by U+B97C in brackets, and
#' *(eu)ro* as U+C73C in brackets followed by U+B85C.
#'
#' @inheritParams has_cjk
#' @param josa The particle, a single string: one form or both, separated by
#'   a slash. Supported, by their consonant and vowel forms: *eun*/*neun*
#'   (topic), *i*/*ga* (subject), *eul*/*reul* (object), *gwa*/*wa* (and),
#'   *a*/*ya* (vocative), *iyeo*/*yeo*, *ina*/*na*, *irang*/*rang*,
#'   *imyeo*/*myeo*, *iya*/*ya*, *ira*/*ra*, *iran*/*ran*, *ieyo*/*yeyo*,
#'   and *(eu)ro*, *(eu)roseo*, *(eu)rosseo* and *(eu)robuteo*.
#'
#' @return A character vector the same length as `x`, each element `x` with
#'   the particle attached. `NA` gives `NA`.
#' @seealso [cjk_choseong()], [cjk_jamo()].
#' @examples
#' # "apple", "book", "Seoul": object particle, and the (eu)ro particle
#' w <- c("\uc0ac\uacfc", "\ucc45", "\uc11c\uc6b8")
#' cjk_josa(w, "\uc744/\ub97c")
#' cjk_josa(w, "\uc73c\ub85c")
#'
#' # numbers are read as they are said: sam, i, sip
#' cjk_josa(c("3", "2", "10"), "\uc774/\uac00")
#'
#' # a Latin word cannot be read off its letters, so both forms are shown
#' cjk_josa("Excel", "\uc744/\ub97c")
#' @export
cjk_josa <- function(x, josa) {
  if (!is.character(josa) || length(josa) != 1L || is.na(josa)) {
    stop("`josa` must be a single string.", call. = FALSE)
  }
  forms <- strsplit(trimws(josa), "/", fixed = TRUE)[[1L]]
  pair <- NULL
  for (p in .CJK_JOSA) {
    if (length(forms) && all(forms %in% p)) {
      pair <- p
      break
    }
  }
  if (is.null(pair)) {
    stop("`josa` must be a Korean particle that changes with the final ",
         "sound, such as \"\uc744/\ub97c\", \"\uc774/\uac00\" or ",
         "\"\uc73c\ub85c\".", call. = FALSE)
  }
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  ro <- startsWith(pair[[1L]], "\uc73c")
  vapply(x, function(s) {
    if (is.na(s)) {
      return(NA_character_)
    }
    t <- .cjk_final_sound(s)
    p <- if (is.na(t)) {
      if (ro) paste0("(\uc73c)", pair[[2L]]) else
        paste0(pair[[1L]], "(", pair[[2L]], ")")
    } else if (t == 0L || (ro && t == 8L)) {
      pair[[2L]]
    } else {
      pair[[1L]]
    }
    paste0(s, p)
  }, character(1), USE.NAMES = FALSE)
}


#' Read Hanja as Hangul
#'
#' `to_hangul()` replaces each Han character with its Korean reading in
#' Hangul: U+5927 U+97D3 U+6C11 U+570B becomes *Daehanminguk*. Hangul,
#' Latin text and everything else is left as it was.
#'
#' @details
#' Korean writes Sino-Korean words in Hangul, and older text, newspapers
#' and personal records write some of them in Hanja. The reading of each
#' character is Unihan's `kHangul`. Where it lists several, the one on the
#' Korean list of basic Hanja for education is used, being the reading in
#' the character's own right, and then the Hangul Orthography's rules for
#' Sino-Korean syllables are applied:
#'
#' * the initial sound law (articles 10 to 12): at the start of a word,
#'   initial *r* becomes *n*, and *n* or *r* before *i* or *y* drops, so
#'   U+674E is *I* and U+52DE U+52D5 is *nodong*. A run of Han characters is
#'   treated as one word;
#' * after a vowel or *n*, *ryeol* and *ryul* are written *yeol* and *yul*
#'   (article 11), as in U+6BD4 U+7387, *biyul*;
#' * U+4E0D is *bu* before a syllable beginning with *d* or *j* and *bul*
#'   elsewhere.
#'
#' Set `initial_law = FALSE` to keep the readings in their own right, as
#' North Korean orthography does (U+674E is then *Ri*); the U+4E0D rule
#' still applies.
#'
#' A character with more than one reading in different senses gets one:
#' U+6A02 is *rak* ("pleasure") and also *ak* ("music"), and U+91D1 is
#' *geum* ("gold") and also *Gim*, the surname. A run of Han inside a longer
#' word is read as though the word began there, which is wrong for the second
#' half of a compound. A character Unihan gives no Korean reading is left as
#' it was.
#'
#' @inheritParams has_cjk
#' @param initial_law Apply the initial sound law and the *ryeol*, *ryul*
#'   rule? Defaults to `TRUE`, the South Korean standard.
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @seealso [cjk_romanize()] to romanise the result,
#'   [cjk_han_info()], whose `korean` column lists every reading.
#' @examples
#' # "Republic of Korea", "labour", "ratio"
#' to_hangul(c("\u5927\u97d3\u6c11\u570b", "\u52de\u52d5", "\u6bd4\u7387"))
#'
#' # the initial sound law, on and off: the surname U+674E
#' to_hangul("\u674e")
#' to_hangul("\u674e", initial_law = FALSE)
#'
#' # mixed script is fine
#' to_hangul("\u97d3\u570b\uc758 \u9996\u90fd")
#' @export
to_hangul <- function(x, initial_law = TRUE) {
  if (!is.logical(initial_law) || length(initial_law) != 1L ||
      is.na(initial_law)) {
    stop("`initial_law` must be TRUE or FALSE.", call. = FALSE)
  }
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  cps <- .cjk_codepoints(x)
  lens <- lengths(cps)
  cp <- unlist(cps, use.names = FALSE)
  if (is.null(cp)) {
    cp <- integer(0)
  }
  sid <- rep(seq_along(cps), lens)
  new <- .cjk_hanja_to_hangul_cp(cp, sid, initial_law)
  out <- stringi::stri_enc_fromutf32(split(new, factor(sid, seq_along(cps))))
  out[vapply(cps, is.null, logical(1))] <- NA_character_
  out
}

# Vectorised over the code points of the whole input; `sid` says which
# string each belongs to, so no rule reaches across two strings.
.cjk_hanja_to_hangul_cp <- function(cp, sid, initial_law) {
  n <- length(cp)
  if (!n) {
    return(cp)
  }
  orig <- cp
  han <- .cjk_scripts_of(cp) %in% "han"
  rd <- rep(NA_character_, n)
  rd[han] <- .cjk_unihan_field(cp[han], "hangul", "primary")
  conv <- !is.na(rd)
  if (!any(conv)) {
    return(cp)
  }
  cp[conv] <- utf8ToInt(paste(rd[conv], collapse = ""))
  same_prev <- c(FALSE, sid[-1L] == sid[-n])
  prev_conv <- same_prev & c(FALSE, conv[-n])
  s <- cp - 0xAC00L
  L <- s %/% 588L
  V <- (s %% 588L) %/% 28L
  T <- s %% 28L
  if (initial_law) {
    # articles 10 to 12, at the start of a run of Hanja: n before yeo, yo,
    # yu, i drops; r before ya, yeo, ye, yo, yu, i drops; other r is n
    head <- conv & !prev_conv
    iy <- V %in% c(2L, 6L, 7L, 12L, 17L, 20L)
    n_drop <- head & L == 2L & V %in% c(6L, 12L, 17L, 20L)
    r_drop <- head & L == 5L & iy
    r_n <- head & L == 5L & !iy
    L[n_drop | r_drop] <- 11L
    L[r_n] <- 2L
    # article 11: ryeol and ryul after a vowel or n are yeol and yul
    prev_T <- c(NA_integer_, T[-n])
    ry <- conv & prev_conv & L == 5L & T == 8L & V %in% c(6L, 17L) &
      prev_T %in% c(0L, 4L)
    L[ry] <- 11L
  }
  cp[conv] <- 0xAC00L + (L[conv] * 21L + V[conv]) * 28L + T[conv]
  # U+4E0D is bu before a syllable beginning with d or j
  nxt <- c(cp[-1L], NA_integer_)
  nxt_ok <- c(sid[-1L] == sid[-n], FALSE) & !is.na(nxt) &
    nxt >= 0xAC00L & nxt <= 0xD7A3L
  bu <- which(conv & orig == 0x4E0DL & nxt_ok)
  bu <- bu[((nxt[bu] - 0xAC00L) %/% 588L) %in% c(3L, 12L)]
  cp[bu] <- 0xBD80L
  cp
}
