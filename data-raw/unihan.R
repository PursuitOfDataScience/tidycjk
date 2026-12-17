# Build R/sysdata.rda from the Unihan database.
#
# NOT RUN AT BUILD, CHECK OR RUN TIME. `data-raw/` is in .Rbuildignore. Run it
# by hand from the package root after each Unicode release:
#
#   source("data-raw/unihan.R")
#   build_unihan()
#
# It downloads one pinned file, Unihan.zip for UNIHAN_VERSION (about 8 MB),
# parses the fields listed below with base R only, and writes the result to
# R/sysdata.rda with xz compression. Nothing is hand-written: every value in
# the bundled data is a field of the Unihan database, reshaped but not edited.
#
# Licence
# -------
# The Unihan database is part of the Unicode Character Database and is
# distributed under the Unicode License v3, which permits redistribution with
# the copyright and permission notice. That notice is reproduced in
# inst/COPYRIGHTS, DESCRIPTION names Unicode, Inc. as a copyright holder, and
# ?cjk_han_info says which version the data is. The kJapanese readings come
# from the Moji Joho Kiban database owned by CITPC, which Unicode uses under
# licence and redistributes in Unihan; inst/COPYRIGHTS says so too.
#
# What is built
# -------------
# One list, `unihan`, holding:
#
#   rs            every ideograph with a radical-stroke value: code point,
#                 KangXi radical number, how many apostrophes followed it
#                 (0 = the traditional radical, 1 = the Chinese simplified
#                 form, 2 and 3 = non-Chinese simplified forms), residual
#                 strokes, and kTotalStrokes. The first kRSUnicode value is
#                 used where a character has two.
#   <field>       a sparse field as a pair of parallel vectors, `cp` (sorted
#                 integer code points) and `value`. Variant fields hold the
#                 variant characters themselves, space-separated, rather than
#                 "U+XXXX" strings, so no caller has to decode them.
#
# The numeric fields keep their kind (primary, accounting, other) because the
# numeral parser in R/numerals.R uses only the first two by default.

UNIHAN_VERSION <- "18.0.0"
UNIHAN_URL <- sprintf("https://www.unicode.org/Public/%s/ucd/Unihan.zip",
                      UNIHAN_VERSION)

# field = file it lives in. kRSUnicode and kTotalStrokes are in IRGSources
# since Unicode 13.0; parse_unihan() does not assume and reads the file named.
UNIHAN_FIELDS <- c(
  kRSUnicode            = "Unihan_IRGSources.txt",
  kTotalStrokes         = "Unihan_IRGSources.txt",
  kMandarin             = "Unihan_Readings.txt",
  kCantonese            = "Unihan_Readings.txt",
  kHangul               = "Unihan_Readings.txt",
  kJapanese             = "Unihan_Readings.txt",
  kVietnamese           = "Unihan_Readings.txt",
  kDefinition           = "Unihan_Readings.txt",
  kSimplifiedVariant    = "Unihan_Variants.txt",
  kTraditionalVariant   = "Unihan_Variants.txt",
  kJapaneseOldVariant   = "Unihan_Variants.txt",
  kJapaneseNewVariant   = "Unihan_Variants.txt",
  kTGH                  = "Unihan_OtherMappings.txt",
  kJoyoKanji            = "Unihan_OtherMappings.txt",
  kJinmeiyoKanji        = "Unihan_OtherMappings.txt",
  kKoreanEducationHanja = "Unihan_OtherMappings.txt",
  kKoreanName           = "Unihan_OtherMappings.txt",
  kGradeLevel           = "Unihan_DictionaryLikeData.txt",
  kUnihanCore2020       = "Unihan_DictionaryLikeData.txt",
  kPrimaryNumeric       = "Unihan_NumericValues.txt",
  kAccountingNumeric    = "Unihan_NumericValues.txt",
  kOtherNumeric         = "Unihan_NumericValues.txt"
)

RADICALS_URL <- sprintf("https://www.unicode.org/Public/%s/ucd/CJKRadicals.txt",
                        UNIHAN_VERSION)

# CJKRadicals.txt maps each kRSUnicode radical number, apostrophes included,
# to the unified ideograph written with that radical alone: 120 is U+7CF8 and
# 120' (the Chinese simplified form) is U+7E9F. A KangXi Radicals code point
# would do for the 214 plain numbers but has no entry for the simplified
# forms, which is why the table is read rather than derived.
fetch_radicals <- function(dest_dir = "data-raw/cache", force = FALSE) {
  dir.create(dest_dir, recursive = TRUE, showWarnings = FALSE)
  path <- file.path(dest_dir, sprintf("CJKRadicals-%s.txt", UNIHAN_VERSION))
  if (force || !file.exists(path)) {
    message("Downloading ", RADICALS_URL)
    utils::download.file(RADICALS_URL, path, mode = "wb")
  }
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  if (!any(grepl(UNIHAN_VERSION, lines[1:3], fixed = TRUE))) {
    stop(path, " is not Unicode ", UNIHAN_VERSION, call. = FALSE)
  }
  lines <- lines[nzchar(lines) & !startsWith(lines, "#")]
  f <- strsplit(lines, ";", fixed = TRUE)
  number <- trimws(vapply(f, `[[`, character(1), 1L))
  ideo <- trimws(vapply(f, `[[`, character(1), 3L))
  list(number = number,
       ideograph = intToUtf8(strtoi(ideo, 16L), multiple = TRUE))
}

fetch_unihan <- function(dest_dir = "data-raw/cache", force = FALSE) {
  dir.create(dest_dir, recursive = TRUE, showWarnings = FALSE)
  zip_path <- file.path(dest_dir, sprintf("Unihan-%s.zip", UNIHAN_VERSION))
  if (force || !file.exists(zip_path)) {
    message("Downloading ", UNIHAN_URL)
    utils::download.file(UNIHAN_URL, zip_path, mode = "wb")
  }
  zip_path
}

# One record per line: "U+4E2D<TAB>kMandarin<TAB>zhong", with comments and
# blank lines. Returns list(field = data.frame(cp, value)) for the fields
# asked for, reading each member file of the zip once.
parse_unihan <- function(zip_path, fields = UNIHAN_FIELDS) {
  out <- list()
  for (file_name in unique(fields)) {
    con <- unz(zip_path, file_name, encoding = "UTF-8")
    lines <- readLines(con, warn = FALSE, encoding = "UTF-8")
    close(con)
    header <- grep("^# Unicode Version", lines, value = TRUE)
    if (!length(header) || !grepl(UNIHAN_VERSION, header[[1L]], fixed = TRUE)) {
      stop(file_name, " is not Unicode ", UNIHAN_VERSION, call. = FALSE)
    }
    lines <- lines[nzchar(lines) & !startsWith(lines, "#")]
    parts <- strsplit(lines, "\t", fixed = TRUE)
    key <- vapply(parts, `[[`, character(1), 2L)
    for (f in names(fields)[fields == file_name]) {
      hit <- parts[key == f]
      if (!length(hit)) {
        stop("no records for ", f, " in ", file_name, call. = FALSE)
      }
      cp <- strtoi(substring(vapply(hit, `[[`, character(1), 1L), 3L), 16L)
      val <- vapply(hit, `[[`, character(1), 3L)
      o <- order(cp)
      out[[f]] <- data.frame(cp = cp[o], value = enc2utf8(val[o]),
                             stringsAsFactors = FALSE)
    }
  }
  out
}

# "U+5B78 U+5B66" -> the two characters, space-separated.
decode_cps <- function(v) {
  vapply(strsplit(v, " ", fixed = TRUE), function(u) {
    paste(intToUtf8(strtoi(substring(u, 3L), 16L), multiple = TRUE),
          collapse = " ")
  }, character(1))
}

sparse <- function(df, value = df$value) {
  stopifnot(!is.unsorted(df$cp, strictly = TRUE))
  list(cp = as.integer(df$cp), value = value)
}

build_unihan <- function(zip_path = fetch_unihan(), write = TRUE) {
  u <- parse_unihan(zip_path)

  # radical-stroke: "120'.3" or "35.6 66.6" (first value used)
  rs1 <- sub(" .*$", "", u$kRSUnicode$value)
  rad_txt <- sub("\\..*$", "", rs1)
  rs <- list(
    cp = as.integer(u$kRSUnicode$cp),
    radical = as.integer(sub("'+$", "", rad_txt)),
    simplified = as.integer(nchar(rad_txt) - nchar(sub("'+$", "", rad_txt))),
    residual = as.integer(sub("^[^.]*\\.", "", rs1))
  )
  stopifnot(identical(u$kTotalStrokes$cp, u$kRSUnicode$cp))
  rs$total <- as.integer(u$kTotalStrokes$value)
  stopifnot(!anyNA(unlist(rs)), all(rs$radical %in% 1:214),
            all(rs$simplified %in% 0:3))

  # kHangul: "\ub9ac:0E \uc774:0" (ri, i). The readings without their source tags, and the
  # single reading to_hangul() uses: the one the education list (E) carries
  # when exactly one does, else the first from KS X 1001 (0), else the first.
  hg <- strsplit(u$kHangul$value, " ", fixed = TRUE)
  hangul_all <- vapply(hg, function(r) paste(sub(":.*$", "", r),
                                             collapse = " "), character(1))
  hangul_one <- vapply(hg, function(r) {
    rd <- sub(":.*$", "", r)
    src <- sub("^[^:]*:", "", r)
    e <- grepl("E", src, fixed = TRUE)
    if (sum(e) == 1L) return(rd[e])
    k <- grepl("0", src, fixed = TRUE)
    if (any(k)) return(rd[k][[1L]])
    rd[[1L]]
  }, character(1))

  # kJapanese: katakana readings are on'yomi, hiragana kun'yomi (UAX #38).
  jp <- strsplit(u$kJapanese$value, " ", fixed = TRUE)
  is_kata <- function(r) grepl("^[\u30a1-\u30fc]+$", r)
  jp_on <- vapply(jp, function(r) paste(r[is_kata(r)], collapse = " "),
                  character(1))
  jp_kun <- vapply(jp, function(r) paste(r[!is_kata(r)], collapse = " "),
                   character(1))

  # kJinmeiyoKanji: "2010" or "2010:U+4E57" (the standard form)
  jm <- u$kJinmeiyoKanji$value
  jm_std <- ifelse(grepl(":", jm, fixed = TRUE),
                   decode_cps(sub("^[^:]*:", "", jm)), NA_character_)

  num <- rbind(
    data.frame(u$kPrimaryNumeric, kind = "primary"),
    data.frame(u$kAccountingNumeric, kind = "accounting"),
    data.frame(u$kOtherNumeric, kind = "other")
  )
  num <- num[order(num$cp), ]
  stopifnot(!anyDuplicated(num$cp))

  radicals <- fetch_radicals()
  key <- paste0(rs$radical, strrep("'", rs$simplified))
  stopifnot(all(key %in% radicals$number))

  unihan <- list(
    version = UNIHAN_VERSION,
    rs = rs,
    radicals = radicals,
    mandarin = sparse(u$kMandarin),
    cantonese = sparse(u$kCantonese),
    hangul = list(cp = as.integer(u$kHangul$cp), value = hangul_all,
                  primary = hangul_one),
    japanese_on = list(cp = as.integer(u$kJapanese$cp)[nzchar(jp_on)],
                       value = jp_on[nzchar(jp_on)]),
    japanese_kun = list(cp = as.integer(u$kJapanese$cp)[nzchar(jp_kun)],
                        value = jp_kun[nzchar(jp_kun)]),
    vietnamese = sparse(u$kVietnamese),
    definition = sparse(u$kDefinition),
    simplified = sparse(u$kSimplifiedVariant,
                        decode_cps(u$kSimplifiedVariant$value)),
    traditional = sparse(u$kTraditionalVariant,
                         decode_cps(u$kTraditionalVariant$value)),
    jp_old = sparse(u$kJapaneseOldVariant,
                    decode_cps(u$kJapaneseOldVariant$value)),
    jp_new = sparse(u$kJapaneseNewVariant,
                    decode_cps(u$kJapaneseNewVariant$value)),
    tgh = sparse(u$kTGH, as.integer(sub("^\\d+:", "", u$kTGH$value))),
    # four kJoyoKanji values are the JIS X 0208 form of a JIS X 0213
    # character rather than a year; both members of each pair are Joyo
    joyo = sparse(u$kJoyoKanji, ifelse(grepl("^U", u$kJoyoKanji$value),
                                       decode_cps(u$kJoyoKanji$value),
                                       NA_character_)),
    jinmeiyo = list(cp = as.integer(u$kJinmeiyoKanji$cp),
                    year = as.integer(sub(":.*$", "", jm)),
                    standard = jm_std),
    korean_education = sparse(u$kKoreanEducationHanja,
                              as.integer(u$kKoreanEducationHanja$value)),
    korean_name = sparse(u$kKoreanName, as.integer(u$kKoreanName$value)),
    hk_grade = sparse(u$kGradeLevel, as.integer(u$kGradeLevel$value)),
    core2020 = sparse(u$kUnihanCore2020),
    # kPrimaryNumeric may hold two values, most common first (U+5146 is
    # 10^12 and also 10^6); `value` is the first, `values` all of them
    numeric = list(cp = as.integer(num$cp),
                   value = as.numeric(sub(" .*$", "", num$value)),
                   values = num$value, kind = num$kind)
  )

  message(sprintf("Unihan %s: %d ideographs with radical-stroke data",
                  UNIHAN_VERSION, length(rs$cp)))
  for (nm in setdiff(names(unihan), c("version", "rs"))) {
    message(sprintf("  %-17s %6d", nm, length(unihan[[nm]]$cp)))
  }
  if (write) {
    save(unihan, file = "R/sysdata.rda", compress = "xz", version = 2)
    message("R/sysdata.rda: ", file.size("R/sysdata.rda"), " bytes")
  }
  invisible(unihan)
}
