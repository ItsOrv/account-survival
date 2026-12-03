# account-survival

How long does a pooled Telegram account survive before it is restricted, and how
large does the pool have to be before you can prove anything about it?

I run a pool of ~160 accounts. Ten of them hit their first restriction over 40
days of monitoring; the other 145 were still healthy when the window closed.
That shape — a handful of events and a large right-censored majority — is a
survival problem, not a classification one, and treating it as classification
throws away the censored accounts.

This is the analysis. The companion repo
[tg-account-risk](https://github.com/ItsOrv/tg-account-risk) asks whether the
same telemetry supports a predictive model.

## The data

| | |
|---|---|
| accounts | 155 |
| first restrictions observed | 10 |
| still healthy at the end | 145 (right-censored) |
| mean follow-up | 28 days |
| implied daily hazard | 10 / (155 × 28) = 0.0023 |

The simulator in `R/simulate.R` is calibrated to that hazard rather than
shipping operational data. Per-account frailty is log-normal, because risk is
not spread evenly: a minority of accounts account for most of the trouble.

## What it does

```
R/simulate.R    account lifetimes at the observed hazard, with censoring
R/survival.R    Kaplan-Meier, log-rank, Cox, proportional hazards check
R/power.R       simulation-based power: what pool size detects what effect
analysis/report.R  reproduces every number below
```

```bash
Rscript analysis/report.R
```

## Results

**Survival.** At the observed hazard, 89.7% of accounts are still healthy on day
30 (95% CI 85.0% – 94.6%).

**Cox, and why it has one covariate.** Ten events. The usual rule is ten events
per covariate, so the model gets exactly one and the estimate is still soft:

| covariates | events each |
|---|---|
| 1 | 16.0 |
| 2 | 8.0 |
| 3 | 5.3 |

Fitting age, proxy provider, warmup phase, and cohort together would produce
four confident-looking hazard ratios off ten events. They would not survive the
next 40 days of data.

**Power.** 200 simulated studies per cell, log-rank at α = 0.05:

| pool size | HR 1.5 | HR 2.0 | HR 3.0 |
|---|---|---|---|
| 155 | 0.18 | 0.34 | **0.83** |
| 400 | 0.30 | 0.71 | 0.99 |
| 1000 | 0.57 | **0.98** | 1.00 |
| 2500 | **0.94** | 1.00 | 1.00 |

At the pool size I actually have, only a tripling of risk is detectable. A 50%
increase — which is a large effect operationally, easily worth changing a proxy
provider over — needs about 2,500 accounts to establish at 80% power.

That is the useful result. It means an A/B test on warmup strategy across the
current pool cannot settle anything short of a very large effect, and running
one anyway produces a p-value that is mostly noise.

## Tests

```bash
cd tests && Rscript testthat.R
```

28 tests: the simulator's censoring boundary, monotone survival curves,
confidence bands bracketing the estimate, log-rank staying quiet when there is
no effect and firing when there is, and Cox recovering the direction of a
planted hazard ratio.

## Licence

MIT.
