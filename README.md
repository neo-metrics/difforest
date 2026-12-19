<p>
  <a href="https://github.com/neo-metrics">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="man/figures/neo-metrics-logo-dark.svg">
      <img src="man/figures/neo-metrics-logo.svg" alt="neo-metrics" height="36">
    </picture>
  </a>
</p>

# difforest

Random forest detection of differential item functioning (DIF) with a
score-matched permutation null.

`difforest` implements the random forest method of Kraus, Wild and Hilbert
(2024, *Applied Psychological Measurement*): a forest predicts group
membership from the item responses, an ability estimate and a random
Bernoulli baseline, and an item is flagged when its permutation importance
exceeds the baseline's. Until now that method existed only as analysis code
attached to the article.

The baseline rule flags too many items when the groups differ in ability
(impact): every item carries information about ability, and ability carries
information about group. `difforest` adds a second rule. It permutes the
group labels only within strata of the matching score, refits the forest
many times, and compares each item's importance with this null. The null
keeps the ability difference between the groups but removes any group
effect on an item beyond the matching score, much as Mantel-Haenszel
matching on the raw score does. Items get p-values, adjusted for multiple
testing (single-step maxT by default), and the matching score can be
purified of flagged items.

## Installation

```r
# install.packages("remotes")
remotes::install_github("neo-metrics/difforest", build_vignettes = TRUE)
```

or, from a downloaded source package,
`install.packages("difforest_0.1.1.tar.gz", repos = NULL, type = "source")`.
The package needs R 4.0.0 or later and `ranger`.

## Example

```r
library(difforest)
d <- sim_dif(n = c(500, 500), n_items = 20, dif_items = 1:4,
             dif_size = 0.6, impact = 1, seed = 1)
fit <- difforest(d$items, d$group, seed = 1)
fit            # both rules side by side
plot(fit)      # importances, baseline interval and null thresholds
dif_report(fit, file = "dif-report.md")   # written report with sources
dif_references()                          # every source, page and quote
```

Item scores may be dichotomous or polytomous, and there may be more than two
groups. Ability estimates from an IRT program (for example WLE or EAP from
`mirt`) can be passed as `ability` and as `matching`.

The `examples/` folder holds the script, input data and output of the
example in the Computer Program Exchange note.

## License

GPL (>= 3)
