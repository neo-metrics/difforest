## Sample script for the difforest Computer Program Exchange note
library(difforest)
d <- sim_dif(n = c(500, 500), n_items = 20, dif_items = 1:4,
             dif_size = 0.6, impact = 1, seed = 1)
write.csv(data.frame(group = d$group, d$items), "sample_input.csv",
          row.names = FALSE)

## Analysis as shown in the note (sample_input.csv holds the same data:
## column 1 is the group, columns 2 to 21 the item scores)
t0 <- proc.time()
fit <- difforest(d$items, d$group, seed = 1)
elapsed <- (proc.time() - t0)[["elapsed"]]
print(fit)
summary(fit)
cat(sprintf("\nElapsed time: %.0f seconds\n", elapsed))
png("sample_output_plot.png", width = 900, height = 700, res = 120)
plot(fit)
dev.off()
dif_report(fit, file = "sample_output_report.md")
sessionInfo()
