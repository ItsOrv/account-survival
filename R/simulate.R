#' Simulate account lifetimes with the rates measured on a real pool.
#'
#' Accounts enter healthy and leave for `restricted` at a hazard scaled by a
#' per-account frailty term. Follow-up ends at `days`, so accounts that never
