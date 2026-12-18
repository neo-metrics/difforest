#' difforest: random forest DIF detection with a score-matched permutation null
#'
#' Implements the random forest approach to differential item functioning of
#' Kraus, Wild and Hilbert (2024) and adds a permutation null in which group
#' labels are shuffled only within strata of the matching score, so that
#' impact does not produce false DIF flags. Main function: [difforest()].
#' Helpers: [sim_dif()] for data with known DIF and impact,
#' [matching_strata()], [dif_report()] and [dif_references()].
#'
#' @keywords internal
#' @importFrom stats sd qt quantile p.adjust rbinom rnorm runif plogis setNames
#' @importFrom graphics arrows axis legend par points segments abline plot.new
#'   plot.window title box mtext rect
#' @importFrom utils head
"_PACKAGE"
