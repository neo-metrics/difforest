#' Random forest DIF detection with a score-matched permutation null
#'
#' Fits the random forest approach of Kraus, Wild and Hilbert (2024): a
#' forest predicts group membership from the item responses, an ability
#' estimate and a random Bernoulli baseline, and items are ranked by their
#' permutation importance. Two decision rules are reported side by side.
#'
#' * **Baseline rule** (Kraus et al., 2024): an item is flagged when the lower
#'   confidence limit of its mean importance over `n_rep` forests lies above
#'   the upper limit of the baseline's. The article does not give the formula
#'   of the interval; this package uses a t interval for the mean over the
#'   `n_rep` forests.
#' * **Matched permutation rule** (added by this package): group labels are
#'   permuted within strata of the matching score (see [matching_strata()])
#'   `n_perm` times, and a forest is fitted to each permuted data set. Under
#'   this null the groups still differ in ability as much as in the data, but
#'   no item carries group information beyond the matching score. An item's
#'   p-value is the share of null importances at least as large as its
#'   observed mean importance. The default `p_adjust = "maxT"` controls the
#'   familywise error rate with the single-step maximum of standardised
#'   importances; `"holm"`, `"BH"` and `"none"` adjust the raw p-values with
#'   [stats::p.adjust()] instead.
#'
#' With `purify = TRUE` (and no user-supplied `matching`), items flagged by
#' the permutation rule are removed from the matching score and the null is
#' rebuilt, until the flagged set no longer changes or `max_iter` is reached.
#'
#' @param items Data frame or matrix of item scores (0/1 or ordered integer
#'   categories), one row per examinee. Rows with missing values are dropped.
#' @param group Group membership (two or more groups), one value per row.
#' @param ability `"sum"` (default) adds the total score as the ability
#'   predictor; `"none"` leaves it out; a numeric vector or matrix (for
#'   example WLE or EAP estimates from an IRT program) is used as given.
#'   Under the Rasch model the total score orders examinees exactly as the
#'   ability estimate does, and a forest only uses the order of a predictor.
#' @param matching The matching score for the permutation strata:
#'   `"weighted"` (default), a sum of the (purified) items weighted by each
#'   item's loading on the first principal component of the item
#'   correlations, closer to the score that the two-parameter logistic model
#'   treats as sufficient; `"sum"`, the total score of the (purified) items,
#'   which is sufficient under the Rasch model; or a numeric vector supplied
#'   by the user (for example ability estimates from an IRT program), which
#'   is not purified. A score with more distinct values than the total score
#'   can take (the number of items plus one for 0/1 items; the sum of the
#'   item score ranges plus one for ordered categories) is cut into that
#'   many quantile bins before strata are formed, so that strata are no
#'   finer than those of the total score;
#'   finer strata would carry the response pattern, the studied item
#'   included, into the null and cost power.
#' @param n_rep Number of forests for the observed importances. Kraus et
#'   al. fitted one forest and repeated the permutation importance ten times
#'   (p. 174); difforest refits the forest each time, so the interval also
#'   reflects variation between forests.
#' @param n_perm Number of permuted data sets for the null.
#' @param num_trees Trees per forest (Kraus et al. used 500).
#' @param null_trees Trees per forest for the permuted data sets. The default
#'   equals `num_trees`. The observed importance is a mean over `n_rep`
#'   forests and so varies less than the importance from one null forest,
#'   which makes the test somewhat conservative; `num_trees * n_rep` removes
#'   this at about `n_rep` times the run time.
#' @param mtry Predictors tried at each split. Defaults to the square root of
#'   the number of predictors, rounded down, as in Kraus et al.
#' @param engine `"ranger"` (default, fast) or `"randomForest"` (the package
#'   Kraus et al. used).
#' @param ci_level Confidence level of the intervals for the baseline rule.
#' @param alpha Significance level for the permutation rule.
#' @param p_adjust `"maxT"`, `"holm"`, `"BH"` or `"none"`.
#' @param purify Purify the matching score (see Details).
#' @param max_iter Largest number of purification rounds.
#' @param min_stratum Smallest stratum size for the permutation.
#' @param n_threads Threads for `ranger`; `NULL` lets `ranger` decide.
#' @param seed Optional random seed.
#' @param verbose Print progress messages.
#' @return An object of class `"difforest"` with the item table (`$table`),
#'   the baseline and ability importances, the observed and null importance
#'   matrices, the strata, the purification history and the settings.
#' @references
#' Kraus, E. B., Wild, J., & Hilbert, S. (2024). Using interpretable machine
#' learning for differential item functioning detection in psychometric
#' tests. Applied Psychological Measurement, 48(4-5), 167-186.
#' \doi{10.1177/01466216241238744}
#'
#' Strobl, C., Boulesteix, A.-L., Kneib, T., Augustin, T., & Zeileis, A.
#' (2008). Conditional variable importance for random forests. BMC
#' Bioinformatics, 9, 307. \doi{10.1186/1471-2105-9-307}
#'
#' See [dif_references()] for every source with page numbers and quotes.
#' @examples
#' d <- sim_dif(n = c(300, 300), n_items = 10, dif_items = 1:2,
#'              dif_size = 1, impact = 0.5, seed = 1)
#' fit <- difforest(d$items, d$group, n_rep = 3, n_perm = 19,
#'                  num_trees = 100, purify = FALSE, seed = 1,
#'                  verbose = FALSE)
#' fit
#' @export
difforest <- function(items, group, ability = "sum", matching = "weighted",
                      n_rep = 10, n_perm = 199, num_trees = 500,
                      null_trees = num_trees, mtry = NULL,
                      engine = c("ranger", "randomForest"),
                      ci_level = 0.95, alpha = 0.05,
                      p_adjust = c("maxT", "holm", "BH", "none"),
                      purify = TRUE, max_iter = 5, min_stratum = 10,
                      n_threads = NULL, seed = NULL, verbose = TRUE) {
  cl <- match.call()
  engine <- match.arg(engine)
  p_adjust <- match.arg(p_adjust)
  if (!is.null(seed)) set.seed(seed)

  ## ---- checks -------------------------------------------------------------
  items <- as.data.frame(items)
  if (ncol(items) < 2) stop("'items' needs at least two columns.", call. = FALSE)
  if (is.null(names(items)) || any(names(items) == ""))
    names(items) <- paste0("item", seq_len(ncol(items)))
  names(items) <- make.names(names(items), unique = TRUE)
  if (!all(vapply(items, is.numeric, logical(1))))
    stop("All item columns must be numeric scores.", call. = FALSE)
  if (length(group) != nrow(items))
    stop("'group' must have one value per row of 'items'.", call. = FALSE)
  ab_user <- NULL
  if (is.numeric(ability)) {
    ab_user <- as.data.frame(ability)
    if (nrow(ab_user) != nrow(items))
      stop("'ability' must have one value per row of 'items'.", call. = FALSE)
    names(ab_user) <- if (ncol(ab_user) == 1) "ability" else
      paste0("ability", seq_len(ncol(ab_user)))
  } else if (!ability %in% c("sum", "none")) {
    stop("'ability' must be \"sum\", \"none\" or numeric.", call. = FALSE)
  }
  user_matching <- is.numeric(matching)
  if (user_matching) {
    if (length(matching) != nrow(items))
      stop("'matching' must have one value per row of 'items'.", call. = FALSE)
  } else if (!(length(matching) == 1 && matching %in% c("sum", "weighted"))) {
    stop("'matching' must be \"sum\", \"weighted\" or numeric.", call. = FALSE)
  }
  match_type <- if (user_matching) "user" else matching

  keep <- stats::complete.cases(items) & !is.na(group)
  if (!is.null(ab_user)) keep <- keep & stats::complete.cases(ab_user)
  if (user_matching) keep <- keep & !is.na(matching)
  if (any(!keep)) {
    warning(sum(!keep), " row(s) with missing values were dropped.",
            call. = FALSE)
    items <- items[keep, , drop = FALSE]
    group <- group[keep]
    if (!is.null(ab_user)) ab_user <- ab_user[keep, , drop = FALSE]
    if (user_matching) matching <- matching[keep]
  }
  group <- droplevels(as.factor(group))
  if (nlevels(group) < 2) stop("'group' needs at least two groups.", call. = FALSE)
  if (min(table(group)) < 10) stop("Every group needs at least 10 examinees.",
                                   call. = FALSE)
  const <- vapply(items, function(v) length(unique(v)) < 2, logical(1))
  if (any(const)) stop("Items without variance: ",
                       paste(names(items)[const], collapse = ", "), call. = FALSE)

  ability_df <- switch(if (is.null(ab_user)) ability else "user",
                       sum = data.frame(ability = rowSums(items)),
                       none = NULL,
                       user = ab_user)
  n_pred <- ncol(items) + (if (is.null(ability_df)) 0 else ncol(ability_df)) + 1
  if (is.null(mtry)) mtry <- max(1L, floor(sqrt(n_pred)))
  if (n_rep < 2) stop("'n_rep' must be at least 2.", call. = FALSE)
  item_names <- names(items)

  ## ---- observed importances (Kraus et al., 2024) --------------------------
  if (verbose) message("Fitting ", n_rep, " forests to the observed data ...")
  obs <- vector("list", n_rep); oob <- numeric(n_rep)
  for (r in seq_len(n_rep)) {
    f <- .fit_forest(.design(items, ability_df), group, num_trees, mtry,
                     engine, n_threads)
    obs[[r]] <- f$importance; oob[r] <- f$oob_error
  }
  obs <- do.call(rbind, obs)
  m <- colMeans(obs); s <- apply(obs, 2, sd)
  tq <- stats::qt(1 - (1 - ci_level) / 2, df = n_rep - 1)
  lo <- m - tq * s / sqrt(n_rep); hi <- m + tq * s / sqrt(n_rep)
  base_hi <- hi[".baseline"]
  kraus_flag <- lo[item_names] > base_hi

  ## ---- matched permutation null --------------------------------------------
  ## number of values the total score can take (n_items + 1 for 0/1 items)
  n_levels <- sum(vapply(items, function(x) diff(range(x)), numeric(1))) + 1
  run_null <- function(score) {
    strata <- matching_strata(.coarsen(score, n_levels), min_stratum)
    nul <- matrix(NA_real_, n_perm, length(item_names),
                  dimnames = list(NULL, item_names))
    for (b in seq_len(n_perm)) {
      gb <- .permute_within(group, strata)
      f <- .fit_forest(.design(items, ability_df), gb, null_trees, mtry,
                       engine, n_threads)
      nul[b, ] <- f$importance[item_names]
    }
    list(null = nul, strata = strata)
  }
  test_null <- function(nul) {
    o <- m[item_names]
    p_raw <- (1 + colSums(sweep(nul, 2, o, ">="))) / (n_perm + 1)
    if (p_adjust == "maxT") {
      mu <- colMeans(nul); sdv <- apply(nul, 2, sd)
      sdv[!is.finite(sdv) | sdv <= 0] <- .Machine$double.eps
      zn <- sweep(sweep(nul, 2, mu, "-"), 2, sdv, "/")
      zo <- (o - mu) / sdv
      mx <- apply(zn, 1, max)
      p_adj <- vapply(zo, function(z) (1 + sum(mx >= z)) / (n_perm + 1),
                      numeric(1))
    } else {
      p_adj <- stats::p.adjust(p_raw, method = p_adjust)
    }
    list(p_raw = p_raw, p_adj = p_adj,
         threshold = apply(nul, 2, stats::quantile, probs = 1 - alpha,
                           names = FALSE))
  }

  flagged <- rep(FALSE, length(item_names)); names(flagged) <- item_names
  history <- list()
  iter <- 0
  repeat {
    iter <- iter + 1
    score <- if (user_matching) as.numeric(matching) else
      .match_score(items[, !flagged, drop = FALSE], match_type)
    if (verbose) message("Permutation null, round ", iter, ": ", n_perm,
                         " forests ...")
    nl <- run_null(score)
    tt <- test_null(nl$null)
    new_flag <- tt$p_adj <= alpha
    history[[iter]] <- item_names[new_flag]
    done <- !purify || user_matching || identical(unname(new_flag), unname(flagged)) ||
      iter >= max_iter || sum(new_flag) >= length(item_names) - 1
    flagged <- new_flag
    if (done) break
  }
  if (purify && !user_matching && iter >= max_iter && length(history) > 1 &&
      !identical(history[[iter]], history[[iter - 1]]))
    warning("Purification did not settle within ", max_iter, " rounds.",
            call. = FALSE)

  tab <- data.frame(item = item_names,
                    importance = unname(m[item_names]),
                    sd = unname(s[item_names]),
                    ci_lower = unname(lo[item_names]),
                    ci_upper = unname(hi[item_names]),
                    baseline_flag = unname(kraus_flag),
                    null_threshold = unname(tt$threshold),
                    p_value = unname(tt$p_raw),
                    p_adjusted = unname(tt$p_adj),
                    flag = unname(flagged),
                    stringsAsFactors = FALSE)
  extra <- setdiff(colnames(obs), item_names)
  other <- data.frame(predictor = extra, importance = unname(m[extra]),
                      ci_lower = unname(lo[extra]), ci_upper = unname(hi[extra]),
                      stringsAsFactors = FALSE)

  structure(list(table = tab, other = other,
                 observed = obs, null = nl$null, strata = nl$strata,
                 matching = score, purification = history,
                 oob_error = oob, groups = table(group),
                 n = nrow(items),
                 settings = list(ability = if (is.null(ab_user)) ability else "user",
                                 user_matching = user_matching,
                                 matching = match_type,
                                 n_rep = n_rep, n_perm = n_perm,
                                 num_trees = num_trees, null_trees = null_trees,
                                 mtry = mtry, engine = engine, ci_level = ci_level,
                                 alpha = alpha, p_adjust = p_adjust,
                                 purify = purify, min_stratum = min_stratum,
                                 n_strata = length(unique(nl$strata))),
                 call = cl),
            class = "difforest")
}
