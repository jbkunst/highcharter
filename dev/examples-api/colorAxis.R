# Shade each source-month cell by its generation in TWh.
generation <- xtabs(twh ~ source + month, highcharter::monthly_generation)
colnames(generation) <- month.abb

hchart(generation) |>
  hc_title(text = "Monthly generation by source") |>
  hc_colorAxis(
    min = 0,
    stops = color_stops(5),
    labels = list(format = "{value} TWh")
  ) |>
  hc_tooltip(pointFormat = "{point.name}: {point.value:.1f} TWh")
