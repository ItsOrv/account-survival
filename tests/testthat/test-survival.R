source(file.path("..", "..", "R", "simulate.R"))
source(file.path("..", "..", "R", "survival.R"))

test_that("events per variable divides the event count", {
  data <- simulate_accounts(n = 155, seed = 1)
