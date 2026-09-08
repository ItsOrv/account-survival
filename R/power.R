#' How big does the pool need to be before a hazard ratio is detectable?
#'
#' Simulate the study repeatedly at a given size and effect, count how often the
#' log-rank test comes out significant. That fraction is the power.

source(file.path("R", "simulate.R"))
source(file.path("R", "survival.R"))

