test_that("matching_strata merges small score levels", {
  s <- c(rep(0, 3), rep(1, 12), rep(2, 2), rep(3, 20), rep(4, 1))
  st <- matching_strata(s, min_stratum = 10)
  expect_length(st, length(s))
  expect_true(all(table(st) >= 10))
  ## order of scores is kept: strata never cross
  expect_true(all(diff(st[order(s)]) >= 0))
})

test_that("matching_strata checks its input", {
  expect_error(matching_strata("a"))
  expect_error(matching_strata(c(1, NA)))
  expect_error(matching_strata(1:5, min_stratum = 1))
})

test_that("permutation stays within strata", {
  g <- factor(rep(c("a", "b"), 50))
  st <- rep(1:5, each = 20)
  set.seed(1)
  gp <- difforest:::.permute_within(g, st)
  expect_equal(as.vector(table(st, g)), as.vector(table(st, gp)))
})

test_that("continuous scores are cut to the resolution of the total score", {
  set.seed(1)
  x <- rnorm(500)
  b <- difforest:::.coarsen(x, 11)
  expect_lte(length(unique(b)), 11)
  expect_true(all(diff(b[order(x)]) >= 0))
  expect_identical(difforest:::.coarsen(1:5, 11), 1:5)
})
