# Click a quarterly total to see the three months that make it up.
monthly <- aggregate(twh ~ month, highcharter::monthly_generation, sum)
monthly$quarter <- paste0("Q", (monthly$month - 1L) %/% 3L + 1L)
quarterly <- aggregate(twh ~ quarter, monthly, sum)
detail <- lapply(quarterly$quarter, function(quarter) {
  rows <- monthly[monthly$quarter == quarter, ]
  points <- data.frame(name = month.abb[rows$month], y = rows$twh)
  list(id = quarter, name = quarter, type = "column", data = list_parse(points))
})

hchart(
  quarterly,
  "column",
  hcaes(name = quarter, y = twh, drilldown = quarter),
  name = "Generation",
  colorByPoint = TRUE
) |>
  hc_title(text = "Quarterly electricity generation") |>
  hc_subtitle(
    text = "Hydro, wind and solar combined. Select a quarter to see its months."
  ) |>
  hc_xAxis(type = "category", title = list(text = NULL)) |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_tooltip(valueDecimals = 1, valueSuffix = " TWh") |>
  hc_legend(enabled = FALSE) |>
  hc_drilldown(
    series = detail,
    breadcrumbs = list(showFullPath = FALSE, format = "Back to quarters")
  )
