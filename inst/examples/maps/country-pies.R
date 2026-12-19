library(highcharter)

# Illustrative counts from highcharter issue #814.
outcomes <- data.frame(
  id = c("PL", "NO", "DE", "BY", "FR", "CZ", "SE"),
  country = c(
    "Poland",
    "Norway",
    "Germany",
    "Belarus",
    "France",
    "Czechia",
    "Sweden"
  ),
  successes = c(15, 20, 10, 10, 1, 20, 20),
  failures = c(3, 2, 10, 15, 2, 20, 8)
)
outcomes$trials <- outcomes$successes + outcomes$failures

chart <- hcmap(
  "custom/world.topo.json",
  data = outcomes,
  joinBy = c("iso-a2", "id"),
  color = "#d0dcd5",
  nullColor = "#e6e9e6",
  borderColor = "#bac4c0",
  enableMouseTracking = FALSE
) |>
  hc_title(text = "Trial outcomes by country") |>
  hc_subtitle(
    text = "Pie area shows the number of trials. Teal is success and gold is failure."
  ) |>
  hc_caption(text = "Illustrative trial counts.") |>
  hc_mapView(
    projection = list(name = "WebMercator"),
    fitToGeometry = list(
      type = "MultiPoint",
      coordinates = list(c(-3, 45), c(33, 64))
    )
  ) |>
  hc_mapNavigation(enabled = TRUE, enableMouseWheelZoom = FALSE) |>
  hc_colorAxis(visible = FALSE) |>
  hc_plotOptions(
    pie = list(
      borderRadius = 0,
      colorAxis = FALSE,
      colors = c("#117a75", "#e7b45b"),
      dataLabels = list(enabled = FALSE)
    )
  ) |>
  hc_legend(enabled = FALSE) |>
  hc_tooltip(
    headerFormat = "<b>{series.name}</b><br/>Trials: {point.total}<br/>",
    pointFormat = "{point.name}: <b>{point.y} ({point.percentage:.0f}%)</b>"
  ) |>
  hc_size(height = 480)

for (i in seq_len(nrow(outcomes))) {
  row <- outcomes[i, ]
  chart <- hc_add_series(
    chart,
    type = "pie",
    name = row$country,
    onPoint = list(id = row$id),
    size = 42 * sqrt(row$trials / max(outcomes$trials)),
    data = list(
      list(name = "Successes", y = row$successes),
      list(name = "Failures", y = row$failures)
    )
  )
}

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
