# One simulated year, with a separate seasonal peak for each source.
month <- 1:12
season <- function(baseline, amplitude, peak) {
  round(baseline + amplitude * cos(2 * pi * (month - peak) / 12), 1)
}
sources <- c("Hydro", "Wind", "Solar")
monthly_generation <- data.frame(
  month = rep(month, times = 3),
  source = factor(rep(sources, each = 12), levels = sources),
  twh = c(season(365, 42, 8), season(232, 48, 2), season(135, 73, 7))
)
save(monthly_generation, file = "data/monthly_generation.rda", version = 2)
