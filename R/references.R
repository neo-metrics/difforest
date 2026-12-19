## Registry of the sources difforest relies on. Every entry carries where the
## statement was read; quotes are verbatim and pages are the printed pages.

.dif_refs <- function() {
  r <- function(key, citation, page, quote, used_for, checked) {
    data.frame(key = key, citation = citation, page = page, quote = quote,
               used_for = used_for, checked = checked,
               stringsAsFactors = FALSE)
  }
  rbind(
    r("kraus2024",
      "Kraus, E. B., Wild, J., & Hilbert, S. (2024). Using interpretable machine learning for differential item functioning detection in psychometric tests. Applied Psychological Measurement, 48(4-5), 167-186. doi:10.1177/01466216241238744",
      "p. 170",
      "In this article we propose a novel method to identify DIF by determining unfair items in psychometric tests.",
      "The method that difforest implements.",
      "Open-access PDF on the LMU Munich repository (epub.ub.uni-muenchen.de/120019)."),
    r("kraus2024",
      "Kraus et al. (2024), see above.",
      "p. 173",
      "a random Bernoulli distributed variable with p = .5 was added to the dataset",
      "The random baseline predictor.",
      "Same PDF."),
    r("kraus2024",
      "Kraus et al. (2024), see above.",
      "p. 179",
      "The number of trees was set to 500 without constraints to the tree depth.",
      "Default num_trees = 500.",
      "Same PDF."),
    r("kraus2024",
      "Kraus et al. (2024), see above.",
      "p. 179",
      "Mtry, the size of the set of variables to be chosen from at each split, was set to \u221ap.",
      "Default mtry.",
      "Same PDF."),
    r("kraus2024",
      "Kraus et al. (2024), see above.",
      "p. 174",
      "ten iterations of permutation variable importance scores and confidence intervals for all predictors were computed.",
      "Default n_rep = 10 and the intervals of the baseline rule.",
      "Same PDF. The article does not give the interval formula; difforest uses a t interval for the mean."),
    r("kraus2024",
      "Kraus et al. (2024), see above.",
      "p. 175",
      "whenever its importance exceeded the importance of the random variable",
      "The baseline rule.",
      "Same PDF."),
    r("kraus2024",
      "Kraus et al. (2024), see above.",
      "p. 177",
      "the fpr exceeded the desirably threshold of five percent, when person parameters were included.",
      "Reason for the permutation rule: the baseline rule can exceed its nominal error rate.",
      "Same PDF; 'desirably' is as printed."),
    r("wolandt2026",
      "Wolandt, K., & Kraus, E. B. (2026). Unpacking random forest-based detection of differential item functioning (DIF): The roles of DIF and item impact effect sizes and factor correlation [Preprint]. PsyArXiv. doi:10.31234/osf.io/nw4ku_v1",
      "abstract",
      "While DIF detection rates were not largely affected by item impact effects, false positive rates were elevated in impact conditions.",
      "Reason for the permutation rule: false positives under impact.",
      "Title page and abstract read in the preprint PDF on PsyArXiv (posted 4 Sep 2026)."),
    r("strobl2008",
      "Strobl, C., Boulesteix, A.-L., Kneib, T., Augustin, T., & Zeileis, A. (2008). Conditional variable importance for random forests. BMC Bioinformatics, 9, 307. doi:10.1186/1471-2105-9-307",
      "Section 3 (Results)",
      "With this scheme the importance scores of the correlated predictor variables are highly overestimated.",
      "Why item importances rise with impact: items correlate with the ability that differs between groups.",
      "Open-access article on PubMed Central (PMC2491635)."),
    r("strobl2008",
      "Strobl et al. (2008), see above.",
      "Section 2.4",
      "only within groups of observations with Z = z",
      "Model for permuting group labels only within strata of the matching score.",
      "Same article."),
    r("linacre1987",
      "Linacre, J. M., & Wright, B. D. (1987). Item bias: Mantel-Haenszel and the Rasch model (MESA Memorandum No. 39). MESA Psychometric Laboratory, University of Chicago. ERIC ED281859.",
      "p. 14",
      "If examinees are grouped by raw score on the test of which the item in question was a part, the arbitrary nature of the intervals may be removed.",
      "Raw-score strata as the matching criterion.",
      "Checked against the copy on rasch.org (memo39.pdf), dated February 1987, and the ERIC record (ED281859), dated Feb 87."),
    r("ge2003",
      "Ge, Y., Dudoit, S., & Speed, T. P. (2003). Resampling-based multiple testing for microarray data analysis. TEST, 12(1), 1-77. doi:10.1007/BF02595811",
      "p. 12 (Technical Report 633, Section 3.1)",
      "Strong control of the FWER also holds under the assumption of subset pivotality.",
      "The single-step maxT adjustment (p_adjust = \"maxT\").",
      "UC Berkeley Technical Report 633 (January 2003); page is the report's, not the journal's."),
    r("wright2017",
      "Wright, M. N., & Ziegler, A. (2017). ranger: A fast implementation of random forests for high dimensional data in C++ and R. Journal of Statistical Software, 77(1), 1-17. doi:10.18637/jss.v077.i01",
      "", "", "Default forest engine.",
      "citation('ranger') in the installed package."),
    r("liaw2002",
      "Liaw, A., & Wiener, M. (2002). Classification and regression by randomForest. R News, 2(3), 18-22.",
      "", "", "Optional engine, the one Kraus et al. (2024) used.",
      "citation('randomForest') in the installed package.")
  )
}

#' Sources used by difforest, with pages and original statements
#'
#' @return A data frame with one row per statement: the citation, the page,
#'   the verbatim quote, what difforest uses it for and where it was checked.
#' @examples
#' refs <- dif_references()
#' refs[refs$key == "kraus2024", c("page", "quote")]
#' @export
dif_references <- function() .dif_refs()
