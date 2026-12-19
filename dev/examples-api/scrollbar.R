# Scroll through a six-month window. Select All to hide the unneeded scrollbar.
solar <- subset(highcharter::monthly_generation, source == "Solar")
# Give the twelve monthly totals calendar dates for the Stock time axis.
monthly <- ts(solar$twh, start = 2025, frequency = 12)

highchart(type = "stock") |>
  hc_add_series(monthly, name = "Solar generation") |>
  hc_title(text = "Monthly solar generation") |>
  hc_subtitle(text = "Simulated generation on a 2025 calendar") |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_tooltip(xDateFormat = "%B %Y", valueDecimals = 1, valueSuffix = " TWh") |>
  hc_rangeSelector(selected = 2) |>
  hc_scrollbar(showFull = FALSE)
