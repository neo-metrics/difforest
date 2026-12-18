#' Written report of a difforest analysis
#'
#' Writes a short Markdown report: the data, the settings, the items each
#' rule flags, where the two rules disagree and why, and the sources with
#' their pages and original statements.
#'
#' @param x A `"difforest"` object.
#' @param file Optional path; when given, the report is written there.
#' @return The report as a character vector of lines, invisibly when `file`
#'   is given.
#' @examples
#' d <- sim_dif(n = c(250, 250), n_items = 8, dif_items = 1, dif_size = 1,
#'              seed = 3)
#' fit <- difforest(d$items, d$group, n_rep = 3, n_perm = 19,
#'                  num_trees = 100, purify = FALSE, seed = 3,
#'                  verbose = FALSE)
#' cat(head(dif_report(fit), 20), sep = "\n")
#' @export
dif_report <- function(x, file = NULL) {
  if (!inherits(x, "difforest")) stop("'x' must be a difforest object.",
                                      call. = FALSE)
  s <- x$settings; t <- x$table
  f <- function(v) if (length(v)) paste(v, collapse = ", ") else "none"
  fmt <- function(v) formatC(v, digits = 3, format = "g")
  perm <- t$item[t$flag]; base <- t$item[t$baseline_flag]
  only_base <- setdiff(base, perm); only_perm <- setdiff(perm, base)
  abil <- x$other[x$other$predictor != ".baseline", ]
  bl <- x$other[x$other$predictor == ".baseline", ]
  ab_txt <- switch(s$ability,
                   sum = "the total score",
                   none = "no ability predictor",
                   user = "the ability estimates supplied by the user")
  L <- c(
    "# DIF report (difforest)", "",
    "## Data and settings", "",
    sprintf("- Examinees: %d (%s).", x$n,
            paste(sprintf("%s %d", names(x$groups), as.integer(x$groups)),
                  collapse = ", ")),
    sprintf("- Items: %d.", nrow(t)),
    sprintf("- Predictors of group membership: the items, %s and a random Bernoulli(.5) baseline (Kraus et al., 2024, p. 173).", ab_txt),
    sprintf("- Forests: %s, %d trees, mtry = %d, %d forests on the observed data; mean out-of-bag error %.3f.",
            s$engine, s$num_trees, s$mtry, s$n_rep, mean(x$oob_error)),
    sprintf("- Permutation null: %d data sets with group labels permuted within %d strata of the %s, %d trees per forest.",
            s$n_perm, s$n_strata,
            if (s$user_matching) "user-supplied matching score" else
              paste0(if (s$purify) "purified " else "",
                     if (s$matching == "weighted")
                       "first-component weighted score" else "total score"),
            s$null_trees),
    "",
    "## Results", "",
    sprintf("- Baseline rule (an item's %g%% interval lies above the baseline's; Kraus et al., 2024, p. 175): %s.",
            100 * s$ci_level, f(base)),
    sprintf("- Matched permutation rule (adjusted p <= %g, %s adjustment): %s.",
            s$alpha, s$p_adjust, f(perm)),
    "")
  if (length(only_base))
    L <- c(L, sprintf("The baseline rule also flags %s. The permutation null keeps the ability difference between the groups, so an item that only reflects that difference is not flagged by the permutation rule. Kraus et al. (2024, p. 177) report that the baseline rule can exceed a 5%% false positive rate even with person parameters in the forest.",
                      f(only_base)), "")
  if (length(only_perm))
    L <- c(L, sprintf("Only the permutation rule flags %s; its importance stands out against what the matched null produces, even though its interval overlaps the baseline's.",
                      f(only_perm)), "")
  if (nrow(abil))
    L <- c(L, sprintf("The ability predictor's importance is %s (baseline %s). A large value means the groups differ in ability (impact), which is not DIF by itself.",
                      fmt(abil$importance[1]), fmt(bl$importance)), "")
  if (length(x$purification) > 1)
    L <- c(L, "Purification rounds (items removed from the matching score):",
           sprintf("%d. %s", seq_along(x$purification),
                   vapply(x$purification, f, character(1))), "")
  L <- c(L, "| Item | Importance | Interval | Null threshold | p | adj. p | Baseline rule | Permutation rule |",
         "|---|---|---|---|---|---|---|---|",
         sprintf("| %s | %s | [%s, %s] | %s | %s | %s | %s | %s |", t$item,
                 fmt(t$importance), fmt(t$ci_lower), fmt(t$ci_upper),
                 fmt(t$null_threshold), fmt(t$p_value), fmt(t$p_adjusted),
                 ifelse(t$baseline_flag, "DIF", ""),
                 ifelse(t$flag, "DIF", "")),
         "",
         "A flag says that group membership can be predicted from an item beyond the matching score. Look at the item's content before calling it biased.",
         "", "## Sources", "")
  refs <- dif_references()
  used <- c("kraus2024", "wolandt2026", "strobl2008", "linacre1987",
            if (s$p_adjust == "maxT") "ge2003",
            if (s$engine == "ranger") "wright2017" else "liaw2002")
  refs <- refs[refs$key %in% used, ]
  for (k in unique(refs$key)) {
    rr <- refs[refs$key == k, ]
    L <- c(L, paste0("- ", rr$citation[1]))
    q <- rr[rr$quote != "", ]
    if (nrow(q))
      L <- c(L, sprintf("    - %s: \"%s\" (used for: %s)", q$page, q$quote,
                        q$used_for))
  }
  if (!is.null(file)) {
    writeLines(L, file)
    return(invisible(L))
  }
  L
}
