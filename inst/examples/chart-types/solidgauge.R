library(highcharter)

#' ## solidgauge
col_stops <- data.frame(
  q = c(0.15, 0.4, .8),
  c = c('#55BF3B', '#DDDF0D', '#DF5353'),
  stringsAsFactors = FALSE
)

chart <- highchart() |>
  hc_chart(type = "solidgauge") |>
  hc_pane(
    startAngle = -90,
    endAngle = 90,
    innerSize = "60%",
    background = list(
      outerRadius = '100%',
      innerRadius = '60%',
      shape = "arc"
    )
  ) |>
  hc_tooltip(enabled = FALSE) |>
  hc_yAxis(
    stops = list_parse(col_stops, keep_names = FALSE),
    lineWidth = 0,
    minorTickWidth = 0,
    tickAmount = 2,
    min = 0,
    max = 100,
    labels = list(y = 26, style = list(fontSize = "22px"))
  ) |>
  hc_add_series(
    data = 90,
    dataLabels = list(
      y = -50,
      borderWidth = 0,
      useHTML = TRUE,
      style = list(fontSize = "40px")
    )
  ) |>
  hc_size(height = 300)

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
