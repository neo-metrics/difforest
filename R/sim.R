#' Simulate item responses with known DIF and impact
#'
#' Generates dichotomous responses under the two-parameter logistic model for
#' a reference and a focal group. The focal group's ability mean is lower by
#' `impact` standard deviations. DIF items are harder for the focal group
#' (uniform DIF: the difficulty rises by `dif_size`) or less discriminating
#' (non-uniform DIF: the slope is multiplied by `1 - dif_size`, which must
#' stay positive).
#'
#' @param n Sizes of the reference and focal groups.
#' @param n_items Number of items.
#' @param dif_items Indices of the DIF items (may be empty).
#' @param dif_size Size of the DIF effect.
#' @param dif_type `"uniform"` or `"nonuniform"`.
#' @param impact Ability mean of the reference group minus that of the focal
#'   group, in standard deviations.
#' @param a_range,b_range Ranges of the uniform distributions for slopes and
#'   difficulties.
#' @param seed Optional random seed.
#' @return A list with `items` (data frame), `group` (factor with levels
#'   `"reference"` and `"focal"`), `theta`, the item parameters `pars` and the
#'   true DIF items `dif_items`.
#' @examples
#' d <- sim_dif(n = c(200, 200), n_items = 8, dif_items = 1, seed = 2)
#' str(d$items)
#' @export
sim_dif <- function(n = c(500, 500), n_items = 20, dif_items = 1:4,
                    dif_size = 0.6, dif_type = c("uniform", "nonuniform"),
                    impact = 0, a_range = c(0.8, 2), b_range = c(-2, 2),
                    seed = NULL) {
  dif_type <- match.arg(dif_type)
  if (length(n) != 2) stop("'n' must give two group sizes.", call. = FALSE)
  if (any(dif_items > n_items | dif_items < 1))
    stop("'dif_items' must lie between 1 and 'n_items'.", call. = FALSE)
  if (dif_type == "nonuniform" && dif_size >= 1)
    stop("For non-uniform DIF, 'dif_size' must be below 1.", call. = FALSE)
  if (!is.null(seed)) set.seed(seed)
  a <- stats::runif(n_items, a_range[1], a_range[2])
  b <- stats::runif(n_items, b_range[1], b_range[2])
  a_f <- a; b_f <- b
  if (length(dif_items)) {
    if (dif_type == "uniform") b_f[dif_items] <- b[dif_items] + dif_size
    else a_f[dif_items] <- a[dif_items] * (1 - dif_size)
  }
  th <- c(stats::rnorm(n[1], 0, 1), stats::rnorm(n[2], -impact, 1))
  g <- factor(rep(c("reference", "focal"), n), levels = c("reference", "focal"))
  A <- rbind(matrix(a, n[1], n_items, byrow = TRUE),
             matrix(a_f, n[2], n_items, byrow = TRUE))
  B <- rbind(matrix(b, n[1], n_items, byrow = TRUE),
             matrix(b_f, n[2], n_items, byrow = TRUE))
  P <- stats::plogis(A * (th - B))
  X <- matrix(stats::rbinom(length(P), 1, P), nrow(P))
  colnames(X) <- sprintf("item%02d", seq_len(n_items))
  list(items = as.data.frame(X), group = g, theta = th,
       pars = data.frame(item = colnames(X), a_ref = a, b_ref = b,
                         a_focal = a_f, b_focal = b_f),
       dif_items = colnames(X)[dif_items])
}
