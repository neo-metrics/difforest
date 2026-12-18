test_that("polytomous items get strata as fine as their total score", {
  set.seed(3)
  n <- 400; th <- rnorm(n)
  items <- as.data.frame(sapply(1:6, function(j)
    pmin(5, pmax(1, round(3 + th + rnorm(n, 0, 0.8))))))
  g <- factor(rep(c("a", "b"), each = n / 2))
  fit <- difforest(items, g, n_rep = 2, n_perm = 9, num_trees = 50,
                   purify = FALSE, min_stratum = 2, seed = 1, verbose = FALSE)
  expect_gt(length(unique(fit$strata)), ncol(items) + 1)
  expect_equal(nrow(fit$table), 6)
})
