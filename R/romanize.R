# Romanisation systems that ICU does not provide, and the dispatcher that
# routes each script of a string to the system asked for.
#
# ICU's Any-Latin, which cjk_romanize() used alone until 0.3.0 and still uses
# by default, gives one fixed scheme per script: pinyin for Han, its own
# kana spelling (toukyou, not Tokyo), and the letter-for-letter variant of
# the Revised Romanization of Korean (doglib, not dongnip). The systems here
# are the ones people are asked for by name: Hepburn, Kunrei-shiki and
# Nihon-shiki for kana, the pronunciation-based Revised Romanization for
# Hangul, and Jyutping for Cantonese from Unihan's kCantonese.

# --- kana ------------------------------------------------------------------

# Every kana syllable the three systems spell, keyed by hiragana. Katakana
# is folded to hiragana before lookup. Generated from a readable table and
# checked against the published systems; see test-romanize.R.
.cjk_kana_table <- function() {
  cached <- .cjk_cache$kana_table
  if (!is.null(cached)) {
    return(cached)
  }
  tab <- list(
  kana = c(
    "\u3042", "\u3044", "\u3046", "\u3048", "\u304a", "\u304b", "\u304d",
    "\u304f", "\u3051", "\u3053", "\u304c", "\u304e", "\u3050", "\u3052",
    "\u3054", "\u3055", "\u3057", "\u3059", "\u305b", "\u305d", "\u3056",
    "\u3058", "\u305a", "\u305c", "\u305e", "\u305f", "\u3061", "\u3064",
    "\u3066", "\u3068", "\u3060", "\u3062", "\u3065", "\u3067", "\u3069",
    "\u306a", "\u306b", "\u306c", "\u306d", "\u306e", "\u306f", "\u3072",
    "\u3075", "\u3078", "\u307b", "\u3070", "\u3073", "\u3076", "\u3079",
    "\u307c", "\u3071", "\u3074", "\u3077", "\u307a", "\u307d", "\u307e",
    "\u307f", "\u3080", "\u3081", "\u3082", "\u3084", "\u3086", "\u3088",
    "\u3089", "\u308a", "\u308b", "\u308c", "\u308d", "\u308f", "\u3090",
    "\u3091", "\u3092", "\u3094", "\u304d\u3083", "\u304d\u3085",
    "\u304d\u3087", "\u304e\u3083", "\u304e\u3085", "\u304e\u3087",
    "\u3057\u3083", "\u3057\u3085", "\u3057\u3087", "\u3058\u3083",
    "\u3058\u3085", "\u3058\u3087", "\u3061\u3083", "\u3061\u3085",
    "\u3061\u3087", "\u3062\u3083", "\u3062\u3085", "\u3062\u3087",
    "\u306b\u3083", "\u306b\u3085", "\u306b\u3087", "\u3072\u3083",
    "\u3072\u3085", "\u3072\u3087", "\u3073\u3083", "\u3073\u3085",
    "\u3073\u3087", "\u3074\u3083", "\u3074\u3085", "\u3074\u3087",
    "\u307f\u3083", "\u307f\u3085", "\u307f\u3087", "\u308a\u3083",
    "\u308a\u3085", "\u308a\u3087", "\u304f\u308e", "\u3050\u308e",
    "\u3057\u3047", "\u3058\u3047", "\u3061\u3047", "\u3066\u3043",
    "\u3067\u3043", "\u3066\u3085", "\u3067\u3085", "\u3068\u3045",
    "\u3069\u3045", "\u3064\u3041", "\u3064\u3043", "\u3064\u3047",
    "\u3064\u3049", "\u3075\u3041", "\u3075\u3043", "\u3075\u3047",
    "\u3075\u3049", "\u3075\u3085", "\u3046\u3043", "\u3046\u3047",
    "\u3046\u3049", "\u3044\u3047", "\u304f\u3041", "\u304f\u3043",
    "\u304f\u3047", "\u304f\u3049", "\u3050\u3041", "\u3059\u3043",
    "\u305a\u3043", "\u3094\u3041", "\u3094\u3043", "\u3094\u3047",
    "\u3094\u3049", "\u3094\u3085", "\u3041", "\u3043", "\u3045", "\u3047",
    "\u3049", "\u3083", "\u3085", "\u3087", "\u308e", "\u3095", "\u3096"
  ),
  hepburn = c(
    "a", "i", "u", "e", "o", "ka", "ki", "ku", "ke", "ko", "ga", "gi", "gu",
    "ge", "go", "sa", "shi", "su", "se", "so", "za", "ji", "zu", "ze", "zo",
    "ta", "chi", "tsu", "te", "to", "da", "ji", "zu", "de", "do", "na", "ni",
    "nu", "ne", "no", "ha", "hi", "fu", "he", "ho", "ba", "bi", "bu", "be",
    "bo", "pa", "pi", "pu", "pe", "po", "ma", "mi", "mu", "me", "mo", "ya",
    "yu", "yo", "ra", "ri", "ru", "re", "ro", "wa", "i", "e", "o", "vu", "kya",
    "kyu", "kyo", "gya", "gyu", "gyo", "sha", "shu", "sho", "ja", "ju", "jo",
    "cha", "chu", "cho", "ja", "ju", "jo", "nya", "nyu", "nyo", "hya", "hyu",
    "hyo", "bya", "byu", "byo", "pya", "pyu", "pyo", "mya", "myu", "myo",
    "rya", "ryu", "ryo", "kwa", "gwa", "she", "je", "che", "ti", "di", "tyu",
    "dyu", "tu", "du", "tsa", "tsi", "tse", "tso", "fa", "fi", "fe", "fo",
    "fyu", "wi", "we", "wo", "ye", "kwa", "kwi", "kwe", "kwo", "gwa", "si",
    "zi", "va", "vi", "ve", "vo", "vyu", "a", "i", "u", "e", "o", "ya", "yu",
    "yo", "wa", "ka", "ke"
  ),
  kunrei = c(
    "a", "i", "u", "e", "o", "ka", "ki", "ku", "ke", "ko", "ga", "gi", "gu",
    "ge", "go", "sa", "si", "su", "se", "so", "za", "zi", "zu", "ze", "zo",
    "ta", "ti", "tu", "te", "to", "da", "zi", "zu", "de", "do", "na", "ni",
    "nu", "ne", "no", "ha", "hi", "hu", "he", "ho", "ba", "bi", "bu", "be",
    "bo", "pa", "pi", "pu", "pe", "po", "ma", "mi", "mu", "me", "mo", "ya",
    "yu", "yo", "ra", "ri", "ru", "re", "ro", "wa", "i", "e", "o", "vu", "kya",
    "kyu", "kyo", "gya", "gyu", "gyo", "sya", "syu", "syo", "zya", "zyu",
    "zyo", "tya", "tyu", "tyo", "zya", "zyu", "zyo", "nya", "nyu", "nyo",
    "hya", "hyu", "hyo", "bya", "byu", "byo", "pya", "pyu", "pyo", "mya",
    "myu", "myo", "rya", "ryu", "ryo", "kwa", "gwa", "sye", "zye", "tye", "ti",
    "di", "tyu", "dyu", "tu", "du", "tsa", "tsi", "tse", "tso", "fa", "fi",
    "fe", "fo", "fyu", "wi", "we", "wo", "ye", "kwa", "kwi", "kwe", "kwo",
    "gwa", "si", "zi", "va", "vi", "ve", "vo", "vyu", "a", "i", "u", "e", "o",
    "ya", "yu", "yo", "wa", "ka", "ke"
  ),
  nihon = c(
    "a", "i", "u", "e", "o", "ka", "ki", "ku", "ke", "ko", "ga", "gi", "gu",
    "ge", "go", "sa", "si", "su", "se", "so", "za", "zi", "zu", "ze", "zo",
    "ta", "ti", "tu", "te", "to", "da", "di", "du", "de", "do", "na", "ni",
    "nu", "ne", "no", "ha", "hi", "hu", "he", "ho", "ba", "bi", "bu", "be",
    "bo", "pa", "pi", "pu", "pe", "po", "ma", "mi", "mu", "me", "mo", "ya",
    "yu", "yo", "ra", "ri", "ru", "re", "ro", "wa", "wi", "we", "wo", "vu",
    "kya", "kyu", "kyo", "gya", "gyu", "gyo", "sya", "syu", "syo", "zya",
    "zyu", "zyo", "tya", "tyu", "tyo", "dya", "dyu", "dyo", "nya", "nyu",
    "nyo", "hya", "hyu", "hyo", "bya", "byu", "byo", "pya", "pyu", "pyo",
    "mya", "myu", "myo", "rya", "ryu", "ryo", "kwa", "gwa", "sye", "zye",
    "tye", "ti", "di", "tyu", "dyu", "tu", "du", "tsa", "tsi", "tse", "tso",
    "fa", "fi", "fe", "fo", "fyu", "wi", "we", "wo", "ye", "kwa", "kwi", "kwe",
    "kwo", "gwa", "si", "zi", "va", "vi", "ve", "vo", "vyu", "a", "i", "u",
    "e", "o", "ya", "yu", "yo", "wa", "ka", "ke"
  )
  )
  .cjk_cache$kana_table <- tab
  tab
}

# Katakana to hiragana on code points, halfwidth forms widened and voiced
# marks composed first. The four wa-row voiced katakana have no hiragana, so
# they become vu followed by a small vowel, which spells the same syllable.
.cjk_kana_to_hiragana_cp <- function(cp) {
  hw <- cp >= 0xFF61L & cp <= 0xFF9FL
  if (any(hw)) {
    cp[hw] <- as.integer(.cjk_halfwidth_katakana()[cp[hw] - 0xFF61L + 1L])
  }
  cp <- as.integer(.cjk_compose_voiced(cp))
  kata <- cp >= 0x30A1L & cp <= 0x30F6L
  cp[kata] <- cp[kata] - 0x60L
  cp[cp == 0x30FDL] <- 0x309DL
  cp[cp == 0x30FEL] <- 0x309EL
  va <- match(cp, 0x30F7:0x30FAL)
  if (any(!is.na(va))) {
    small <- c(0x3041L, 0x3043L, 0x3047L, 0x3049L)
    out <- lapply(seq_along(cp), function(i) {
      if (is.na(va[[i]])) cp[[i]] else c(0x3094L, small[[va[[i]]]])
    })
    cp <- unlist(out, use.names = FALSE)
  }
  cp
}

# The iteration marks repeat the kana before them: U+309D unvoiced, U+309E
# voiced, so U+3044 U+3059 U+309E is isuzu.
.cjk_expand_kana_iteration <- function(cp) {
  marks <- which(cp == 0x309DL | cp == 0x309EL)
  if (!length(marks)) {
    return(cp)
  }
  vm <- .cjk_voiced_map()
  voiced_h <- vm$to - 0x60L
  plain_h <- vm$from - 0x60L
  for (i in marks) {
    if (i == 1L) next
    prev <- cp[[i - 1L]]
    base <- if (prev %in% voiced_h) plain_h[match(prev, voiced_h)] else prev
    if (cp[[i]] == 0x309EL && base %in% plain_h) {
      cp[[i]] <- voiced_h[match(base, plain_h)]
    } else if (cp[[i]] == 0x309DL) {
      cp[[i]] <- base
    }
  }
  cp
}

.CJK_LONG_VOWEL <- list(
  hepburn = c(a = "\u0101", i = "\u012b", u = "\u016b", e = "\u0113",
              o = "\u014d"),
  kunrei = c(a = "\u00e2", i = "\u00ee", u = "\u00fb", e = "\u00ea",
             o = "\u00f4")
)

# One run of kana to romaji in the system named. Returns a string.
.cjk_kana_romaji_one <- function(cp, system) {
  tab <- .cjk_kana_table()
  keys <- tab$kana
  vals <- tab[[system]]
  long <- .CJK_LONG_VOWEL[[if (system == "hepburn") "hepburn" else "kunrei"]]
  cp <- .cjk_expand_kana_iteration(.cjk_kana_to_hiragana_cp(cp))
  n <- length(cp)
  syl <- character(0)
  kind <- character(0)
  # full-size vowel kana written alone, the only ones that can lengthen the
  # syllable before; small vowels belong to a digraph or stand for
  # themselves
  vowel_kana <- 0x3042L + c(0L, 2L, 4L, 6L, 8L)
  full_vowel <- logical(0)
  i <- 1L
  while (i <= n) {
    hit <- NA_integer_
    if (i < n) {
      hit <- match(intToUtf8(cp[i:(i + 1L)]), keys)
      if (!is.na(hit)) {
        syl <- c(syl, vals[[hit]]); kind <- c(kind, "kana")
        full_vowel <- c(full_vowel, FALSE)
        i <- i + 2L
        next
      }
    }
    ch <- intToUtf8(cp[[i]])
    hit <- match(ch, keys)
    full_vowel <- c(full_vowel, cp[[i]] %in% vowel_kana)
    if (!is.na(hit)) {
      syl <- c(syl, vals[[hit]]); kind <- c(kind, "kana")
    } else if (cp[[i]] == 0x3093L) {
      syl <- c(syl, "n"); kind <- c(kind, "n")
    } else if (cp[[i]] == 0x3063L) {
      syl <- c(syl, ""); kind <- c(kind, "sokuon")
    } else if (cp[[i]] == 0x30FCL) {
      syl <- c(syl, ""); kind <- c(kind, "long")
    } else {
      syl <- c(syl, ch); kind <- c(kind, "other")
    }
    i <- i + 1L
  }
  m <- length(syl)
  drop <- logical(m)
  for (k in seq_len(m)) {
    nxt <- if (k < m) syl[[k + 1L]] else ""
    nxt_kana <- k < m && kind[[k + 1L]] == "kana"
    if (kind[[k]] == "n") {
      # n' before a vowel or y, so that kin'en is not ki-nen
      if (nxt_kana && grepl("^[aiueoy]", nxt)) syl[[k]] <- "n'"
    } else if (kind[[k]] == "sokuon") {
      # doubles the next consonant; Hepburn writes tch for a doubled ch
      if (nxt_kana && grepl("^[^aiueo]", nxt)) {
        syl[[k]] <- if (startsWith(nxt, "ch")) "t" else substr(nxt, 1L, 1L)
      }
    } else if (kind[[k]] == "long" && k > 1L) {
      prev <- syl[[k - 1L]]
      v <- substring(prev, nchar(prev))
      if (kind[[k - 1L]] == "kana" && v %in% names(long)) {
        syl[[k - 1L]] <- paste0(substr(prev, 1L, nchar(prev) - 1L), long[[v]])
      }
    } else if (kind[[k]] == "kana" && k > 1L && kind[[k - 1L]] == "kana" &&
               full_vowel[[k]] && syl[[k]] != "i") {
      prev <- syl[[k - 1L]]
      v <- substring(prev, nchar(prev))
      if (paste0(v, syl[[k]]) %in% c("aa", "uu", "ee", "oo", "ou")) {
        syl[[k - 1L]] <- paste0(substr(prev, 1L, nchar(prev) - 1L), long[[v]])
        drop[[k]] <- TRUE
      }
    }
  }
  paste(syl[!drop], collapse = "")
}

.cjk_kana_romaji <- function(runs, system) {
  vapply(runs, function(r) {
    cp <- utf8ToInt(r)
    # An iteration mark with no kana before it repeats nothing, so it is
    # left as it was written rather than spelled.
    lead <- 0L
    while (lead < length(cp) &&
           cp[[lead + 1L]] %in% c(0x309DL, 0x309EL, 0x30FDL, 0x30FEL)) {
      lead <- lead + 1L
    }
    head <- if (lead) intToUtf8(cp[seq_len(lead)]) else ""
    rest <- if (lead < length(cp)) {
      .cjk_kana_romaji_one(cp[(lead + 1L):length(cp)], system)
    } else {
      ""
    }
    paste0(head, rest)
  }, character(1), USE.NAMES = FALSE)
}


# --- Hangul: the Revised Romanization, as pronounced --------------------------
#
# The Revised Romanization of Korean (Ministry of Culture and Tourism notice
# 2000-8) romanises what is said, not what is spelled: chapter 3, article 1
# writes the sound changes of the standard pronunciation into the Latin.
# So the syllables of a word are decomposed into jamo, the final consonant
# of each syllable and the initial of the next are rewritten by the rules of
# the Standard Pronunciation (pyojun bareumbeop) that the notice cites, and
# only then is each jamo given its letter. Words, meaning runs of syllables
# between spaces, are independent: no rule crosses a space.

.CJK_RR <- list(
  onset = c("g", "kk", "n", "d", "tt", "r", "m", "b", "pp", "s", "ss", "",
            "j", "jj", "ch", "k", "t", "p", "h"),
  vowel = c("a", "ae", "ya", "yae", "eo", "e", "yeo", "ye", "o", "wa", "wae",
            "oe", "yo", "u", "wo", "we", "wi", "yu", "eu", "ui", "i"),
  # the sound each final consonant (T index 1-27) is pronounced as before a
  # consonant or at the end of a word: one of the seven Korean codas
  rep = c("k", "k", "k", "n", "n", "n", "t", "l", "k", "m", "l", "l", "l",
          "p", "l", "m", "p", "p", "t", "t", "ng", "t", "t", "k", "t", "p",
          "t"),
  # a single final consonant moving into the next syllable: the initial it
  # becomes (L index, 0-based), NA for those that do not move
  liaison = c(0L, 1L, NA, 2L, NA, NA, 3L, 5L, NA, NA, NA, NA, NA, NA, NA,
              6L, 7L, NA, 9L, 10L, NA, 12L, 14L, 15L, 16L, 17L, NA),
  # a double final splitting before a vowel: what stays, and the initial
  # the second consonant becomes
  split_keep = c("3" = "k", "5" = "n", "9" = "l", "10" = "l", "11" = "l",
                 "12" = "l", "13" = "l", "14" = "l", "18" = "p"),
  split_move = c("3" = 9L, "5" = 12L, "9" = 0L, "10" = 6L, "11" = 7L,
                 "12" = 9L, "13" = 16L, "14" = 17L, "18" = 9L)
)

# Romanise one word given its syllable code points (all Hangul syllables).
.cjk_rr_word <- function(cp) {
  s <- cp - 0xAC00L
  L <- s %/% 588L
  V <- (s %% 588L) %/% 28L
  T <- s %% 28L
  n <- length(cp)
  rr <- .CJK_RR
  coda <- character(n)
  for (i in seq_len(n)) {
    t <- T[[i]]
    if (t == 0L) {
      coda[[i]] <- ""
      next
    }
    if (i == n) {
      coda[[i]] <- rr$rep[[t]]
      next
    }
    o <- L[[i + 1L]]
    v <- V[[i + 1L]]
    if (o == 11L) {
      # liaison: the final moves to the empty initial of the next syllable
      if (t == 21L) {
        coda[[i]] <- "ng"
      } else if (t == 27L) {
        coda[[i]] <- ""                       # h is silent before a vowel
      } else if (t == 6L) {
        coda[[i]] <- ""; L[[i + 1L]] <- 2L     # nh: the n moves
      } else if (t == 15L) {
        coda[[i]] <- ""; L[[i + 1L]] <- 5L     # lh: the l moves
      } else if (!is.na(rr$liaison[[t]])) {
        coda[[i]] <- ""
        mv <- rr$liaison[[t]]
        # palatalisation: d and t before i are pronounced j and ch
        if (v == 20L && mv == 3L) mv <- 12L
        if (v == 20L && mv == 16L) mv <- 14L
        L[[i + 1L]] <- mv
      } else {
        key <- as.character(t)
        coda[[i]] <- rr$split_keep[[key]]
        mv <- rr$split_move[[key]]
        if (v == 20L && mv == 16L) mv <- 14L
        L[[i + 1L]] <- mv
      }
    } else if (o == 18L) {
      # before h. The notice keeps the h after k, t and p in nouns (Mukho,
      # Jiphyeonjeon), and a romaniser that sees characters cannot tell a
      # noun from a verb, so it is kept throughout; d before hi is the one
      # case pronounced as a single consonant whatever the word.
      if (t == 7L && v == 20L) {
        coda[[i]] <- ""; L[[i + 1L]] <- 14L
      } else if (t %in% c(9L, 11L, 5L)) {
        # lg, lb and nj before h only occur in verbs, which aspirate
        coda[[i]] <- if (t == 5L) "n" else "l"
        L[[i + 1L]] <- c("9" = 15L, "11" = 17L, "5" = 14L)[[as.character(t)]]
      } else if (t == 22L) {
        coda[[i]] <- ""; L[[i + 1L]] <- 14L   # j before h: ch
      } else if (t %in% c(27L, 6L, 15L)) {
        coda[[i]] <- c("27" = "", "6" = "n", "15" = "l")[[as.character(t)]]
      } else {
        coda[[i]] <- rr$rep[[t]]
      }
    } else if (t %in% c(27L, 6L, 15L)) {
      # a final h with the next initial: aspiration, or n-n and l-l
      first <- c("27" = "", "6" = "n", "15" = "l")[[as.character(t)]]
      if (o %in% c(0L, 3L, 12L)) {
        coda[[i]] <- first
        L[[i + 1L]] <- c("0" = 15L, "3" = 16L, "12" = 14L)[[as.character(o)]]
      } else if (o == 9L) {
        coda[[i]] <- first
      } else if (o == 2L) {
        if (t == 15L) {
          coda[[i]] <- "l"; L[[i + 1L]] <- 5L
        } else {
          coda[[i]] <- "n"
        }
      } else {
        coda[[i]] <- if (t == 27L) "t" else first
      }
    } else {
      r <- rr$rep[[t]]
      if (t == 9L && o == 0L) r <- "l"       # lg before g: l, as in malge
      if (o %in% c(2L, 6L)) {
        # nasalisation before n and m
        r <- switch(r, k = "ng", t = "n", p = "m", r)
        if (r == "l" && o == 2L) L[[i + 1L]] <- 5L    # l before n: ll
      } else if (o == 5L) {
        if (r %in% c("m", "ng")) {
          L[[i + 1L]] <- 2L                  # r after m, ng: n
        } else if (r %in% c("k", "p")) {
          L[[i + 1L]] <- 2L                  # r after k, p: n, and they
          r <- if (r == "k") "ng" else "m"   # nasalise in turn
        } else if (r == "n") {
          r <- "l"                           # n before r: ll
        }
      }
      coda[[i]] <- r
    }
  }
  onset <- rr$onset[L + 1L]
  # r after a final l is written l: ll, as in Ulleung
  ll <- which(L == 5L & c("", coda[-n]) == "l")
  onset[ll] <- "l"
  paste0(onset, rr$vowel[V + 1L], coda, collapse = "")
}

.cjk_hangul_rr <- function(runs) {
  vapply(runs, function(r) .cjk_rr_word(utf8ToInt(r)), character(1),
         USE.NAMES = FALSE)
}


# --- Jyutping -------------------------------------------------------------

# Han characters to the first kCantonese reading, space-separated as ICU
# separates pinyin syllables. A character Unihan gives no reading for is
# left as it was.
.cjk_jyutping <- function(runs) {
  if (!length(runs)) {
    return(character(0))
  }
  cps <- lapply(runs, utf8ToInt)
  cp <- unlist(cps, use.names = FALSE)
  rd <- sub(" .*$", "", .cjk_unihan_field(cp, "cantonese"))
  miss <- is.na(rd)
  rd[miss] <- intToUtf8(cp[miss], multiple = TRUE)
  rid <- factor(rep(seq_along(runs), lengths(cps)), levels = seq_along(runs))
  unname(vapply(split(rd, rid), paste, character(1), collapse = " "))
}


# --- dispatch ---------------------------------------------------------------

# Split every string into runs of one class (Han, kana, Hangul syllables,
# or anything else) in one pass over the whole input, so the transforms can
# then be applied once per class rather than once per string: ICU builds a
# transliterator on every call, and per-string calls made romanising a long
# column dozens of times slower. Returns the runs flat, each with the index
# of the string it came from.
.cjk_class_runs <- function(cps) {
  lens <- lengths(cps)
  ok <- which(lens > 0L)
  if (!length(ok)) {
    return(list(str = integer(0), class = character(0),
                text = character(0)))
  }
  cp <- unlist(cps[ok], use.names = FALSE)
  sid <- rep(ok, lens[ok])
  sc <- .cjk_scripts_of(cp)
  cls <- rep("other", length(cp))
  cls[sc %in% c("hiragana", "katakana")] <- "kana"
  cls[cp >= 0xAC00L & cp <= 0xD7A3L] <- "hangul"
  cls[sc %in% "han"] <- "han"
  n <- length(cp)
  brk <- c(TRUE, sid[-1L] != sid[-n] | cls[-1L] != cls[-n])
  run <- cumsum(brk)
  list(str = sid[brk], class = cls[brk],
       text = stringi::stri_enc_fromutf32(split(cp, run)))
}

# Paste flat pieces back into one string per element of the input: NA
# where the input was NA, "" where it was empty.
.cjk_join_runs <- function(pieces, str, cps) {
  out <- rep("", length(cps))
  out[vapply(cps, is.null, logical(1))] <- NA_character_
  if (length(pieces)) {
    joined <- vapply(split(pieces, str), paste, character(1), collapse = "")
    out[as.integer(names(joined))] <- joined
  }
  out
}

.cjk_strip_tone_marks <- function(x) {
  stringi::stri_trans_nfc(stringi::stri_replace_all_regex(
    stringi::stri_trans_nfd(x), "[\\u0300\\u0301\\u0304\\u030c]", ""))
}

.cjk_romanize_runs <- function(text, class, chinese, tone, japanese,
                               korean) {
  out <- text
  han <- class == "han"
  if (any(han)) {
    out[han] <- if (chinese == "jyutping") {
      j <- .cjk_jyutping(text[han])
      if (tone == "none") gsub("[1-6]", "", j) else j
    } else {
      p <- .cjk_trans(text[han],
                      if (chinese == "pinyin_names") "Han-Latin/Names" else
                        "Han-Latin")
      switch(tone,
        mark = p,
        number = .cjk_trans(p, "Latin-NumericPinyin"),
        none = .cjk_strip_tone_marks(p))
    }
  }
  kana <- class == "kana"
  if (any(kana)) {
    out[kana] <- if (japanese == "icu") .cjk_trans(text[kana], "Any-Latin")
      else .cjk_kana_romaji(text[kana], japanese)
  }
  hg <- class == "hangul"
  if (any(hg)) {
    out[hg] <- if (korean == "icu") .cjk_trans(text[hg], "Any-Latin") else
      .cjk_hangul_rr(text[hg])
  }
  oth <- class == "other"
  if (any(oth)) {
    out[oth] <- .cjk_trans(text[oth], "Any-Latin")
  }
  out
}


#' Romanise CJK text
#'
#' Transliterates Han, kana and Hangul into the Latin alphabet. By default
#' this is ICU's `Any-Latin`, as it was before 0.3.0: pinyin for Chinese,
#' ICU's own spelling of kana, and the letter-for-letter variant of the
#' Revised Romanization for Korean. The `chinese`, `japanese` and `korean`
#' arguments choose a named system for each script instead.
#'
#' @details
#' # Systems
#'
#' * `chinese = "pinyin"`, the default, is Hanyu Pinyin from ICU.
#'   `"pinyin_names"` uses ICU's reading of characters as surnames, so
#'   U+5355 is *Shan* rather than *dan* and U+66FE *Zeng* rather than *ceng*.
#'   `"jyutping"` is Cantonese, from the first Unihan `kCantonese` reading
#'   of each character.
#' * `tone` writes pinyin tones as marks (the default), as numbers after
#'   each syllable (*zhong1 wen2*, ICU's `Latin-NumericPinyin`), or not at
#'   all. Jyutping writes its tones as numbers, and `tone = "none"` drops
#'   them.
#' * `japanese = "hepburn"` is modified Hepburn, the system of passports,
#'   road signs and most English-language writing: *shi*, *chi*, *tsu*,
#'   *fu*, *ji*, long vowels with a macron (*Toukyou* becomes *Tokyo* with
#'   macrons over both o), *n'* before a vowel or *y*, and a doubled
#'   consonant for the small *tsu* (*matcha*). `"kunrei"` is Kunrei-shiki,
#'   the system of ISO 3602 (*si*, *ti*, *tu*, *hu*, long vowels with a
#'   circumflex), and `"nihon"` Nihon-shiki, which differs from Kunrei-shiki
#'   only in keeping the old distinctions (*di*, *du*, *wo*). Katakana and
#'   halfwidth katakana are read the same way as hiragana, and the
#'   katakana-only syllables of loanwords (*ti*, *fa*, *va*, *che*) are
#'   spelled as the Cabinet's 1991 rules for loanwords write them, in every
#'   system.
#' * `korean = "rr"` is the Revised Romanization as the Ministry of Culture
#'   and Tourism published it in 2000: the romanisation of what is said,
#'   with the sound changes of standard pronunciation written in. *Silla*,
#'   *Jongno*, *dongnip*, *gachi*, where the default `"icu"` gives the
#'   letter-for-letter *sinla*, *jonglo*, *doglib*, *gat-i*. Each run of
#'   syllables between spaces is one word.
#'
#' Hangul syllables, kana and Han are each sent to their own system and
#' everything else, Bopomofo included, to `Any-Latin`. When a system other
#' than ICU's is chosen for any script, romanised Han is separated by a
#' space from letters on either side, as ICU separates it from Latin.
#'
#' # What romanisation by character cannot know
#'
#' Romanisation is not a function of the code point alone. The systems
#' above apply every rule that can be decided from the characters, and
#' these are the ones that cannot:
#'
#' * **Han is always read as Chinese.** Japanese kanji come back in pinyin,
#'   U+65E5 U+672C U+8A9E giving *ri ben yu* rather than *nihongo*, whatever
#'   `japanese` is set to: the Japanese systems apply to kana. Use a
#'   morphological analyser such as
#'   [gibasa](https://CRAN.R-project.org/package=gibasa) for kanji readings.
#' * **A Han character with two readings gets one**, its most common, so
#'   U+94F6 U+884C ("bank") is *yin xing* rather than *yin hang*, and the
#'   Jyutping is likewise the first reading.
#' * **Kana is spelled, not parsed.** The particles U+306F and U+3078 come
#'   back *ha* and *he*, as they are written; and Hepburn's macron is put on
#'   every *ou* and *oo*, which is right inside a word (*Tokyo*) and wrong
#'   across a morpheme boundary (the verb U+304A U+3082 U+3046 is *omou*).
#' * **The Revised Romanization needs to know the word.** The rules that
#'   depend on morphology are not applied: the *n* inserted in compounds
#'   (U+D559 U+C5EC U+C6B8 is *Hangnyeoul* officially, *hagyeoul* here) and
#'   the exceptions to *l* + *n* assimilation (U+C2E0 U+BB38 U+B85C is
#'   *Sinmunno* officially, *Sinmullo* here). After *k*, *t* and *p* an *h*
#'   is kept, as the rules prescribe for nouns (*Bukhan*, *Mukho*); verbs
#'   aspirate instead (U+C7A1 U+D600 is *japyeo* officially, *japhyeo*
#'   here). Personal names, which the rules romanise without sound changes
#'   between syllables, are not recognised either. Capitalise proper nouns
#'   yourself.
#'
#' # Speed
#'
#' ICU's transliterator is the most expensive thing this package calls. On a
#' column of 5,000 twenty-character Chinese documents, romanising ran at a
#' median of about 45,000 characters a second (95% CI 43,500 to 45,600) and
#' took about 27 times as long as `cjk_segment(engine = "icu")` on the same
#' column (95% CI 24 to 29; the closest of the pairs was 17 times). The cost
#' is ICU's: a bare `stringi::stri_trans_general(x, "Any-Latin")` takes the
#' same time (ratio 1.01, 95% CI 0.99 to 1.02). Those figures are medians of
#' 30 paired, interleaved runs on one machine (an AMD EPYC 7702, ICU 74.1)
#' and will move with the CPU, the load and the ICU build. Romanise once
#' into a column you keep rather than inside a loop.
#'
#' @inheritParams has_cjk
#' @param ascii If `TRUE`, strip diacritics so the result is plain ASCII:
#'   pinyin tone marks and Hepburn macrons are removed, so *Tokyo* with
#'   macrons becomes plain `Tokyo`. Defaults to `FALSE`.
#' @param chinese `"pinyin"`, `"pinyin_names"` or `"jyutping"`.
#' @param tone How pinyin writes tones: `"mark"`, `"number"` or `"none"`.
#' @param japanese System for kana: `"icu"`, `"hepburn"`, `"kunrei"` or
#'   `"nihon"`.
#' @param korean System for Hangul: `"icu"` (the letter-for-letter variant
#'   of the Revised Romanization) or `"rr"` (the pronounced form).
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @references
#' Ministry of Culture and Tourism (2000), *The Romanization of Korean*,
#' notice 2000-8, published by the National Institute of Korean Language;
#' summarised at <https://en.wikipedia.org/wiki/Revised_Romanization_of_Korean>.
#'
#' Cabinet notice No. 1 of 1954, *Romaji no tsuzurikata* (Kunrei-shiki), and
#' ISO 3602:1989.
#' @seealso [cjk_zhuyin()] for Bopomofo, [cjk_simplify()] for Han script
#'   conversion, [cjk_segment()] for word boundaries.
#' @examples
#' # ICU by default: pinyin, kana, letter-for-letter Korean
#' cjk_romanize(c("\u4e2d\u6587", "\u3068\u3046\u304d\u3087\u3046",
#'                "\uc885\ub85c"))
#'
#' # named systems: Hepburn for kana, the pronounced Revised Romanization
#' cjk_romanize(c("\u3068\u3046\u304d\u3087\u3046", "\u307e\u3063\u3061\u3083"),
#'              japanese = "hepburn")
#' cjk_romanize(c("\uc885\ub85c", "\uc2e0\ub77c", "\ub3c5\ub9bd\ubb38"),
#'              korean = "rr")
#'
#' # pinyin with tone numbers, Jyutping, and surnames
#' cjk_romanize("\u4e2d\u6587", tone = "number")
#' cjk_romanize("\u5ee3\u6771\u8a71", chinese = "jyutping")
#' cjk_romanize("\u66fe", chinese = "pinyin_names")
#'
#' # plain ASCII, for a sort key or a file name
#' cjk_romanize("\u3068\u3046\u304d\u3087\u3046", japanese = "hepburn",
#'              ascii = TRUE)
#' @export
cjk_romanize <- function(x, ascii = FALSE,
                         chinese = c("pinyin", "pinyin_names", "jyutping"),
                         tone = c("mark", "number", "none"),
                         japanese = c("icu", "hepburn", "kunrei", "nihon"),
                         korean = c("icu", "rr")) {
  if (!is.logical(ascii) || length(ascii) != 1L || is.na(ascii)) {
    stop("`ascii` must be TRUE or FALSE.", call. = FALSE)
  }
  chinese <- .cjk_arg_match(chinese, c("pinyin", "pinyin_names", "jyutping"),
                            "chinese")
  tone <- .cjk_arg_match(tone, c("mark", "number", "none"), "tone")
  japanese <- .cjk_arg_match(japanese, c("icu", "hepburn", "kunrei", "nihon"),
                             "japanese")
  korean <- .cjk_arg_match(korean, c("icu", "rr"), "korean")
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  if (chinese == "pinyin" && tone == "mark" && japanese == "icu" &&
      korean == "icu") {
    # 0.2.0's behaviour, exactly: one ICU pass over the whole string
    return(.cjk_trans(x, if (ascii) "Any-Latin; Latin-ASCII" else "Any-Latin"))
  }
  cps <- .cjk_codepoints(x)
  r <- .cjk_class_runs(cps)
  rom <- .cjk_romanize_runs(r$text, r$class, chinese, tone, japanese, korean)
  # romanised Han is kept apart from letters on either side by a space
  k <- length(rom)
  if (k > 1L) {
    j <- seq_len(k - 1L)
    gap <- r$str[j] == r$str[j + 1L] &
      (r$class[j] == "han" | r$class[j + 1L] == "han") &
      grepl("[\\p{L}\\p{N}]$", rom[j], perl = TRUE) &
      grepl("^[\\p{L}\\p{N}]", rom[j + 1L], perl = TRUE)
    rom[j][gap] <- paste0(rom[j][gap], " ")
  }
  out <- .cjk_join_runs(rom, r$str, cps)
  if (ascii) {
    hit <- !is.na(out)
    out[hit] <- .cjk_trans(out[hit], "Latin-ASCII")
  }
  out
}


#' Annotate Chinese with Bopomofo
#'
#' `cjk_zhuyin()` writes the Mandarin reading of each Han character in
#' Zhuyin Fuhao (Bopomofo), the phonetic script taught in Taiwan, with its
#' tone marks. Everything that is not Han is left as it was.
#'
#' @details
#' The readings are ICU's pinyin, as in [cjk_romanize()], converted to
#' Bopomofo by ICU's `Latin-Bopomofo` transform, so the same limits apply: each
#' character is read alone, a character with two readings gets its commoner
#' one, and Japanese kanji are read as Chinese. Syllables are separated by
#' spaces. The first tone is unmarked, as Zhuyin writes it; the neutral tone
#' mark U+02D9 is put *before* the syllable, where the Ministry of
#' Education's standard places it, rather than after it, where ICU does.
#' Only Han runs are converted: `Latin-Bopomofo` would otherwise turn Latin
#' letters in the same string into Bopomofo too.
#'
#' @inheritParams has_cjk
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @seealso [cjk_romanize()] for pinyin.
#' @examples
#' # U+4E2D U+6587, "Chinese", and U+7684, a neutral-tone particle
#' cjk_zhuyin(c("\u4e2d\u6587", "\u6211\u7684"))
#'
#' # Latin text in the same string is left alone
#' cjk_zhuyin("R \u8a9e\u8a00")
#' @export
cjk_zhuyin <- function(x) {
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  cps <- .cjk_codepoints(x)
  r <- .cjk_class_runs(cps)
  han <- r$class == "han"
  if (any(han)) {
    z <- .cjk_trans(.cjk_trans(r$text[han], "Han-Latin"), "Latin-Bopomofo")
    # the neutral-tone dot goes before the syllable
    r$text[han] <- gsub("(\\S+)\u02d9", "\u02d9\\1", z, perl = TRUE)
  }
  .cjk_join_runs(r$text, r$str, cps)
}
