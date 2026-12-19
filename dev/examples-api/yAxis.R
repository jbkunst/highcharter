# Highlight the generation range where wind and solar cross.
highcharts_demo() |>
  hc_yAxis(
    plotBands = list(list(
      from = 180,
      to = 210,
      color = "rgba(53, 183, 121, 0.12)",
      label = list(text = "180 to 210 TWh", align = "left")
    ))
  )

# Compare the solar total (left) with its share of the three sources (right).
mix <- xtabs(twh ~ month + source, highcharter::monthly_generation)
solar <- as.numeric(mix[, "Solar"])
share <- 100 * solar / as.numeric(rowSums(mix))

highchart() |>
  hc_title(text = "Solar generation and its share of the monthly mix") |>
  hc_xAxis(categories = month.abb) |>
  hc_yAxis(
    list(id = "generation", min = 0, title = list(text = "Generation (TWh)")),
    list(
      id = "share",
      min = 0,
      title = list(text = "Solar share (%)"),
      opposite = TRUE
    )
  ) |>
  hc_add_series(
    name = "Solar generation",
    type = "column",
    data = solar,
    yAxis = "generation",
    tooltip = list(valueSuffix = " TWh")
  ) |>
  hc_add_series(
    name = "Solar share",
    type = "spline",
    data = share,
    yAxis = "share",
    tooltip = list(valueSuffix = "%")
  ) |>
  hc_tooltip(shared = TRUE, table = TRUE, valueDecimals = 1)
