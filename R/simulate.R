#' Simulate account lifetimes with the rates measured on a real pool.
#'
#' Accounts enter healthy and leave for `restricted` at a hazard scaled by a
#' per-account frailty term. Follow-up ends at `days`, so accounts that never
#' degrade are right-censored -- which is 145 of the 155 in the pool this is
#' parameterised from.

# Measured on 155 accounts sampled every 5 minutes for 40 days.
POOL_ACCOUNTS <- 155L
POOL_EVENTS <- 10L
POOL_MEAN_FOLLOWUP_DAYS <- 28.0

#' Daily hazard implied by the pool: 10 first-degradations over 155 accounts
#' followed a mean of 28 days.
pool_daily_hazard <- function() {
  POOL_EVENTS / (POOL_ACCOUNTS * POOL_MEAN_FOLLOWUP_DAYS)
}

#' @param n number of accounts
#' @param days administrative censoring time
#' @param hazard baseline daily hazard of a first degradation
#' @param frailty_sd log-normal spread of per-account risk; 0 means every
#'   account is identical, which the pool clearly is not
#' @param cohort optional factor to compare (e.g. warmed vs not); the second
#'   level gets `hazard_ratio` times the baseline hazard
simulate_accounts <- function(n = 155L,
                              days = 40,
                              hazard = pool_daily_hazard(),
                              frailty_sd = 0.5,
                              hazard_ratio = 1.0,
                              seed = NULL) {
  if (!is.null(seed)) set.seed(seed)
  if (n < 1) stop("n must be at least 1")
  if (days <= 0) stop("days must be positive")
  if (hazard <= 0) stop("hazard must be positive")

  cohort <- factor(
    rep(c("standard", "warmed"), length.out = n),
    levels = c("standard", "warmed")
  )
  frailty <- exp(rnorm(n, mean = 0, sd = frailty_sd))
  rate <- hazard * frailty * ifelse(cohort == "warmed", hazard_ratio, 1)

  # Exponential time to first degradation, then administrative censoring.
  latent <- rexp(n, rate = rate)
  observed <- pmin(latent, days)

  data.frame(
    account = seq_len(n),
    cohort = cohort,
    frailty = frailty,
    time = observed,
    # 1 = degraded, 0 = still healthy when follow-up ended
    event = as.integer(latent <= days)
  )
}
