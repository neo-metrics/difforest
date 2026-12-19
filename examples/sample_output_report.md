# DIF report (difforest)

## Data and settings

- Examinees: 1000 (reference 500, focal 500).
- Items: 20.
- Predictors of group membership: the items, the total score and a random Bernoulli(.5) baseline (Kraus et al., 2024, p. 173).
- Forests: ranger, 500 trees, mtry = 4, 10 forests on the observed data; mean out-of-bag error 0.314.
- Permutation null: 199 data sets with group labels permuted within 21 strata of the purified first-component weighted score, 500 trees per forest.

## Results

- Baseline rule (an item's 95% interval lies above the baseline's; Kraus et al., 2024, p. 175): item01, item02, item03, item04, item06, item08, item09, item11, item12, item15, item16, item17, item18, item20.
- Matched permutation rule (adjusted p <= 0.05, maxT adjustment): item03, item04.

The baseline rule also flags item01, item02, item06, item08, item09, item11, item12, item15, item16, item17, item18, item20. The permutation null keeps the ability difference between the groups, so an item that only reflects that difference is not flagged by the permutation rule. Kraus et al. (2024, p. 177) report that the baseline rule can exceed a 5% false positive rate even with person parameters in the forest.

The ability predictor's importance is 0.0434 (baseline -7.63e-05). A large value means the groups differ in ability (impact), which is not DIF by itself.

Purification rounds (items removed from the matching score):
1. item03, item04
2. item03, item04

| Item | Importance | Interval | Null threshold | p | adj. p | Baseline rule | Permutation rule |
|---|---|---|---|---|---|---|---|
| item01 | 0.00483 | [0.00425, 0.00542] | 0.00438 | 0.03 | 0.435 | DIF |  |
| item02 | 0.02 | [0.0188, 0.0213] | 0.021 | 0.06 | 0.685 | DIF |  |
| item03 | 0.0198 | [0.0191, 0.0204] | 0.00684 | 0.005 | 0.005 | DIF | DIF |
| item04 | 0.046 | [0.0448, 0.0472] | 0.0172 | 0.005 | 0.005 | DIF | DIF |
| item05 | 8.16e-05 | [-0.000494, 0.000657] | 0.0114 | 0.945 |    1 |  |  |
| item06 | 0.00506 | [0.00419, 0.00593] | 0.0244 | 0.915 |    1 | DIF |  |
| item07 | 0.00145 | [0.000949, 0.00195] | 0.00889 | 0.71 |    1 |  |  |
| item08 | 0.00435 | [0.00379, 0.00492] | 0.0228 | 0.88 |    1 | DIF |  |
| item09 | 0.00281 | [0.00262, 0.003] | 0.00458 | 0.225 | 0.995 | DIF |  |
| item10 | -0.000221 | [-0.000568, 0.000125] | 0.00671 | 0.855 |    1 |  |  |
| item11 | 0.00333 | [0.00292, 0.00374] | 0.0113 | 0.525 |    1 | DIF |  |
| item12 | 0.00468 | [0.00373, 0.00564] | 0.00933 | 0.36 |    1 | DIF |  |
| item13 | -0.00138 | [-0.00207, -0.00069] | 0.019 | 0.99 |    1 |  |  |
| item14 | 0.000999 | [0.000562, 0.00144] | 0.0134 | 0.935 |    1 |  |  |
| item15 | 0.00328 | [0.00297, 0.00358] | 0.006 | 0.26 |    1 | DIF |  |
| item16 | 0.00211 | [0.0016, 0.00262] | 0.0109 | 0.75 |    1 | DIF |  |
| item17 | 0.00166 | [0.00123, 0.0021] | 0.00714 | 0.645 |    1 | DIF |  |
| item18 | 0.00474 | [0.00417, 0.0053] | 0.0135 | 0.61 |    1 | DIF |  |
| item19 | -0.000869 | [-0.00115, -0.000588] | 0.00916 | 0.97 |    1 |  |  |
| item20 | 0.00487 | [0.00404, 0.00569] | 0.0246 | 0.875 |    1 | DIF |  |

A flag says that group membership can be predicted from an item beyond the matching score. Look at the item's content before calling it biased.

## Sources

- Kraus, E. B., Wild, J., & Hilbert, S. (2024). Using interpretable machine learning for differential item functioning detection in psychometric tests. Applied Psychological Measurement, 48(4-5), 167-186. doi:10.1177/01466216241238744
    - p. 170: "In this article we propose a novel method to identify DIF by determining unfair items in psychometric tests." (used for: The method that difforest implements.)
    - p. 173: "a random Bernoulli distributed variable with p = .5 was added to the dataset" (used for: The random baseline predictor.)
    - p. 179: "The number of trees was set to 500 without constraints to the tree depth." (used for: Default num_trees = 500.)
    - p. 179: "Mtry, the size of the set of variables to be chosen from at each split, was set to <U+221A>p." (used for: Default mtry.)
    - p. 174: "ten iterations of permutation variable importance scores and confidence intervals for all predictors were computed." (used for: Default n_rep = 10 and the intervals of the baseline rule.)
    - p. 175: "whenever its importance exceeded the importance of the random variable" (used for: The baseline rule.)
    - p. 177: "the fpr exceeded the desirably threshold of five percent, when person parameters were included." (used for: Reason for the permutation rule: the baseline rule can exceed its nominal error rate.)
- Wolandt, K., & Kraus, E. B. (2026). Unpacking random forest-based detection of differential item functioning (DIF): The roles of DIF and item impact effect sizes and factor correlation [Preprint]. PsyArXiv. doi:10.31234/osf.io/nw4ku_v1
    - abstract: "While DIF detection rates were not largely affected by item impact effects, false positive rates were elevated in impact conditions." (used for: Reason for the permutation rule: false positives under impact.)
- Strobl, C., Boulesteix, A.-L., Kneib, T., Augustin, T., & Zeileis, A. (2008). Conditional variable importance for random forests. BMC Bioinformatics, 9, 307. doi:10.1186/1471-2105-9-307
    - Section 3 (Results): "With this scheme the importance scores of the correlated predictor variables are highly overestimated." (used for: Why item importances rise with impact: items correlate with the ability that differs between groups.)
    - Section 2.4: "only within groups of observations with Z = z" (used for: Model for permuting group labels only within strata of the matching score.)
- Linacre, J. M., & Wright, B. D. (1987). Item bias: Mantel-Haenszel and the Rasch model (MESA Memorandum No. 39). MESA Psychometric Laboratory, University of Chicago. ERIC ED281859.
    - p. 14: "If examinees are grouped by raw score on the test of which the item in question was a part, the arbitrary nature of the intervals may be removed." (used for: Raw-score strata as the matching criterion.)
- Ge, Y., Dudoit, S., & Speed, T. P. (2003). Resampling-based multiple testing for microarray data analysis. TEST, 12(1), 1-77. doi:10.1007/BF02595811
    - p. 12 (Technical Report 633, Section 3.1): "Strong control of the FWER also holds under the assumption of subset pivotality." (used for: The single-step maxT adjustment (p_adjust = "maxT").)
- Wright, M. N., & Ziegler, A. (2017). ranger: A fast implementation of random forests for high dimensional data in C++ and R. Journal of Statistical Software, 77(1), 1-17. doi:10.18637/jss.v077.i01
