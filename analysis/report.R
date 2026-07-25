#!/usr/bin/env Rscript
# Reproduces every number quoted in the README.

source(file.path("R", "simulate.R"))
source(file.path("R", "survival.R"))
source(file.path("R", "power.R"))

rule <- function(title) cat("\n", title, "\n", strrep("-", nchar(title)), "\n", sep = "")

pool <- simulate_accounts(n = 155, days = 40, hazard_ratio = 1.0, seed = 42)

rule("Pool as observed")
summary_stats <- summarise_fit(pool)
cat(sprintf("accounts          %d\n", summary_stats$accounts))
cat(sprintf("degraded          %d\n", summary_stats$events))
cat(sprintf("still healthy     %d (right-censored)\n", summary_stats$censored))
cat(sprintf("median follow-up  %.1f days\n", summary_stats$median_followup))
cat(sprintf(
  "survival at day 30  %.3f  (95%% CI %.3f - %.3f)\n",
  summary_stats$survival_at_30,
  summary_stats$survival_at_30_lower,
  summary_stats$survival_at_30_upper
))

rule("Events per variable")
for (k in 1:3) {
  cat(sprintf("%d covariate(s): %.1f events each\n", k, events_per_variable(pool, k)))
}

rule("Cox, one covariate")
model <- suppressWarnings(fit_cox(pool, covariates = "cohort"))
print(summary(model)$coefficients)
cat("\nProportional hazards check:\n")
print(check_proportional_hazards(model))

rule("Log-rank, no real difference between cohorts")
test <- logrank_test(pool)
cat(sprintf("chisq %.3f, p = %.3f\n", test$chisq, logrank_p(test)))

rule("Power: how large a pool detects a hazard ratio")
curve <- power_curve(
  sizes = c(155, 400, 1000, 2500),
  hazard_ratios = c(1.5, 2.0, 3.0),
  replicates = 200,
  seed = 7
)
print(curve, row.names = FALSE)

rule("Reading")
smallest <- curve[curve$power >= 0.8, ]
if (nrow(smallest) == 0) {
  cat("No configuration in the grid reaches 80% power.\n")
} else {
  best <- smallest[order(smallest$n), ][1, ]
  cat(sprintf(
    "First configuration at 80%% power: n = %d, hazard ratio %.1f (%.0f events).\n",
    best$n, best$hazard_ratio, best$mean_events
  ))
}
