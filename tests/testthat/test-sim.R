test_that("sim_dif returns the requested structure", {
  d <- sim_dif(n = c(100, 80), n_items = 6, dif_items = 2, seed = 1)
  expect_equal(dim(d$items), c(180, 6))
  expect_equal(as.vector(table(d$group)), c(100, 80))
  expect_true(all(unlist(d$items) %in% 0:1))
  expect_equal(d$dif_items, "item02")
  expect_equal(d$pars$b_focal[2] - d$pars$b_ref[2], 0.6)
})

test_that("sim_dif makes impact and non-uniform DIF", {
  d <- sim_dif(n = c(2000, 2000), n_items = 4, dif_items = 1,
               dif_type = "nonuniform", dif_size = 0.5, impact = 1, seed = 2)
  m <- tapply(d$theta, d$group, mean)
  expect_gt(m["reference"] - m["focal"], 0.8)
  expect_equal(d$pars$a_focal[1], d$pars$a_ref[1] * 0.5)
  expect_error(sim_dif(dif_type = "nonuniform", dif_size = 1.2))
  expect_error(sim_dif(n_items = 3, dif_items = 5))
})
