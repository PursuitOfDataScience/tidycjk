# CJK numerals, written and read.
#
# Three independent checks. Japanese and Korean are compared with ICU's own
# RuleBasedNumberFormat output, stored in fixtures/numerals-icu.csv by
# data-raw/numerals-oracle.py (stringi does not expose RBNF, so ICU cannot
# be asked from R). Chinese, which follows the school reading rules rather
# than CLDR's, is compared with a second implementation of those rules
# written as string rewriting, and with ICU wherever the two conventions
# coincide. And everything written is read back.

oracle <- function() {
  path <- test_path("fixtures", "numerals-icu.csv")
  utils::read.csv(path, comment.char = "#", colClasses = "character",
                  encoding = "UTF-8")
}

rule_sets <- list(
  "ja %spellout-cardinal" = c("ja", "cardinal"),
  "ja %spellout-cardinal-financial" = c("ja", "financial"),
  "ko %spellout-cardinal-sinokorean" = c("ko", "cardinal"),
  "ko %spellout-cardinal-financial" = c("ko", "financial"),
  "ko %spellout-cardinal-native" = c("ko", "native"),
  "zh %spellout-cardinal" = c("zh", "cardinal"),
  "zh %spellout-cardinal-financial" = c("zh", "financial"),
  "zh_Hant %spellout-cardinal" = c("zh-Hant", "cardinal"),
  "zh_Hant %spellout-cardinal-financial" = c("zh-Hant", "financial")
)

test_that("Japanese and Korean match ICU's spellout exactly", {
  f <- oracle()
  expect_gt(nrow(f), 10000L)
  for (k in names(rule_sets)[1:5]) {
    sub <- f[paste(f$locale, f$ruleset) == k, ]
    got <- cjk_numerals(sub$number, rule_sets[[k]][[1L]], rule_sets[[k]][[2L]])
    if (k == "ko %spellout-cardinal-native") {
      # CLDR writes 11 to 19 with a space, yeol hana; Korean orthography
      # writes one word, which is the one deliberate difference
      teen <- sub$number %in% as.character(11:19)
      expect_identical(got[!teen], sub$icu[!teen], info = k)
      expect_identical(got[teen], gsub(" ", "", sub$icu[teen]), info = k)
    } else {
      expect_identical(got, sub$icu, info = k)
    }
  }
})

# The Chinese school rule as string rewriting: write every place out, then
# delete what the rule says is not read. A different algorithm from the
# group walk in R/numerals.R, so agreement means something.
ref_zh <- function(n, spec, head_one) {
  s <- formatC(n, format = "f", digits = 0, big.mark = "")
  if (s == "0") return(spec$digits[[1L]])
  d <- as.integer(strsplit(s, "")[[1L]])
  p <- rev(seq_along(d) - 1L)
  tok <- character(0)
  for (i in seq_along(d)) {
    tok <- c(tok, if (d[[i]] == 0) "Z" else
      paste0(spec$digits[[d[[i]] + 1L]], c("", spec$small)[p[[i]] %% 4 + 1L]))
    if (p[[i]] %% 4 == 0 && p[[i]] > 0) tok <- c(tok, spec$big[[p[[i]] %/% 4]])
  }
  x <- paste(tok, collapse = "")
  bigs <- paste(spec$big, collapse = "")
  x <- gsub(paste0("ZZZZ([", bigs, "])"), "ZZZZ", x)   # an empty group
  x <- gsub(paste0("Z+([", bigs, "])"), "\\1", x)      # zeros ending a group
  x <- sub("Z+$", "", x)
  x <- gsub("Z+", spec$digits[[1L]], x)                # one zero per gap
  if (!head_one) x <- sub(paste0("^", spec$digits[[2L]], spec$small[[1L]]),
                          spec$small[[1L]], x)
  x
}

test_that("Chinese follows the school reading rules", {
  f <- oracle()
  for (k in names(rule_sets)[6:9]) {
    lang <- rule_sets[[k]][[1L]]
    style <- rule_sets[[k]][[2L]]
    sub <- f[paste(f$locale, f$ruleset) == k, ]
    got <- cjk_numerals(sub$number, lang, style)
    int <- !grepl("[.-]", sub$number)
    spec <- tidycjk:::.cjk_numeral_spec(lang, style)
    ref <- vapply(as.numeric(sub$number[int]), ref_zh, character(1),
                  spec = spec, head_one = style == "financial")
    expect_identical(got[int], ref, info = k)
    # Below 10^8 the school rule and CLDR's coincide, apart from the
    # financial head, which writes the digit before ten
    below <- int & as.numeric(sub$number) < 1e8
    icu <- sub$icu
    if (style == "financial") {
      icu <- sub(paste0("^", spec$small[[1L]]),
                 paste0(spec$digits[[2L]], spec$small[[1L]]), icu)
    }
    expect_identical(got[below], icu[below], info = k)
  }
})

test_that("the two documented departures from CLDR are what they say", {
  # a zero is read across an empty myriad: one yi, zero, one wan
  expect_identical(cjk_numerals(100010000),
                   "\u4e00\u4ebf\u96f6\u4e00\u4e07")
  # the PBoC example: 107,000 in the financial style
  expect_identical(cjk_numerals(107000, style = "financial"),
                   "\u58f9\u62fe\u4e07\u67d2\u4edf")
  # and the ordinary head of a number keeps its bare ten
  expect_identical(cjk_numerals(c(10, 15, 110)),
                   c("\u5341", "\u5341\u4e94", "\u4e00\u767e\u4e00\u5341"))
})

test_that("decimals, negatives and the digits style", {
  expect_identical(cjk_numerals(c(3.05, -5, 0.5)),
                   c("\u4e09\u70b9\u96f6\u4e94", "\u8d1f\u4e94",
                     "\u96f6\u70b9\u4e94"))
  expect_identical(cjk_numerals(3.14, "ja"), "\u4e09\u30fb\u4e00\u56db")
  expect_identical(cjk_numerals(2026, style = "digits"),
                   "\u4e8c\u3007\u4e8c\u516d")
  # character input keeps leading zeros and trailing fraction zeros
  expect_identical(cjk_numerals("007", style = "digits"),
                   "\u3007\u3007\u4e03")
  expect_identical(cjk_numerals("1.50"), "\u4e00\u70b9\u4e94\u96f6")
  expect_identical(cjk_numerals("1010", "ko", "digits"),
                   "\uc77c\uacf5\uc77c\uacf5")
  # -0 has no sign worth reading
  expect_identical(cjk_numerals(c(-0, 0)), rep("\u96f6", 2))
  # a double is read to 15 significant digits, so 0.1 is 0.1
  expect_identical(cjk_numerals(0.1), "\u96f6\u70b9\u4e00")
})

test_that("cjk_numerals() validates its input", {
  expect_identical(cjk_numerals(c(1, NA)), c("\u4e00", NA))
  expect_identical(cjk_numerals(NA), NA_character_)
  expect_identical(cjk_numerals(numeric(0)), character(0))
  expect_error(cjk_numerals(Inf), "finite")
  expect_error(cjk_numerals(2^53), "2\\^53")
  expect_error(cjk_numerals("12a"), "plain decimal numbers")
  expect_error(cjk_numerals(factor(1)), "numeric")
  expect_error(cjk_numerals(list(1)), "numeric")
  expect_error(cjk_numerals(1, "xx"), "`language` must be one of")
  expect_error(cjk_numerals(1, style = "roman"), "`style` must be one of")
  expect_error(cjk_numerals(1, "ja", "native"), "Korean only")
  # the digits style has no ceiling, being positional
  expect_identical(nchar(cjk_numerals(strrep("9", 40), style = "digits")),
                   40L)
  for (expr in list(quote(cjk_numerals(Inf)), quote(cjk_numerals("x")),
                    quote(cjk_numerals(1, "ja", "native")))) {
    e <- tryCatch(eval(expr), error = function(e) e)
    expect_null(conditionCall(e))
  }
})

test_that("everything written is read back, in every language and style", {
  f <- oracle()
  set.seed(20261216)
  n <- c(as.numeric(unique(f$number[!grepl("[.-]", f$number)])),
         floor(runif(500) * 10^runif(500, 0, 15.9)), 2^53 - 1)
  combos <- list(c("zh", "cardinal"), c("zh", "financial"), c("zh", "digits"),
                 c("zh-Hant", "cardinal"), c("zh-Hant", "financial"),
                 c("ja", "cardinal"), c("ja", "financial"), c("ja", "digits"),
                 c("ko", "cardinal"), c("ko", "financial"), c("ko", "digits"),
                 c("ko", "native"))
  for (cb in combos) {
    back <- cjk_parse_numerals(cjk_numerals(n, cb[[1L]], cb[[2L]]))
    expect_identical(back, n, info = paste(cb, collapse = " "))
  }
  dec <- c(-3.05, 0.5, 12.001, -0.25)
  for (cb in combos) {
    back <- cjk_parse_numerals(cjk_numerals(dec, cb[[1L]], cb[[2L]]))
    expect_equal(back, dec, info = paste(cb, collapse = " "))
  }
})

test_that("cjk_parse_numerals() reads the common written forms", {
  x <- c("\u4e09\u5343\u4e94\u767e",                 # 3500
         "\u58f9\u4f70",                             # financial 100
         "\u4e8c\u3007\u4e8c\u516d",                 # 2026 digit by digit
         "\u4e8c\u96f6\u4e8c\u516d",                 # with U+96F6 for zero
         "1.5\u4e07",                                # Arabic with a unit
         "\uff11\uff12\uff13",                       # fullwidth digits
         "1,234\u4e07",                              # grouping comma
         "\u4e00\u4ebf\u4e8c\u5343\u4e07",           # 120,000,000
         "\u4e09\u4e07\u4ebf",                       # wan-yi compound
         "\u5eff\u4e94",                             # twenty-five
         "\u4e24\u4e07",                             # liang wan
         "\u8d1f\u4e09\u70b9\u4e00\u56db",           # -3.14
         "\u30de\u30a4\u30ca\u30b9\u4e94",           # -5 in Japanese
         "\uc0bc\ucc9c",                             # Korean 3000
         "\ub9cc \uc774\ucc9c",                      # 12,000 with a space
         "\uc77c\uc5b5 \ub9cc",                      # 100,010,000
         "\uc2a4\ubb3c\ub2e4\uc12f",                 # native 25
         "\uc5f4 \ud558\ub098",                      # CLDR's spaced native
         " \u5341 ")                                 # surrounding space
  expect_equal(cjk_parse_numerals(x),
               c(3500, 100, 2026, 2026, 15000, 123, 12340000, 1.2e8, 3e12,
                 25, 20000, -3.14, -5, 3000, 12000, 100010000, 25, 11, 10))
})

test_that("cjk_parse_numerals() reads the shortened spoken form literally", {
  # liang wan wu: 20,005 as written, 25,000 in colloquial Chinese
  expect_identical(cjk_parse_numerals("\u4e24\u4e07\u4e94"), 20005)
})

test_that("what is not a numeral is NA, with one warning", {
  expect_warning(v <- cjk_parse_numerals(c("\u4e00\u7dd2", "abc", "3")),
                 "2 element\\(s\\)")
  expect_identical(v, c(NA, NA, 3))
  # units in the wrong order are not a numeral
  expect_warning(v <- cjk_parse_numerals(c("\u5343\u5343", "\u767e\u5343")))
  expect_identical(v, c(NA_real_, NA_real_))
  # missing and empty are NA without a warning, as for as.numeric()
  expect_silent(v <- cjk_parse_numerals(c(NA, "", "  ")))
  expect_identical(v, rep(NA_real_, 3))
  expect_identical(cjk_parse_numerals(character(0)), numeric(0))
  expect_error(cjk_parse_numerals(list("\u4e00")), "atomic vector")
})
