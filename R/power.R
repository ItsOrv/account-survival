#' How big does the pool need to be before a hazard ratio is detectable?
#'
#' Simulate the study repeatedly at a given size and effect, count how often the
#' log-rank test comes out significant. That fraction is the power.

source(file.path("R", "simulate.R"))
source(file.path("R", "survival.R"))

power_at <- function(n, hazard_ratio, days = 40, replicates = 200,
                     alpha = 0.05, seed = 1) {
  set.seed(seed)
  hits <- 0L
  events <- integer(replicates)

  for (i in seq_len(replicates)) {
    data <- simulate_accounts(
      n = n, days = days, hazard_ratio = hazard_ratio, seed = NULL
    )
    events[i] <- sum(data$event)

    # A test needs at least one event in each arm to say anything.
    per_arm <- tapply(data$event, data$cohort, sum)
    if (any(is.na(per_arm)) || any(per_arm == 0)) next

    if (logrank_p(logrank_test(data)) < alpha) hits <- hits + 1L
  }

  data.frame(
    n = n,
    hazard_ratio = hazard_ratio,
    days = days,
    mean_events = mean(events),
    power = hits / replicates
  )
}

power_curve <- function(sizes = c(155, 400, 1000, 2500),
                        hazard_ratios = c(1.5, 2.0, 3.0),
                        days = 40, replicates = 200, seed = 1) {
  grid <- expand.grid(n = sizes, hazard_ratio = hazard_ratios)
  results <- Map(
    function(n, hr) power_at(n, hr, days = days, replicates = replicates, seed = seed),
    grid$n, grid$hazard_ratio
  )
  do.call(rbind, results)
}
