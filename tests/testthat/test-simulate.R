source(file.path("..", "..", "R", "simulate.R"))

test_that("pool hazard matches the observed rate", {
  # 10 events / (155 accounts * 28 days)
