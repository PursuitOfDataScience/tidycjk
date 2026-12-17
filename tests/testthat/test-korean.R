# Korean helpers: initial consonants, particles and Hanja readings.

test_that("cjk_choseong() takes each syllable's initial consonant", {
  expect_identical(cjk_choseong("\ub300\ud55c\ubbfc\uad6d"),
                   "\u3137\u314e\u3141\u3131")
  # everything else is kept, so the result lines up with the input
  expect_identical(cjk_choseong("\ub744\uc5b4 \uc4f0\uae30 OK"),
                   "\u3138\u3147 \u3146\u3131 OK")
  expect_identical(cjk_choseong(c(NA, "")), c(NA, ""))
  expect_identical(cjk_choseong(character(0)), character(0))
})

test_that("all 11,172 syllables map to one of the 19 initials", {
  syl <- intToUtf8(0xAC00:0xD7A3, multiple = TRUE)
  ch <- utf8ToInt(paste(cjk_choseong(syl), collapse = ""))
  expect_length(ch, 11172L)
  expect_setequal(unique(ch), tidycjk:::.CJK_CHOSEONG)
  # and agrees with the jamo decomposition: NFKC folds each compatibility
  # jamo to its conjoining twin, which is the first jamo of the syllable
  first <- vapply(cjk_jamo(syl), `[[`, character(1), 1L)
  expect_identical(stringi::stri_trans_nfkc(cjk_choseong(syl)), first)
})

test_that("cjk_josa() chooses by the final sound", {
  w <- c("\uc0ac\uacfc", "\ucc45", "\uc11c\uc6b8")   # apple, book, Seoul
  expect_identical(cjk_josa(w, "\uc744/\ub97c"),
                   paste0(w, c("\ub97c", "\uc744", "\uc744")))
  expect_identical(cjk_josa(w, "\uc740/\ub294"),
                   paste0(w, c("\ub294", "\uc740", "\uc740")))
  expect_identical(cjk_josa(w, "\uc774/\uac00"),
                   paste0(w, c("\uac00", "\uc774", "\uc774")))
  expect_identical(cjk_josa(w, "\uc640/\uacfc"),
                   paste0(w, c("\uc640", "\uacfc", "\uacfc")))
  # (eu)ro: a final l counts as a vowel
  expect_identical(cjk_josa(w, "\uc73c\ub85c"),
                   paste0(w, c("\ub85c", "\uc73c\ub85c", "\ub85c")))
  # either form, in either order, names the same particle
  expect_identical(cjk_josa(w, "\ub97c"), cjk_josa(w, "\uc744/\ub97c"))
  expect_identical(cjk_josa(w, "\ub97c/\uc744"), cjk_josa(w, "\uc744"))
})

test_that("cjk_josa() reads numbers and Hanja as they are said", {
  n <- c("3", "2", "10", "100", "1000", "10000", "7", "0", "3.5", "\uff13")
  # sam, i, sip, baek, cheon, man, chil, yeong, sam-jeom-o, sam
  expect_identical(cjk_josa(n, "\uc774/\uac00"),
                   paste0(n, c("\uc774", "\uac00", "\uc774", "\uc774",
                               "\uc774", "\uc774", "\uc774", "\uc774",
                               "\uac00", "\uc774")))
  # chil ends in l, so (eu)ro takes ro
  expect_identical(cjk_josa("7", "\uc73c\ub85c"), "7\ub85c")
  # U+570B is read guk
  expect_identical(cjk_josa("\u570b", "\uc740/\ub294"), "\u570b\uc740")
  # closing brackets and quotes are looked through
  expect_identical(cjk_josa("(\ucc45)", "\uc744"), "(\ucc45)\uc744")
})

test_that("cjk_josa() writes both forms when the sound is unknown", {
  expect_identical(cjk_josa("Excel", "\uc744/\ub97c"),
                   "Excel\uc744(\ub97c)")
  expect_identical(cjk_josa("Excel", "\uc73c\ub85c"), "Excel(\uc73c)\ub85c")
  expect_identical(cjk_josa(c(NA, "\ucc45"), "\uc744")[[1L]], NA_character_)
  expect_identical(cjk_josa(character(0), "\uc744"), character(0))
})

test_that("cjk_josa() validates the particle", {
  expect_error(cjk_josa("a", "\uc758"), "Korean particle")
  expect_error(cjk_josa("a", c("\uc744", "\ub97c")), "single string")
  expect_error(cjk_josa("a", NA_character_), "single string")
  e <- tryCatch(cjk_josa("a", "x"), error = function(e) e)
  expect_null(conditionCall(e))
})

test_that("to_hangul() reads Hanja and applies the orthography", {
  x <- c("\u5927\u97d3\u6c11\u570b",   # Daehanminguk
         "\u52de\u52d5",               # nodong: initial r becomes n
         "\u6bd4\u7387",               # biyul: ryul after a vowel
         "\u78ba\u7387",               # hwangnyul spelled hwakryul
         "\u674e",                     # I: initial r before i drops
         "\u5973\u5b50",               # yeoja: initial n before yeo drops
         "\u4e0d\u52d5\u7523",         # budongsan: bu before d
         "\u4e0d\u53ef\u80fd",         # bulganeung
         "\u4f5b\u9053",               # buldo: only U+4E0D changes
         "\u7f85\u5217")               # nayeol: yeol after a vowel
  expect_identical(to_hangul(x),
                   c("\ub300\ud55c\ubbfc\uad6d", "\ub178\ub3d9",
                     "\ube44\uc728", "\ud655\ub960", "\uc774",
                     "\uc5ec\uc790", "\ubd80\ub3d9\uc0b0",
                     "\ubd88\uac00\ub2a5", "\ubd88\ub3c4",
                     "\ub098\uc5f4"))
  # North Korean orthography keeps the readings in their own right
  expect_identical(to_hangul(c("\u674e", "\u5973\u5b50", "\u6bd4\u7387"),
                             initial_law = FALSE),
                   c("\ub9ac", "\ub140\uc790", "\ube44\ub960"))
})

test_that("to_hangul() leaves everything else alone", {
  expect_identical(to_hangul("\u97d3\u570b\uc758 \u9996\u90fd"),
                   "\ud55c\uad6d\uc758 \uc218\ub3c4")
  # a kanji with no Korean reading stays
  expect_identical(to_hangul("\u50cd"), "\u50cd")
  expect_identical(to_hangul(c(NA, "", "abc")), c(NA, "", "abc"))
  expect_identical(to_hangul(character(0)), character(0))
  expect_error(to_hangul("a", initial_law = NA), "`initial_law`")
})
