# Show how a dashed series can continue a solid one at the September point.
# Use the final quarter of the simulated year as an illustrative forecast.
wind <- subset(highcharter::monthly_generation, source == "Wind")
highcharts_demo() |>
  hc_title(text = "Wind generation and a fourth-quarter forecast") |>
  hc_subtitle(text = "Simulated monthly generation in TWh") |>
  hc_tooltip(shared = FALSE) |>
  hc_series(
    list(
      name = "Wind through September",
      color = "#16816F",
      data = wind$twh[wind$month <= 9]
    ),
    list(
      name = "Wind forecast",
      color = "#16816F",
      dashStyle = "Dash",
      pointStart = 8,
      data = wind$twh[wind$month >= 9]
    )
  )
