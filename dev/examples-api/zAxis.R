# Each point is a month. Its three coordinates are generation by source.
mix <- as.data.frame.matrix(xtabs(
  twh ~ month + source,
  highcharter::monthly_generation
))
mix$month <- month.abb

hchart(mix, "scatter3d", hcaes(x = Hydro, y = Wind, z = Solar, name = month)) |>
  hc_title(text = "Monthly electricity mix") |>
  hc_chart(
    options3d = list(enabled = TRUE, alpha = 15, beta = 30, depth = 250)
  ) |>
  hc_xAxis(title = list(text = "Hydro (TWh)")) |>
  hc_yAxis(title = list(text = "Wind (TWh)")) |>
  hc_zAxis(
    title = list(text = "Solar (TWh)"),
    min = 0,
    labels = list(format = "{value}")
  ) |>
  hc_legend(enabled = FALSE) |>
  hc_tooltip(
    headerFormat = "<b>{point.name}</b><br/>",
    pointFormat = "Hydro: {point.x:.1f} TWh<br/>Wind: {point.y:.1f} TWh<br/>Solar: {point.z:.1f} TWh"
  )
