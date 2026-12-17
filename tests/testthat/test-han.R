# Han character data from the bundled Unihan release.
#
# Unlike the ICU-backed verbs, everything here reads data shipped in
# R/sysdata.rda, so the answers are the same on every machine and can be
# asserted exactly. The values below were checked against the Unihan 18.0.0
# text files, field by field.

test_that("the bundled data is the Unihan release the docs name", {
  u <- tidycjk:::unihan
  expect_identical(u$version, "18.0.0")
  # every sparse field is sorted and duplicate-free, which match() relies on
  for (nm in setdiff(names(u), c("version", "rs", "radicals"))) {
    expect_false(is.unsorted(u[[nm]]$cp, strictly = TRUE), info = nm)
  }
  expect_false(is.unsorted(u$rs$cp, strictly = TRUE))
  expect_length(u$rs$cp, 102999L)
  expect_true(all(u$rs$radical %in% 1:214))
  # the national lists have the sizes their standards give them
  expect_length(u$tgh$cp, 8105L)
  expect_length(u$korean_education$cp, 1800L)
  expect_length(u$joyo$cp, 2140L)          # 2,136 plus four JIS stand-ins
  expect_identical(sum(is.na(u$joyo$value)), 2136L)
  expect_length(u$jinmeiyo$cp, 864L)
})

test_that("cjk_han_info() returns one row per element with Unihan's values", {
  info <- cjk_han_info(c("\u4e2d", "\u5b78", "\u5b66", "\u7ea2", "\u540e"))
  expect_s3_class(info, "tbl_df")
  expect_identical(nrow(info), 5L)
  expect_identical(info$codepoint, c(0x4E2DL, 0x5B78L, 0x5B66L, 0x7EA2L,
                                     0x540EL))
  expect_identical(info$radical, c(2L, 39L, 39L, 120L, 30L))
  expect_identical(info$total_strokes, c(4L, 16L, 8L, 6L, 6L))
  expect_identical(info$residual_strokes, c(3L, 13L, 5L, 3L, 3L))
  # a simplified radical is reported in its simplified form
  expect_identical(info$radical_char[[4L]], "\u7e9f")
  expect_identical(info$radical_char[[1L]], "\u4e28")
  expect_identical(info$mandarin[[1L]], "zh\u014dng")
  expect_identical(info$cantonese[[1L]], "zung1")
  expect_identical(info$korean[[2L]], "\ud559")
  expect_identical(info$simplified[[2L]], "\u5b66")
  expect_identical(info$traditional[[3L]], "\u5b78")
  expect_identical(info$japanese_new[[2L]], "\u5b66")
  expect_identical(info$japanese_old[[3L]], "\u5b78")
  # U+540E is its own simplification and one of its traditional forms
  expect_identical(info$simplified[[5L]], "\u540e")
  expect_identical(info$traditional[[5L]], "\u540e \u5f8c")
  expect_identical(info$tgh_level, c(1L, NA, 1L, 1L, 1L))
  expect_identical(info$joyo, c(TRUE, FALSE, TRUE, FALSE, TRUE))
  # on'yomi in katakana, kun'yomi in hiragana
  expect_true(all(grepl("^[\u30a0-\u30ff ]+$", na.omit(info$japanese_on))))
  expect_true(all(grepl("^[\u3040-\u309f ]+$", na.omit(info$japanese_kun))))
})

test_that("the radical table covers every radical a character can have", {
  u <- tidycjk:::unihan
  key <- paste0(u$rs$radical, strrep("'", u$rs$simplified))
  expect_true(all(key %in% u$radicals$number))
  # the 214 plain radicals are the KangXi radicals' own ideographs, which
  # NFKC of the KangXi Radicals block gives independently
  plain <- u$radicals$ideograph[match(as.character(1:214), u$radicals$number)]
  kangxi <- stringi::stri_trans_nfkc(intToUtf8(0x2F00 + 0:213,
                                               multiple = TRUE))
  expect_identical(plain, kangxi)
})

test_that("cjk_han_info() handles non-Han, NA and empty input", {
  info <- cjk_han_info(c("a", NA, "\u3042"))
  expect_identical(info$codepoint, c(97L, NA, 0x3042L))
  expect_true(all(is.na(info$radical)))
  expect_identical(info$joyo, c(FALSE, NA, FALSE))
  expect_identical(info$korean_education, c(FALSE, NA, FALSE))
  empty <- cjk_han_info(character(0))
  expect_identical(nrow(empty), 0L)
  expect_identical(names(empty), names(info))
  # the four Joyo stand-ins are Joyo, as are the characters they stand for
  expect_true(all(cjk_han_info(c("\u53f1", "\U00020B9F"))$joyo))
})

test_that("cjk_han_info() wants one character per element", {
  expect_error(cjk_han_info("\u4e2d\u6587"), "one character per element")
  expect_error(cjk_han_info(c("\u4e2d", "")), "element 2 has 0")
  expect_error(cjk_han_info(list("\u4e2d")), "atomic vector")
  e <- tryCatch(cjk_han_info("ab"), error = function(e) e)
  expect_null(conditionCall(e))
  expect_match(conditionMessage(e), "cjk_ngrams", fixed = TRUE)
})

test_that("cjk_han_script() follows the four cases of UAX #38 3.7.1", {
  x <- c(
    "\u6211\u4eec",          # simplified only
    "\u6211\u5011",          # traditional only
    "\u4e2d\u6587",          # the same in both
    "\u4eec\u5011",          # one of each
    "\u540e",                # its own simplification: both
    "\u82e7",                # different words in each: both
    "abc", "", NA
  )
  expect_identical(cjk_han_script(x), c("simplified", "traditional", "both",
                                        "mixed", "both", "both", NA, NA,
                                        NA))
  expect_identical(cjk_han_script(character(0)), character(0))
  # the sets are disjoint and as large as the data says
  s <- tidycjk:::.cjk_han_sets()
  expect_length(intersect(s$simplified, s$traditional), 0L)
  expect_length(s$traditional, 6860L)
  expect_length(s$simplified, 6409L)
})

test_that("cjk_han_script() agrees with the ICU conversion on clean text", {
  # Converting a simplified-only string to traditional with ICU should make
  # it traditional, and back. This is the property, not a table lookup.
  simp <- c("\u6211\u4eec\u5b66\u4e60\u6c49\u5b57",
            "\u8fd9\u662f\u4e2d\u56fd")
  expect_identical(cjk_han_script(simp), c("simplified", "simplified"))
  expect_identical(cjk_han_script(cjk_traditionalize(simp)),
                   c("traditional", "traditional"))
  expect_identical(cjk_han_script(cjk_simplify(cjk_traditionalize(simp))),
                   c("simplified", "simplified"))
})

test_that("to_shinjitai() and to_kyujitai() use Unihan's pairs", {
  old <- "\u820a\u5b57\u9ad4"
  new <- "\u65e7\u5b57\u4f53"
  expect_identical(to_shinjitai(old), new)
  expect_identical(to_kyujitai(new), old)
  # the Japanese and Chinese simplifications differ
  expect_identical(to_shinjitai("\u5ee3"), "\u5e83")
  expect_false(identical(to_shinjitai("\u5ee3"), cjk_simplify("\u5ee3")))
  # U+5F01 has three old forms: folded in, left alone going out
  expect_identical(to_shinjitai(c("\u74e3", "\u8fa8", "\u8faf")),
                   rep("\u5f01", 3))
  expect_identical(to_kyujitai("\u5f01"), "\u5f01")
  # nothing else is touched
  expect_identical(to_shinjitai("abc \u3042 \uac00"), "abc \u3042 \uac00")
  expect_identical(to_shinjitai(c(NA, "")), c(NA, ""))
  expect_identical(to_kyujitai(character(0)), character(0))
})

test_that("every shinjitai pair round-trips", {
  u <- tidycjk:::unihan
  single <- !grepl(" ", u$jp_old$value, fixed = TRUE)
  newc <- intToUtf8(u$jp_old$cp[single], multiple = TRUE)
  expect_identical(to_shinjitai(to_kyujitai(newc)), newc)
  oldc <- intToUtf8(u$jp_new$cp, multiple = TRUE)
  expect_identical(nchar(to_shinjitai(oldc)), rep(1L, length(oldc)))
  expect_false(any(to_shinjitai(oldc) == oldc))
})
