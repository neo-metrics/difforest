## Internal helpers that fit one forest and return permutation importances.

.fit_forest <- function(X, y, num_trees, mtry, engine, n_threads) {
  if (engine == "ranger") {
    fit <- ranger::ranger(x = X, y = y, num.trees = num_trees, mtry = mtry,
                          importance = "permutation", classification = TRUE,
                          num.threads = n_threads,
                          seed = sample.int(.Machine$integer.max, 1))
    list(importance = fit$variable.importance,
         oob_error = fit$prediction.error)
  } else {
    if (!requireNamespace("randomForest", quietly = TRUE))
      stop("engine = \"randomForest\" needs the 'randomForest' package.",
           call. = FALSE)
    fit <- randomForest::randomForest(x = X, y = y, ntree = num_trees,
                                      mtry = mtry, importance = TRUE)
    imp <- randomForest::importance(fit, type = 1, scale = FALSE)[, 1]
    list(importance = imp,
         oob_error = unname(fit$err.rate[num_trees, "OOB"]))
  }
}

.design <- function(items, ability) {
  X <- items
  if (!is.null(ability)) X <- cbind(X, ability)
  X$.baseline <- stats::rbinom(nrow(X), 1, 0.5)
  X
}

.permute_within <- function(group, strata) {
  out <- group
  for (s in unique(strata)) {
    idx <- which(strata == s)
    if (length(idx) > 1) out[idx] <- group[idx][sample.int(length(idx))]
  }
  out
}

.match_score <- function(items, type) {
  if (type == "sum" || ncol(items) < 2) return(rowSums(items))
  R <- stats::cor(items)
  R[!is.finite(R)] <- 0
  w <- abs(eigen(R, symmetric = TRUE)$vectors[, 1])
  w <- w / mean(w)
  as.vector(as.matrix(items) %*% w)
}

## Continuous matching scores (weighted sums, IRT estimates) give each
## examinee a nearly unique value, so strata of a few neighbours would carry
## the response pattern, and the studied item with it. Cut such a score into
## k quantile bins, k = number of items + 1, the resolution of the total score.
.coarsen <- function(score, k) {
  if (length(unique(score)) <= k) return(score)
  br <- unique(stats::quantile(score, probs = seq(0, 1, length.out = k + 1),
                               names = FALSE, type = 7))
  as.integer(cut(score, br, include.lowest = TRUE))
}
