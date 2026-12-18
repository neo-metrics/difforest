#' Strata of a matching score for the permutation null
#'
#' Groups examinees by their matching score (by default the total score) and
#' merges neighbouring score levels until every stratum holds at least
#' `min_stratum` examinees. Group labels are later permuted only within these
#' strata, so the null keeps the link between group and ability (impact)
#' while breaking any link between group and a single item beyond the score.
#'
#' @param score Numeric matching score, one value per examinee.
#' @param min_stratum Smallest number of examinees allowed in a stratum.
#' @return Integer vector of stratum numbers, one per examinee.
#' @examples
#' matching_strata(c(0, 1, 1, 2, 5, 5, 6, 9), min_stratum = 2)
#' @export
matching_strata <- function(score, min_stratum = 10) {
  if (!is.numeric(score)) stop("'score' must be numeric.", call. = FALSE)
  if (anyNA(score)) stop("'score' has missing values.", call. = FALSE)
  if (min_stratum < 2) stop("'min_stratum' must be at least 2.", call. = FALSE)
  lv <- sort(unique(score))
  cnt <- as.vector(table(factor(score, levels = lv)))
  id <- integer(length(lv))
  cur <- 1L; acc <- 0
  for (k in seq_along(lv)) {
    id[k] <- cur
    acc <- acc + cnt[k]
    if (acc >= min_stratum && k < length(lv)) { cur <- cur + 1L; acc <- 0 }
  }
  ## a small last stratum joins the one before it
  if (acc < min_stratum && cur > 1L) id[id == cur] <- cur - 1L
  as.integer(id[match(score, lv)])
}
