# Shade the months outside the visible range. Drag a handle to change the range.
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
  hc_navigator(
    maskInside = FALSE,
    handles = list(width = 10, height = 20)
  )
