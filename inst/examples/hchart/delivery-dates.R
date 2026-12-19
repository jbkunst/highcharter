library(highcharter)

# Compare the planned and actual delivery dates for five shipments.
deliveries <- data.frame(
  Planned = as.Date("2025-04-01") + c(0, 3, 7, 10, 14),
  Delivered = as.Date("2025-04-01") + c(0, 5, 6, 13, 14)
)
dates <- range(deliveries$Planned, deliveries$Delivered)
chart <- hchart(
  deliveries,
  "scatter",
  hcaes(x = Planned, y = Delivered),
  name = "Shipments",
  zIndex = 1
) |>
  hc_add_series(
    data.frame(day = dates),
    "line",
    hcaes(x = day, y = day),
    name = "On time",
    dashStyle = "ShortDash",
    marker = list(enabled = FALSE),
    enableMouseTracking = FALSE
  ) |>
  hc_tooltip(format = "Planned: {point.x:%d %b}<br>Delivered: {point.y:%d %b}")

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
