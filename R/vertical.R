# Vertical layout for plain text: one character per line, with the
# punctuation that vertical writing turns sideways replaced by the forms
# Unicode encodes for it.

# Vertical presentation forms, from their own decompositions. Each form in
# U+FE10..U+FE19 and U+FE30..U+FE48 has a <vertical> compatibility mapping
# to the horizontal character it stands for, so the table is read off NFKD
# rather than written out: U+FE35 decomposes to "(", so "(" and the
# fullwidth U+FF08 both become U+FE35. Built once per session.
.cjk_vertical_map <- function() {
  cached <- .cjk_cache$vertical_map
  if (!is.null(cached)) {
    return(cached)
  }
  forms <- c(0xFE10:0xFE19, 0xFE30:0xFE48)
  base <- stringi::stri_trans_nfkd(intToUtf8(forms, multiple = TRUE))
  # NFKD decomposes all the way, so the vertical ellipsis U+FE19 comes out
  # as three full stops rather than U+2026. The character it stands for is
  # the one punctuation mark that decomposes to the same thing.
  punct <- intToUtf8(0x2000:0x206F, multiple = TRUE)
  punct_nfkd <- stringi::stri_trans_nfkd(punct)
  multi <- nchar(base) > 1L
  base[multi] <- punct[match(base[multi], punct_nfkd)]
  single <- !is.na(base) & nchar(base) == 1L &
    base != intToUtf8(forms, multiple = TRUE)
  from <- utf8ToInt(paste(base[single], collapse = ""))
  to <- forms[single]
  # U+FE33 and U+FE34 both decompose to a low line; keep the first
  keep <- !duplicated(from)
  from <- from[keep]
  to <- to[keep]
  # the fullwidth form of an ASCII mark is what CJK text actually contains
  ascii <- from >= 0x21L & from <= 0x7EL
  from <- c(from, from[ascii] + 0xFEE0L)
  to <- c(to, to[ascii])
  # The prolonged sound mark has no vertical form of its own; vertical
  # setting turns it upright, which U+FE31 draws.
  from <- c(from, 0x30FCL)
  to <- c(to, 0xFE31L)
  out <- list(from = from, to = to)
  .cjk_cache$vertical_map <- out
  out
}


#' Lay text out vertically
#'
#' `cjk_vertical()` stacks each string one character per line, as Chinese and
#' Japanese are written top to bottom, and swaps the punctuation that turns
#' sideways in vertical writing for its vertical form. The result is ready
#' for an axis label or annotation in a plot, or for `cat()`.
#'
#' @details
#' Brackets, the ideographic comma and full stop, colons, ellipses and dashes
#' are drawn rotated in vertical text, so stacking them unchanged puts them on
#' their side. Unicode encodes a vertical presentation form for each of
#' them, and these replace the horizontal ones: U+3001 becomes U+FE11,
#' U+300C becomes U+FE41, the fullwidth parenthesis U+FF08 becomes U+FE35.
#' The pairs are read from the forms' own compatibility decompositions, so
#' every mark Unicode provides a form for is covered and none is guessed.
#' The prolonged sound mark U+30FC, which vertical setting turns upright and
#' Unicode gives no form of its own, becomes U+FE31, a vertical line.
#'
#' Characters are user-perceived characters (grapheme clusters), so a base
#' and its combining marks or variation selector stay on one line. A run of
#' up to `combine` ASCII letters and digits also stays on one line, the
#' convention for short numbers in vertical text (*tate-chu-yoko*); longer
#' runs are stacked like everything else. Spaces are dropped.
#'
#' @inheritParams has_cjk
#' @param combine Keep runs of this many ASCII letters and digits, or fewer,
#'   on one line. Defaults to `2`, so two-digit numbers read across; `0`
#'   stacks every character.
#' @param sep The line separator. Defaults to `"\n"`.
#'
#' @return A character vector the same length as `x`. `NA` gives `NA`.
#' @seealso [cjk_wrap()] for horizontal lines.
#' @examples
#' # "Tokyo, 12 March" written vertically
#' cat(cjk_vertical("\u6771\u4eac\u3001\u0031\u0032\u6708"), "\n")
#'
#' # brackets turn to their vertical forms
#' cjk_vertical("\u300c\u30b3\u30fc\u30d2\u30fc\u300d", sep = " ")
#'
#' # as a plot label: vertical y-axis title without rotating the text
#' # ggplot2::labs(y = cjk_vertical("\u4eba\u53e3"))
#' @export
cjk_vertical <- function(x, combine = 2L, sep = "\n") {
  if (!is.numeric(combine) || length(combine) != 1L || is.na(combine) ||
      combine < 0 || combine != trunc(combine) || combine > 100) {
    stop("`combine` must be a single whole number from 0 to 100.",
         call. = FALSE)
  }
  if (!is.character(sep) || length(sep) != 1L || is.na(sep)) {
    stop("`sep` must be a single string.", call. = FALSE)
  }
  .cjk_check_encoding(sep, "sep")
  x <- .cjk_as_text(x)
  if (length(x) == 0L) {
    return(character(0))
  }
  vm <- .cjk_vertical_map()
  vertical <- .cjk_map_codepoints(x, vm$from, vm$to)
  out <- vertical
  ok <- which(!is.na(vertical) & nzchar(vertical))
  if (!length(ok)) {
    return(out)
  }
  # Everything below runs once over the characters of the whole input, not
  # once per string: split into grapheme clusters, mark the ASCII
  # alphanumeric runs short enough to stay on one line, drop whitespace.
  v <- vertical[ok]
  bom <- .cjk_leading_bom(v)
  g <- stringi::stri_split_boundaries(.cjk_strip_bom(v, bom),
                                      type = "character")
  # a leading byte-order mark is zero width, so it rides on the first line
  # rather than taking one of its own
  for (i in which(bom > 0L)) {
    mark <- strrep("\uFEFF", bom[[i]])
    g[[i]] <- if (length(g[[i]])) c(paste0(mark, g[[i]][[1L]]), g[[i]][-1L])
      else mark
  }
  flat <- unlist(g, use.names = FALSE)
  sid <- rep(seq_along(g), lengths(g))
  n <- length(flat)
  if (combine > 0L && n) {
    alnum <- grepl("^[A-Za-z0-9]$", flat)
    brk <- c(TRUE, sid[-1L] != sid[-n] | alnum[-1L] != alnum[-n])
    run <- cumsum(brk)
    run_len <- tabulate(run)
    merge <- alnum & run_len[run] <= combine
    if (any(merge)) {
      key <- ifelse(merge, run, -seq_len(n))
      first <- !duplicated(key)
      pieces <- flat
      pieces[merge & first] <- vapply(split(flat[merge], run[merge]), paste,
                                      character(1), collapse = "")
      keep <- !merge | first
      flat <- pieces[keep]
      sid <- sid[keep]
    }
  }
  space <- stringi::stri_detect_regex(flat, "^\\p{White_Space}+$")
  flat <- flat[!space]
  sid <- sid[!space]
  joined <- rep("", length(ok))
  if (length(flat)) {
    j <- vapply(split(flat, sid), paste, character(1), collapse = sep)
    joined[as.integer(names(j))] <- j
  }
  out[ok] <- joined
  out
}
