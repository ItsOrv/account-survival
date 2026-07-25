source(file.path("..", "..", "R", "simulate.R"))

test_that("pool hazard matches the observed rate", {
  # 10 events / (155 accounts * 28 days)
  expect_equal(pool_daily_hazard(), 10 / (155 * 28), tolerance = 1e-12)
})

test_that("simulate returns one row per account with the expected columns", {
  data <- simulate_accounts(n = 50, days = 40, seed = 1)
  expect_equal(nrow(data), 50)
  expect_setequal(names(data), c("account", "cohort", "frailty", "time", "event"))
})

test_that("event is binary and time never exceeds follow-up", {
  data <- simulate_accounts(n = 200, days = 40, seed = 2)
  expect_true(all(data$event %in% c(0L, 1L)))
  expect_true(all(data$time <= 40))
  expect_true(all(data$time > 0))
})

test_that("censored accounts sit exactly at the follow-up boundary", {
  data <- simulate_accounts(n = 300, days = 40, seed = 3)
  censored <- data[data$event == 0, ]
  expect_true(all(censored$time == 40))
})

test_that("most accounts are censored at the observed hazard", {
  data <- simulate_accounts(n = 155, days = 40, seed = 4)
  expect_lt(sum(data$event), 40)
  expect_gt(sum(data$event == 0), 100)
})

test_that("a seed reproduces the same pool", {
  expect_equal(simulate_accounts(n = 30, seed = 9), simulate_accounts(n = 30, seed = 9))
})

test_that("raising the hazard produces more events", {
  low <- simulate_accounts(n = 400, hazard = 0.001, seed = 5)
  high <- simulate_accounts(n = 400, hazard = 0.05, seed = 5)
  expect_gt(sum(high$event), sum(low$event))
})

test_that("hazard ratio shifts the warmed cohort", {
  data <- simulate_accounts(n = 3000, hazard_ratio = 5, seed = 6)
  by_cohort <- tapply(data$event, data$cohort, mean)
  expect_gt(by_cohort[["warmed"]], by_cohort[["standard"]])
})

test_that("invalid arguments are rejected", {
  expect_error(simulate_accounts(n = 0), "n must be")
  expect_error(simulate_accounts(days = 0), "days must be")
  expect_error(simulate_accounts(hazard = 0), "hazard must be")
})
