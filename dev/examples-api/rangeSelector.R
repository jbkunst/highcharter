# Use the buttons to compare short and long windows of the same series.
solar <- subset(highcharter::monthly_generation, source == "Solar")
# Give the twelve monthly totals calendar dates for the Stock time axis.
monthly <- ts(solar$twh, start = 2025, frequency = 12)

highchart(type = "stock") |>
  hc_add_series(monthly, name = "Solar generation") |>
  hc_title(text = "Monthly solar generation") |>
  hc_subtitle(text = "Simulated generation on a 2025 calendar") |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_tooltip(xDateFormat = "%B %Y", valueDecimals = 1, valueSuffix = " TWh") |>
  hc_xAxis(minRange = 28 * 24 * 3600 * 1000) |>
  hc_rangeSelector(
    verticalAlign = "bottom",
    selected = 1,
    buttons = list(
      list(type = "month", count = 3, text = "3m"),
      list(type = "month", count = 6, text = "6m"),
      list(type = "all", text = "All")
    )
  )
