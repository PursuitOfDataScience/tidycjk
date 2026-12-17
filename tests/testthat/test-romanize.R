# The romanisation systems tidycjk implements itself, and the dispatcher.
#
# Hepburn, Kunrei-shiki, Nihon-shiki, the Revised Romanization and Jyutping
# are this package's code over bundled data, so they are asserted exactly,
# against the examples their standards publish. Pinyin and Bopomofo are
# ICU's tables, which move between ICU versions, so those are asserted by
# property, as in test-transliterate.R.

rr <- function(x) cjk_romanize(x, korean = "rr")

test_that("the Revised Romanization reproduces the notice's examples", {
  # Ministry of Culture and Tourism notice 2000-8, chapters 2 and 3: every
  # example whose rule can be decided from the characters
  ex <- c(
    gumi = "\uad6c\ubbf8", yeongdong = "\uc601\ub3d9",
    baegam = "\ubc31\uc554", okcheon = "\uc625\ucc9c",
    hapdeok = "\ud569\ub355", hobeop = "\ud638\ubc95",
    wolgot = "\uc6d4\uacf6", beotkkot = "\ubc9a\uaf43",
    hanbat = "\ud55c\ubc2d", guri = "\uad6c\ub9ac", seorak = "\uc124\uc545",
    chilgok = "\uce60\uace1", imsil = "\uc784\uc2e4",
    ulleung = "\uc6b8\ub989", daegwallyeong = "\ub300\uad00\ub839",
    baengma = "\ubc31\ub9c8", jongno = "\uc885\ub85c",
    wangsimni = "\uc655\uc2ed\ub9ac", byeollae = "\ubcc4\ub0b4",
    silla = "\uc2e0\ub77c", haedoji = "\ud574\ub3cb\uc774",
    gachi = "\uac19\uc774", guchida = "\uad73\ud788\ub2e4",
    joko = "\uc88b\uace0", nota = "\ub193\ub2e4", nachi = "\ub0b3\uc9c0",
    mukho = "\ubb35\ud638", jiphyeonjeon = "\uc9d1\ud604\uc804",
    apgujeong = "\uc555\uad6c\uc815", nakdonggang = "\ub099\ub3d9\uac15",
    jukbyeon = "\uc8fd\ubcc0", nakseongdae = "\ub099\uc131\ub300",
    hapjeong = "\ud569\uc815", paldang = "\ud314\ub2f9",
    saetbyeol = "\uc0db\ubcc4", ulsan = "\uc6b8\uc0b0",
    gwanghuimun = "\uad11\ud76c\ubb38",
    # chapter 3, article 6: names of natural features, cultural properties
    # and structures, and article 3: proper nouns
    namsan = "\ub0a8\uc0b0", songnisan = "\uc18d\ub9ac\uc0b0",
    geumgang = "\uae08\uac15", dokdo = "\ub3c5\ub3c4",
    gyeongbokgung = "\uacbd\ubcf5\uad81",
    muryangsujeon = "\ubb34\ub7c9\uc218\uc804",
    yeonhwagyo = "\uc5f0\ud654\uad50",
    geungnakjeon = "\uadf9\ub77d\uc804", anapji = "\uc548\uc555\uc9c0",
    namhansanseong = "\ub0a8\ud55c\uc0b0\uc131",
    hwarangdae = "\ud654\ub791\ub300", bulguksa = "\ubd88\uad6d\uc0ac",
    hyeonchungsa = "\ud604\ucda9\uc0ac",
    dongnimmun = "\ub3c5\ub9bd\ubb38", ojukheon = "\uc624\uc8fd\ud5cc",
    chokseongnu = "\ucd09\uc11d\ub8e8", jongmyo = "\uc885\ubb18",
    dabotap = "\ub2e4\ubcf4\ud0d1", busan = "\ubd80\uc0b0",
    sejong = "\uc138\uc885"
  )
  expect_length(ex, 57L)
  expect_identical(rr(unname(ex)), names(ex))
})

test_that("the Revised Romanization applies the standard pronunciation", {
  ex <- c(
    annyeonghaseyo = "\uc548\ub155\ud558\uc138\uc694",
    hangungmal = "\ud55c\uad6d\ub9d0", dalgi = "\ub2ed\uc774",
    isseo = "\uc788\uc5b4", eopseo = "\uc5c6\uc5b4", anja = "\uc549\uc544",
    ana = "\uc54a\uc544", sireo = "\uc2eb\uc5b4",
    nonneun = "\ub193\ub294", ttulleun = "\ub6ab\ub294",
    malge = "\ub9d1\uac8c", gungmul = "\uad6d\ubb3c",
    geonneun = "\uac77\ub294", bammul = "\ubc25\ubb3c",
    chimnyak = "\uce68\ub7b5", dongnip = "\ub3c5\ub9bd",
    hyeomnyeok = "\ud611\ub825", kallal = "\uce7c\ub0a0",
    cheorwon = "\ucca0\uc6d0", bukhan = "\ubd81\ud55c",
    busan = "\ubd80\uc0b0", seoul = "\uc11c\uc6b8"
  )
  expect_identical(rr(unname(ex)), names(ex))
  # words are independent: no rule crosses a space
  expect_identical(rr("\ud55c\uad6d \ub9d0"), "hanguk mal")
})

test_that("the Revised Romanization's documented limits are as stated", {
  # n-insertion and the l+n exceptions need the word's structure, and verbs
  # aspirate where nouns keep the h; ?cjk_romanize names all of them. These
  # are the notice's four examples the characters cannot decide (officially
  # Hangnyeoul, allyak, Sinmunno, japyeo).
  expect_identical(rr(c("\ud559\uc5ec\uc6b8", "\uc54c\uc57d",
                        "\uc2e0\ubb38\ub85c", "\uc7a1\ud600")),
                   c("hagyeoul", "aryak", "sinmullo", "japhyeo"))
})

test_that("ICU's letter-for-letter Korean is still the default", {
  # The default must not change under 0.2.0 users: korean = "icu" is the
  # transliteration variant, which spells jamo rather than sounds.
  x <- c("\uc2e0\ub77c", "\ub3c5\ub9bd")
  expect_identical(cjk_romanize(x),
                   stringi::stri_trans_general(x, "Any-Latin"))
  expect_false(identical(cjk_romanize(x), rr(x)))
})

kana <- c(tokyo = "\u3068\u3046\u304d\u3087\u3046",
          osaka = "\u304a\u304a\u3055\u304b",
          shinbun = "\u3057\u3093\u3076\u3093", kitte = "\u304d\u3063\u3066",
          matcha = "\u307e\u3063\u3061\u3083",
          kohi = "\u30b3\u30fc\u30d2\u30fc",
          okasan = "\u304a\u304b\u3042\u3055\u3093",
          fujisan = "\u3075\u3058\u3055\u3093", wo = "\u3092",
          du = "\u3065", di = "\u3062", kinen = "\u304d\u3093\u3048\u3093",
          honya = "\u307b\u3093\u3084",
          isuzu = "\u3044\u3059\u309e",
          kawaii = "\u304b\u308f\u3044\u3044",
          violin = "\u30f4\u30a1\u30a4\u30aa\u30ea\u30f3",
          tea = "\u30c6\u30a3\u30fc",
          halfwidth = "\uff76\uff9e\uff97\uff7d")

test_that("modified Hepburn spells kana as the system does", {
  expect_identical(
    cjk_romanize(unname(kana), japanese = "hepburn"),
    c("t\u014dky\u014d", "\u014dsaka", "shinbun", "kitte", "matcha",
      "k\u014dh\u012b", "ok\u0101san", "fujisan", "o", "zu", "ji", "kin'en",
      "hon'ya", "isuzu", "kawaii", "vaiorin", "t\u012b", "garasu"))
  # without macrons, as English writes Tokyo
  expect_identical(cjk_romanize(kana[["tokyo"]], japanese = "hepburn",
                                ascii = TRUE), "tokyo")
})

test_that("Kunrei-shiki and Nihon-shiki differ where ISO 3602 says", {
  k <- cjk_romanize(unname(kana[c("tokyo", "shinbun", "matcha", "fujisan",
                                  "wo", "du", "di")]), japanese = "kunrei")
  expect_identical(k, c("t\u00f4ky\u00f4", "sinbun", "mattya", "huzisan",
                        "o", "zu", "zi"))
  n <- cjk_romanize(unname(kana[c("wo", "du", "di")]), japanese = "nihon")
  expect_identical(n, c("wo", "du", "di"))
})

test_that("katakana, hiragana and halfwidth katakana romanise alike", {
  h <- "\u3057\u3083\u3057\u3093"
  for (sys in c("hepburn", "kunrei", "nihon")) {
    expect_identical(cjk_romanize(to_katakana(h), japanese = sys),
                     cjk_romanize(h, japanese = sys))
  }
  # a leading iteration mark repeats nothing and is left as written
  expect_identical(cjk_romanize("\u30fd\u30a2", japanese = "hepburn"),
                   "\u30fda")
})

test_that("Jyutping comes from kCantonese, tones as numbers", {
  x <- "\u5ee3\u6771\u8a71"
  expect_identical(cjk_romanize(x, chinese = "jyutping"),
                   "gwong2 dung1 waa6")
  expect_identical(cjk_romanize(x, chinese = "jyutping", tone = "none"),
                   "gwong dung waa")
})

test_that("pinyin tone styles are what they claim", {
  x <- "\u4e2d\u6587\u5f88\u597d"
  num <- cjk_romanize(x, tone = "number")
  expect_true(grepl("^([a-z\u00fc]+[1-5]? ?)+$", num))
  expect_false(stringi::stri_detect_regex(stringi::stri_trans_nfd(num),
                                          "[\\u0300-\\u036f]"))
  none <- cjk_romanize(x, tone = "none")
  expect_false(grepl("[0-9]", none))
  expect_false(stringi::stri_detect_regex(stringi::stri_trans_nfd(none),
                                          "[\\u0300\\u0301\\u0304\\u030c]"))
  # tone numbers are applied to Han only, never to Latin text beside it
  expect_true(grepl("caf\u00e9", cjk_romanize("\u4e2d caf\u00e9",
                                              tone = "number")))
  expect_true(grepl("^[a-z\u0101-\u01dc ]+$",
                    cjk_romanize("\u66fe", chinese = "pinyin_names")))
})

test_that("mixed scripts are routed and Han is spaced from letters", {
  out <- cjk_romanize("abc\u4e2d\u6587def", japanese = "hepburn")
  expect_match(out, "^abc [^ ].* def$")
  out <- cjk_romanize("\u65e5\u672c\u8a9e\u3067\u3059", japanese = "hepburn")
  expect_match(out, " desu$")
  expect_identical(cjk_romanize("\uc11c\uc6b8\uc5d0 \uac00\uc694",
                                korean = "rr"), "seoure gayo")
})

test_that("cjk_romanize() keeps the vector contract on every path", {
  for (args in list(list(), list(japanese = "hepburn"), list(korean = "rr"),
                    list(chinese = "jyutping"))) {
    f <- function(x) do.call(cjk_romanize, c(list(x), args))
    expect_identical(f(c(NA, "")), c(NA, ""))
    expect_identical(f(character(0)), character(0))
    expect_identical(f("plain ascii"), "plain ascii")
  }
  expect_error(cjk_romanize("a", chinese = "wade"), "`chinese` must be one")
  expect_error(cjk_romanize("a", japanese = "x"), "`japanese` must be one")
  expect_error(cjk_romanize("a", korean = "mr"), "`korean` must be one")
  expect_error(cjk_romanize("a", tone = 1), "`tone` must be one")
})

test_that("cjk_zhuyin() writes Bopomofo for Han only", {
  z <- cjk_zhuyin(c("\u4e2d\u6587", "R \u8a9e\u8a00", NA, ""))
  expect_true(stringi::stri_detect_regex(z[[1L]], "^[\\p{Bopomofo}\\u02c7\\u02ca\\u02cb\\u02d9 ]+$"))
  expect_match(z[[2L]], "^R ")
  expect_identical(z[3:4], c(NA, ""))
  # the neutral-tone dot comes before its syllable, never after
  dot <- cjk_zhuyin("\u6211\u7684")
  if (grepl("\u02d9", dot)) {
    expect_false(grepl("\\p{Bopomofo}\u02d9", dot, perl = TRUE))
  }
  expect_identical(cjk_zhuyin(character(0)), character(0))
})
