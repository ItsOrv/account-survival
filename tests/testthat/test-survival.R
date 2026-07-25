source(file.path("..", "..", "R", "simulate.R"))
source(file.path("..", "..", "R", "survival.R"))

test_that("events per variable divides the event count", {
  data <- simulate_accounts(n = 155, seed = 1)
  expect_equal(events_per_variable(data, 2), sum(data$event) / 2)
  expect_error(events_per_variable(data, 0), "at least 1")
})

test_that("Kaplan-Meier survival starts at one and never increases", {
  fit <- fit_km(simulate_accounts(n = 300, seed = 2), by_cohort = FALSE)
  expect_lte(max(fit$surv), 1)
  expect_false(is.unsorted(rev(fit$surv)))
})

test_that("the confidence band brackets the estimate", {
  fit <- fit_km(simulate_accounts(n = 300, seed = 3), by_cohort = FALSE)
  point <- survival_at(fit, 30)
  expect_lte(point$lower, point$surv)
  expect_gte(point$upper, point$surv)
})

test_that("no real difference between cohorts is not called significant", {
  data <- simulate_accounts(n = 400, hazard_ratio = 1.0, seed = 4)
  expect_gt(logrank_p(logrank_test(data)), 0.05)
})

test_that("a large difference between cohorts is detected", {
  data <- simulate_accounts(n = 1500, hazard_ratio = 6, seed = 5)
  expect_lt(logrank_p(logrank_test(data)), 0.01)
})

test_that("Cox recovers the direction of a planted hazard ratio", {
  data <- simulate_accounts(n = 3000, hazard_ratio = 4, frailty_sd = 0, seed = 6)
  model <- suppressWarnings(fit_cox(data))
  expect_gt(unname(coef(model)["cohortwarmed"]), 0)
})

test_that("Cox warns when there are too few events for the covariates", {
  data <- simulate_accounts(n = 40, days = 10, seed = 7)
  expect_warning(fit_cox(data), "events per variable")
})

test_that("proportional hazards check returns a table with a global row", {
  data <- simulate_accounts(n = 1000, hazard_ratio = 2, seed = 8)
  check <- check_proportional_hazards(suppressWarnings(fit_cox(data)))
  expect_true("GLOBAL" %in% rownames(check$table))
})

test_that("summarise_fit counts events and censoring consistently", {
  data <- simulate_accounts(n = 155, seed = 9)
  stats <- summarise_fit(data)
  expect_equal(stats$accounts, 155)
  expect_equal(stats$events + stats$censored, 155)
})
