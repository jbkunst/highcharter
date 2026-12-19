# Illustrative monthly profiles, in TWh. These are simulated values.
library(highcharter)

month <- 1:12
season <- function(baseline, amplitude, peak) {
  round(baseline + amplitude * cos(2 * pi * (month - peak) / 12), 1)
}

highchart() |>
  hc_chart(type = "spline") |>
  hc_title(text = "A year of hydro, wind and solar") |>
  hc_subtitle(text = "Simulated monthly electricity generation") |>
  hc_xAxis(categories = month.abb) |>
  hc_yAxis(min = 0, title = list(text = "Generation (TWh)")) |>
  hc_add_series(name = "Hydro", data = season(365, 42, 8), color = "#286AA3") |>
  hc_add_series(name = "Wind", data = season(232, 48, 2), color = "#16816F") |>
  hc_add_series(name = "Solar", data = season(135, 73, 7), color = "#CA720D") |>
  hc_plotOptions(spline = list(marker = list(enabled = FALSE))) |>
  hc_tooltip(
    shared = TRUE,
    table = TRUE,
    valueDecimals = 1,
    valueSuffix = " TWh"
  )
