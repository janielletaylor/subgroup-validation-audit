# Written by Claude (Anthropic), an AI assistant, November 2026.
# See README, "Contributions and use of AI".
# R cross-check (PLAN.md section 13). Base R only, no packages.
# Run from the repo root after the notebook:  Rscript R/crosscheck.R
d  <- read.csv("results/test_predictions.csv")
py <- read.csv("results/crosscheck_python.csv")
check_group <- sub(".*, ", "", py$quantity[2])        # group name written by the notebook

# 1. Overall AUROC, by the Mann-Whitney formula
r  <- rank(d$p_lr); n1 <- sum(d$y == 1); n0 <- sum(d$y == 0)
auc <- (sum(r[d$y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)

# 2. Calibration slope in one race group: glm of outcome on logit(p)
s  <- d[d$race_grp == check_group, ]
lp <- qlogis(pmin(pmax(s$p_lr, 1e-6), 1 - 1e-6))
slope <- unname(coef(glm(s$y ~ lp, family = binomial))[2])

# 3. False-negative rate of the flag in that group
fnr <- 1 - mean(s$flag_p_lr[s$y == 1])

py$R <- c(auc, slope, fnr)
py$abs_diff <- abs(py$python - py$R)
py$agree <- py$abs_diff < 1e-6
print(py, digits = 6)
write.csv(py, "results/crosscheck_python_vs_R.csv", row.names = FALSE)
if (!all(py$agree)) message("Python and R disagree on at least one number: explain why before reporting.")
