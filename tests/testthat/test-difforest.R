small_fit <- function(...) {
  d <- sim_dif(n = c(300, 300), n_items = 8, dif_items = 1, dif_size = 1.5,
               seed = 5)
  difforest(d$items, d$group, n_rep = 3, n_perm = 19, num_trees = 100,
            null_trees = 200, seed = 5, verbose = FALSE, ...)
}

test_that("difforest returns a complete object", {
  fit <- small_fit()
  expect_s3_class(fit, "difforest")
  expect_equal(nrow(fit$table), 8)
  expect_true(all(c("importance", "baseline_flag", "p_value", "p_adjusted",
                    "flag", "null_threshold") %in% names(fit$table)))
  expect_equal(dim(fit$null), c(19, 8))
  expect_true(all(fit$table$p_value > 0 & fit$table$p_value <= 1))
  expect_true(all(fit$table$p_adjusted >= fit$table$p_value - 1e-12))
  expect_equal(fit$other$predictor, c("ability", ".baseline"))
})

test_that("a large DIF item is flagged", {
  fit <- small_fit(p_adjust = "none")
  expect_true(fit$table$flag[1])
  expect_lte(fit$table$p_value[1], 0.05)
})

test_that("ability options work", {
  d <- sim_dif(n = c(150, 150), n_items = 5, dif_items = integer(0), seed = 6)
  f1 <- difforest(d$items, d$group, ability = "none", n_rep = 2, n_perm = 5,
                  num_trees = 50, verbose = FALSE, seed = 1)
  expect_equal(f1$other$predictor, ".baseline")
  f2 <- difforest(d$items, d$group, ability = d$theta, n_rep = 2, n_perm = 5,
                  num_trees = 50, verbose = FALSE, seed = 1)
  expect_equal(f2$settings$ability, "user")
  f3 <- difforest(d$items, d$group, matching = d$theta, n_rep = 2,
                  n_perm = 5, num_trees = 50, verbose = FALSE, seed = 1)
  expect_true(f3$settings$user_matching)
  expect_length(f3$purification, 1)
  f4 <- difforest(d$items, d$group, matching = "weighted", n_rep = 2,
                  n_perm = 5, num_trees = 50, verbose = FALSE, seed = 1)
  expect_equal(f4$settings$matching, "weighted")
  expect_false(f4$settings$user_matching)
  expect_error(difforest(d$items, d$group, matching = "bogus",
                         verbose = FALSE))
})

test_that(".match_score weights favour discriminating items", {
  d <- sim_dif(n = c(300, 300), n_items = 6, dif_items = integer(0),
               a_range = c(0.5, 2.5), seed = 8)
  s1 <- difforest:::.match_score(d$items, "sum")
  s2 <- difforest:::.match_score(d$items, "weighted")
  expect_equal(s1, rowSums(d$items))
  expect_length(s2, nrow(d$items))
  expect_gt(stats::cor(s2, d$theta), 0.5)
})

test_that("input errors are caught", {
  d <- sim_dif(n = c(50, 50), n_items = 4, dif_items = 1, seed = 7)
  expect_error(difforest(d$items, d$group[-1], verbose = FALSE))
  expect_error(difforest(d$items, rep("a", 100), verbose = FALSE))
  expect_error(difforest(d$items[, 1, drop = FALSE], d$group, verbose = FALSE))
  bad <- d$items; bad[, 2] <- 1
  expect_error(difforest(bad, d$group, verbose = FALSE), "without variance")
  expect_error(difforest(d$items, d$group, ability = "theta", verbose = FALSE))
})

test_that("missing rows are dropped with a warning", {
  d <- sim_dif(n = c(100, 100), n_items = 4, dif_items = 1, seed = 8)
  it <- d$items; it[1, 1] <- NA
  expect_warning(f <- difforest(it, d$group, n_rep = 2, n_perm = 5,
                                num_trees = 50, verbose = FALSE, seed = 1),
                 "dropped")
  expect_equal(f$n, 199)
})

test_that("print, summary, plot and report run", {
  fit <- small_fit()
  expect_output(print(fit), "Baseline rule")
  expect_output(print(summary(fit)), "permutation rule")
  pdf(NULL); expect_invisible(plot(fit)); dev.off()
  rep <- dif_report(fit)
  expect_true(any(grepl("Kraus", rep)))
  tf <- tempfile(fileext = ".md")
  dif_report(fit, file = tf)
  expect_true(file.exists(tf))
})

test_that("references carry pages and quotes", {
  r <- dif_references()
  expect_true(all(c("kraus2024", "strobl2008", "ge2003") %in% r$key))
  k <- r[r$key == "kraus2024", ]
  expect_true(all(nzchar(k$page) & nzchar(k$quote)))
})

test_that("three groups and polytomous items run", {
  set.seed(9)
  n <- 240
  it <- as.data.frame(matrix(sample(0:3, n * 5, replace = TRUE), n))
  g <- rep(c("x", "y", "z"), each = 80)
  f <- difforest(it, g, n_rep = 2, n_perm = 5, num_trees = 50,
                 verbose = FALSE, seed = 1)
  expect_equal(length(f$groups), 3)
})
