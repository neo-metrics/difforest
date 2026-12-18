#' @export
print.difforest <- function(x, digits = 4, ...) {
  s <- x$settings
  cat("Random forest DIF detection (difforest)\n")
  cat(sprintf("%d examinees, %d items, groups: %s\n", x$n, nrow(x$table),
              paste(sprintf("%s = %d", names(x$groups), as.integer(x$groups)),
                    collapse = ", ")))
  cat(sprintf("Forests: %s, %d trees, mtry = %d; %d observed forests, %d permuted data sets\n",
              s$engine, s$num_trees, s$mtry, s$n_rep, s$n_perm))
  cat(sprintf("Out-of-bag error (mean): %.3f\n\n", mean(x$oob_error)))
  t <- x$table
  out <- data.frame(item = t$item,
                    importance = signif(t$importance, digits),
                    baseline_rule = ifelse(t$baseline_flag, "DIF", ""),
                    p_adj = signif(t$p_adjusted, 3),
                    permutation_rule = ifelse(t$flag, "DIF", ""))
  print(out, row.names = FALSE)
  cat(sprintf("\nBaseline rule: Kraus et al. (2024), %g%% intervals over %d forests.\n",
              100 * s$ci_level, s$n_rep))
  cat(sprintf("Permutation rule: p (%s) <= %g, groups permuted within %d strata of the %s%s.\n",
              s$p_adjust, s$alpha, s$n_strata,
              if (s$user_matching) "user-supplied score" else
                if (s$matching == "weighted") "weighted score" else "total score",
              if (s$purify && !s$user_matching) " (purified)" else ""))
  invisible(x)
}

#' @export
summary.difforest <- function(object, ...) {
  t <- object$table
  structure(list(flagged_permutation = t$item[t$flag],
                 flagged_baseline = t$item[t$baseline_flag],
                 disagree = t$item[t$flag != t$baseline_flag],
                 other = object$other,
                 purification = object$purification,
                 oob_error = mean(object$oob_error),
                 settings = object$settings),
            class = "summary.difforest")
}

#' @export
print.summary.difforest <- function(x, ...) {
  f <- function(v) if (length(v)) paste(v, collapse = ", ") else "none"
  cat("Items flagged by the permutation rule:", f(x$flagged_permutation), "\n")
  cat("Items flagged by the baseline rule:   ", f(x$flagged_baseline), "\n")
  cat("Items on which the rules disagree:    ", f(x$disagree), "\n")
  if (length(x$purification) > 1) {
    cat("Purification rounds:\n")
    for (i in seq_along(x$purification))
      cat(sprintf("  %d: %s\n", i, f(x$purification[[i]])))
  }
  cat("\nOther predictors (mean importance and interval):\n")
  o <- x$other
  o[, -1] <- signif(o[, -1], 4)
  print(o, row.names = FALSE)
  cat(sprintf("\nMean out-of-bag error: %.3f\n", x$oob_error))
  invisible(x)
}

#' Plot item importances with both decision thresholds
#'
#' Dots show each item's mean permutation importance with its interval; the
#' shaded band is the baseline variable's interval (baseline rule) and the
#' short vertical marks are each item's null threshold, the
#' (1 - alpha) quantile of its permutation-null importances (before
#' multiplicity adjustment). Flagged items are drawn in a filled symbol.
#'
#' @param x A `"difforest"` object.
#' @param ... Passed to [graphics::plot.window()].
#' @return `x`, invisibly.
#' @export
plot.difforest <- function(x, ...) {
  t <- x$table
  k <- nrow(t)
  b <- x$other[x$other$predictor == ".baseline", ]
  rng <- range(c(t$ci_lower, t$ci_upper, t$null_threshold, b$ci_lower,
                 b$ci_upper, 0), na.rm = TRUE)
  op <- par(mar = c(4, 7, 2, 1)); on.exit(par(op))
  plot.new()
  plot.window(xlim = rng, ylim = c(0.5, k + 0.5), ...)
  graphics::rect(b$ci_lower, 0.5, b$ci_upper, k + 0.5, col = "grey90",
                 border = NA)
  abline(v = 0, lty = 3)
  y <- rev(seq_len(k))
  segments(t$ci_lower, y, t$ci_upper, y)
  points(t$importance, y, pch = ifelse(t$flag, 19, 1))
  segments(t$null_threshold, y - 0.3, t$null_threshold, y + 0.3, lwd = 2)
  axis(1); axis(2, at = y, labels = t$item, las = 1)
  box()
  title(xlab = "Permutation importance", main = "difforest")
  legend("bottomright", bty = "n", cex = 0.8,
         legend = c("baseline interval", "null threshold",
                    "flagged (permutation rule)"),
         pch = c(15, NA, 19), lty = c(NA, 1, NA), lwd = c(NA, 2, NA),
         col = c("grey80", "black", "black"))
  invisible(x)
}
