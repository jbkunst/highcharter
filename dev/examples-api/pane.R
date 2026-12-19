# Use the half-circle dial to show wind's share of the three-source total.
generation <- highcharter::monthly_generation
wind_share <- 100 *
  sum(generation$twh[generation$source == "Wind"]) /
  sum(generation$twh)

highchart() |>
  hc_chart(type = "gauge") |>
  hc_title(text = "Wind's share of annual generation") |>
  hc_subtitle(text = "Share of the hydro, wind and solar total") |>
  hc_pane(
    startAngle = -90,
    endAngle = 90,
    center = c("50%", "75%"),
    size = "110%"
  ) |>
  hc_yAxis(
    min = 0,
    max = 100,
    tickInterval = 25,
    labels = list(format = "{value}%"),
    title = list(text = NULL)
  ) |>
  hc_add_series(
    name = "Wind",
    data = round(wind_share, 1),
    dataLabels = list(format = "{y:.1f}%"),
    tooltip = list(valueSuffix = "%")
  )
