#!/usr/bin/env Rscript
# Reproduces every number quoted in the README.

source(file.path("R", "simulate.R"))
source(file.path("R", "survival.R"))
source(file.path("R", "power.R"))

rule <- function(title) cat("\n", title, "\n", strrep("-", nchar(title)), "\n", sep = "")

