#' Kaplan-Meier, log-rank, and a deliberately small Cox model.

suppressPackageStartupMessages(library(survival))

#' Events per variable. With 10 events, a Cox model gets one covariate and no
#' more; the usual rule of thumb is 10 events per covariate, and ignoring it is
#' how you get a hazard ratio of 4.2 that disappears on the next 40 days of data.
events_per_variable <- function(data, n_covariates) {
  if (n_covariates < 1) stop("n_covariates must be at least 1")
  sum(data$event) / n_covariates
}

fit_km <- function(data, by_cohort = TRUE) {
  formula <- if (by_cohort) Surv(time, event) ~ cohort else Surv(time, event) ~ 1
  survfit(formula, data = data)
}

#' Survival probability and CI at a given day.
survival_at <- function(fit, day) {
  summary(fit, times = day, extend = TRUE)
}

logrank_test <- function(data) {
  survdiff(Surv(time, event) ~ cohort, data = data)
}

#' p-value from a survdiff object, which does not carry one directly.
logrank_p <- function(test) {
  pchisq(test$chisq, df = length(test$n) - 1, lower.tail = FALSE)
}

#' Cox proportional hazards with exactly the covariates you can afford.
fit_cox <- function(data, covariates = "cohort") {
  available <- sum(data$event)
  if (available < 10 * length(covariates)) {
    warning(sprintf(
      "%d events for %d covariate(s): below 10 events per variable, treat the estimate as indicative",
      available, length(covariates)
    ))
  }
  formula <- as.formula(paste("Surv(time, event) ~", paste(covariates, collapse = " + ")))
  coxph(formula, data = data)
}

#' Schoenfeld residual test: if this is significant the hazard ratio is not
#' constant over time and a single number does not describe the effect.
check_proportional_hazards <- function(model) {
  cox.zph(model)
}

summarise_fit <- function(data) {
  fit <- fit_km(data, by_cohort = FALSE)
  at_30 <- survival_at(fit, 30)

  list(
    accounts = nrow(data),
    events = sum(data$event),
    censored = sum(data$event == 0),
    median_followup = median(data$time),
    survival_at_30 = at_30$surv,
    survival_at_30_lower = at_30$lower,
    survival_at_30_upper = at_30$upper
  )
}
