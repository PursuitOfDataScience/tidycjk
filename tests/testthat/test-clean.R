# Spacing and cleanup: squish, autospace, extraction, ruby, iteration marks
# and vertical layout. All of it is this package's logic over Unicode
# properties that do not move between ICU versions, so outputs are exact.

test_that("cjk_squish() joins CJK lines without a space, as the W3C does", {
  # CSS Text Level 3's own example
  x <- paste0("\u9019\u500b\u6bb5\u843d\u662f\u90a3\u9ebc\u9577\uff0c\n",
              "\u5728\u4e00\u884c\u5beb\u4e0d\u884c\u3002\u6700\u597d\n",
              "\u7528\u4e09\u884c\u5beb\u3002")
  expect_identical(cjk_squish(x), gsub("\n", "", x, fixed = TRUE))
  # English and Korean lines are joined with a space
  expect_identical(cjk_squish(c("broken\n  line", "\uc548\ub155\n\ud558")),
                   c("broken line", "\uc548\ub155 \ud558"))
  # a break with Latin on one side becomes a space
  expect_identical(cjk_squish("\u4e2d\u6587\n\nEnglish"), "\u4e2d\u6587 English")
  # CRLF, the line separator and runs of breaks are all breaks
  expect_identical(cjk_squish("\u4e2d\r\n\u6587\u2028\u5b57"),
                   "\u4e2d\u6587\u5b57")
  # the zero-width space removes the break on either side of it
  expect_identical(cjk_squish("a\u200b\nb"), "a\u200bb")
})

test_that("cjk_squish() collapses typed spaces unless told otherwise", {
  expect_identical(cjk_squish("  \u4e2d \t \u6587  "), "\u4e2d \u6587")
  expect_identical(cjk_squish("\u4e2d \u6587", breaks_only = FALSE),
                   "\u4e2d\u6587")
  expect_identical(cjk_squish("a  b", breaks_only = FALSE), "a b")
  # the ideographic space is content, inside and at the ends
  expect_identical(cjk_squish("\u3000\u5c71\u7530\u3000\u592a\u90ce \n"),
                   "\u3000\u5c71\u7530\u3000\u592a\u90ce")
})

test_that("cjk_squish() keeps the vector contract and a leading BOM", {
  expect_identical(cjk_squish(c(NA, "", "   ")), c(NA, "", ""))
  expect_identical(cjk_squish(character(0)), character(0))
  expect_identical(cjk_squish("\ufeff a \n b"), "\ufeffa b")
  expect_error(cjk_squish("a", breaks_only = NA), "`breaks_only`")
  # idempotent
  x <- c("\u4e2d\n\u6587 a\n b", "\uc548 \n \ub155")
  expect_identical(cjk_squish(cjk_squish(x)), cjk_squish(x))
})

test_that("cjk_autospace() separates ideographs from Latin and digits", {
  x <- paste0("\u6211\u7528R\u548cPython\u505a\u6570\u636e\u5206\u6790",
              "\uff0c\u51c6\u786e\u7387\u4e3a95%")
  expect_identical(cjk_autospace(x),
                   paste0("\u6211\u7528 R \u548c Python \u505a\u6570\u636e",
                          "\u5206\u6790\uff0c\u51c6\u786e\u7387\u4e3a 95%"))
  expect_identical(cjk_autospace("iPhone\u3092\u8cb7\u3063\u305f"),
                   "iPhone \u3092\u8cb7\u3063\u305f")
  # the prolonged sound mark is part of the katakana word
  expect_identical(cjk_autospace("\u30b3\u30fc\u30d2\u30fcCafe"),
                   "\u30b3\u30fc\u30d2\u30fc Cafe")
})

test_that("cjk_autospace() leaves alone what CSS and Korean leave alone", {
  same <- c("\u4f7f\u7528 R \u8a9e\u8a00",    # already spaced
            "\uac00a",                         # Hangul
            "\uff21\u4e2d",                    # fullwidth letter
            "\u4e2d\uff11",                    # fullwidth digit
            "\u4e2d\u3002A",                   # punctuation between
            "\u300cA\u300d")                   # brackets between
  expect_identical(cjk_autospace(same), same)
  # marks stay with their base: the space goes after them
  expect_identical(cjk_autospace("\u8fbb\U000E0100A"), "\u8fbb\U000E0100 A")
  expect_identical(cjk_autospace("e\u0301\u4e2d"), "e\u0301 \u4e2d")
  expect_identical(cjk_autospace(c(NA, "")), c(NA, ""))
  # idempotent
  x <- "\u4e2dR\u65871\u5b57"
  expect_identical(cjk_autospace(cjk_autospace(x)), cjk_autospace(x))
  expect_identical(cjk_autospace("\ufeff\u4e2dR"), "\ufeff\u4e2d R")
})

test_that("cjk_extract() returns runs of the scripts asked for", {
  x <- paste0("\u30b8\u30e7\u30f3\u30fb\u30b9\u30df\u30b9\u306f",
              "\u30b3\u30fc\u30d2\u30fc\u304c\u597d\u304d")
  expect_identical(cjk_extract(x, "katakana")[[1L]],
                   c("\u30b8\u30e7\u30f3\u30fb\u30b9\u30df\u30b9",
                     "\u30b3\u30fc\u30d2\u30fc"))
  expect_identical(cjk_extract(x, "han")[[1L]], "\u597d")
  # several scripts join one run; NULL is every CJK character
  expect_identical(cjk_extract("\u65e5\u672c\u306e\u5fc3",
                               c("han", "kana"))[[1L]],
                   "\u65e5\u672c\u306e\u5fc3")
  expect_identical(cjk_extract("R \u3068 Python \u3067")[[1L]],
                   c("\u3068", "\u3067"))
  expect_identical(cjk_extract(c("abc", NA), "han"),
                   list(character(0), NA_character_))
  expect_identical(cjk_extract(character(0)), list())
  expect_error(cjk_extract("a", "latin"), "`script` must be NULL or")
  expect_error(cjk_extract("a", character(0)), "`script` must be NULL or")
})

test_that("cjk_strip_ruby() follows Aozora Bunko's notation", {
  aozora <- paste0("\u9752\u7a7a\u6587\u5eab\u300a\u3042\u304a\u305e",
                   "\u3089\u3076\u3093\u3053\u300b")
  expect_identical(cjk_strip_ruby(aozora), "\u9752\u7a7a\u6587\u5eab")
  expect_identical(cjk_strip_ruby(aozora, keep = "ruby"),
                   "\u3042\u304a\u305e\u3089\u3076\u3093\u3053")
  # a bar marks a base of mixed kinds
  bar <- paste0("\u9727\u306e\uff5c\u30ed\u30f3\u30c9\u30f3\u8b66\u8996",
                "\u5e81\u300a\u30b9\u30b3\u30c3\u30c8\u30e9\u30f3\u30c9",
                "\u30e4\u30fc\u30c9\u300b")
  expect_identical(cjk_strip_ruby(bar),
                   "\u9727\u306e\u30ed\u30f3\u30c9\u30f3\u8b66\u8996\u5e81")
  expect_identical(cjk_strip_ruby(bar, keep = "ruby"),
                   paste0("\u9727\u306e\u30b9\u30b3\u30c3\u30c8\u30e9",
                          "\u30f3\u30c9\u30e4\u30fc\u30c9"))
  # the five characters Aozora counts as kanji, from the manual's example
  five <- paste0("\u3006\u5207\u300a\u3057\u3081\u304d\u308a\u300b\u3092",
                 "\u3001\u5e02\u30f6\u8c37\u300a\u3044\u3061\u304c\u3084",
                 "\u300b\u304b\u3089\u8ee2\u3005\u300a\u3066\u3093\u3066",
                 "\u3093\u300b\u3068")
  expect_identical(cjk_strip_ruby(five, keep = "ruby"),
                   paste0("\u3057\u3081\u304d\u308a\u3092\u3001\u3044",
                          "\u3061\u304c\u3084\u304b\u3089\u3066\u3093",
                          "\u3066\u3093\u3068"))
})

test_that("cjk_strip_ruby() handles notes, gaiji and HTML", {
  note <- paste0("\u7c60\u300a\u3056\u308b\u300b\uff3b\uff03\u30eb\u30d3",
                 "\u306f\u5e95\u672c\u3067\u306f\u300c\u3055\u308b\u300d",
                 "\uff3d\u3092")
  expect_identical(cjk_strip_ruby(note), "\u7c60\u3092")
  expect_identical(cjk_strip_ruby(note, notes = FALSE),
                   sub("\u300a\u3056\u308b\u300b", "", note))
  # a gaiji annotation is part of the kanji run it sits in
  gaiji <- paste0("\u7f6e\u3044\u305f\u203b\uff3b\uff03\u300c\u6728\uff0b",
                  "\u970a\u300d\u3001\u7b2c3\u6c34\u6e961-86-29\uff3d",
                  "\u5b50\u7a93\u300a\u308c\u3093\u3058\u307e\u3069\u300b")
  expect_identical(cjk_strip_ruby(gaiji), "\u7f6e\u3044\u305f\u203b\u5b50\u7a93")
  expect_identical(cjk_strip_ruby(gaiji, keep = "ruby"),
                   "\u7f6e\u3044\u305f\u308c\u3093\u3058\u307e\u3069")
  html <- c("<ruby>\u6f22\u5b57<rt>\u304b\u3093\u3058</rt></ruby>!",
            paste0("<ruby><rb>\u6f22</rb><rp>(</rp><rt>\u304b\u3093</rt>",
                   "<rp>)</rp></ruby>"),
            "<b>no ruby</b>")
  expect_identical(cjk_strip_ruby(html),
                   c("\u6f22\u5b57!", "\u6f22", "<b>no ruby</b>"))
  expect_identical(cjk_strip_ruby(html, keep = "ruby"),
                   c("\u304b\u3093\u3058!", "\u304b\u3093", "<b>no ruby</b>"))
  expect_identical(cjk_strip_ruby(c(NA, "")), c(NA, ""))
  expect_error(cjk_strip_ruby("a", keep = "x"), "`keep` must be one of")
  expect_error(cjk_strip_ruby("a", notes = 1), "`notes`")
})

test_that("cjk_expand_iteration() writes the repeated character out", {
  x <- c("\u4eba\u3005", "\u6642\u3005", "\u3044\u3059\u309e",
         "\u90e8\u5206\u3005\u3005", "\u30cf\u30fd", "\u3076\u309d",
         "\u3076\u309e", "\u3005", "\u5c71\u303b")
  expect_identical(cjk_expand_iteration(x),
                   c("\u4eba\u4eba", "\u6642\u6642", "\u3044\u3059\u305a",
                     "\u90e8\u5206\u90e8\u5206", "\u30cf\u30cf",
                     "\u3076\u3075", "\u3076\u3076", "\u3005",
                     "\u5c71\u5c71"))
  expect_identical(cjk_expand_iteration(c(NA, "", "abc")), c(NA, "", "abc"))
})

test_that("cjk_vertical() stacks characters and turns punctuation", {
  expect_identical(cjk_vertical("\u6771\u4eac\u300112\u6708"),
                   "\u6771\n\u4eac\n\ufe11\n12\n\u6708")
  expect_identical(cjk_vertical("\u300c\u30b3\u30fc\u30d2\u30fc\u300d",
                                sep = " "),
                   "\ufe41 \u30b3 \ufe31 \u30d2 \ufe31 \ufe42")
  expect_identical(cjk_vertical("\uff08\u6ce8\uff09", sep = ""),
                   "\ufe35\u6ce8\ufe36")
  # three digits are stacked; combine = 0 stacks two as well
  expect_identical(cjk_vertical("123", sep = " "), "1 2 3")
  expect_identical(cjk_vertical("12", combine = 0, sep = " "), "1 2")
  # a space ends a run and is dropped
  expect_identical(cjk_vertical("a b", sep = "|"), "a|b")
  # a variation sequence is one character
  expect_identical(cjk_vertical("\u8fbb\U000E0100\u3055", sep = "|"),
                   "\u8fbb\U000E0100|\u3055")
  expect_identical(cjk_vertical(c(NA, "")), c(NA, ""))
  expect_error(cjk_vertical("a", combine = -1), "`combine`")
  expect_error(cjk_vertical("a", sep = NA), "`sep`")
})

test_that("every vertical form maps back to what it stands for", {
  vm <- tidycjk:::.cjk_vertical_map()
  from <- intToUtf8(vm$from, multiple = TRUE)
  to <- intToUtf8(vm$to, multiple = TRUE)
  # the prolonged sound mark is the one pair not from a decomposition
  dec <- vm$from != 0x30FCL
  expect_identical(stringi::stri_trans_nfkc(to[dec]),
                   stringi::stri_trans_nfkc(from[dec]))
  expect_true(all(vm$to >= 0xFE10L & vm$to <= 0xFE4FL))
})
