library(highcharter)

wind <- read.csv(system.file(
  "extdata",
  "catarina-wind.csv",
  package = "highcharter"
))
wind$speed <- sqrt(wind$u^2 + wind$v^2)
wind$bearing <- (atan2(wind$u, wind$v) * 180 / pi + 360) %% 360

# Draw each arrow in local east/north coordinates, then convert to longitude/latitude.
arrows <- lapply(seq_len(nrow(wind)), function(i) {
  cell <- wind[i, ]
  angle <- cell$bearing * pi / 180
  along <- c(-0.24, 0.24, 0.08, 0.24, 0.08)
  across <- c(0, 0, -0.09, 0, 0.09)
  east <- along * sin(angle) + across * cos(angle)
  north <- along * cos(angle) - across * sin(angle)
  coordinates <- Map(
    c,
    cell$lon + east / cos(cell$lat * pi / 180),
    cell$lat + north
  )
  list(
    value = cell$speed,
    bearing = cell$bearing,
    lon = cell$lon,
    lat = cell$lat,
    geometry = list(type = "LineString", coordinates = coordinates)
  )
})

chart <- hcmap(
  "custom/world.topo.json",
  nullColor = "#f0eee8",
  borderColor = "#a8b1af",
  showInLegend = FALSE,
  enableMouseTracking = FALSE
) |>
  hc_chart(plotBackgroundColor = "#eaf3f6") |>
  hc_mapView(
    projection = list(name = "WebMercator"),
    padding = 0,
    fitToGeometry = list(
      type = "MultiPoint",
      coordinates = list(c(-56, -33.5), c(-40.5, -22.75))
    )
  ) |>
  hc_add_series(
    type = "mapline",
    name = "10 m wind",
    data = arrows,
    colorKey = "value",
    lineWidth = 2,
    tooltip = list(
      pointFormat = "{point.lat:.1f}\u00b0, {point.lon:.1f}\u00b0 \u00b7 {point.value:.1f} m/s towards {point.bearing:.0f}\u00b0"
    )
  ) |>
  hc_colorAxis(
    min = 0,
    max = 15,
    tickPositions = c(0, 3, 6, 9, 12, 15),
    stops = color_stops(colors = c("#497991", "#137b78", "#c87b21", "#a63742"))
  ) |>
  hc_legend(
    layout = "horizontal",
    align = "center",
    title = list(text = "Wind speed (m/s)")
  ) |>
  hc_add_series(
    type = "mappoint",
    name = "Coastal cities",
    showInLegend = FALSE,
    color = "#45434a",
    marker = list(radius = 2),
    data = list(
      list(name = "Florian\u00f3polis", lon = -48.55, lat = -27.60),
      list(name = "Porto Alegre", lon = -51.23, lat = -30.03)
    ),
    dataLabels = list(
      enabled = TRUE,
      format = "{point.name}",
      align = "right",
      style = list(fontSize = "10px", fontWeight = "normal")
    )
  ) |>
  hc_caption(
    text = "Wind: Copernicus Climate Change Service (ERA5), sampled at 0.75\u00b0."
  ) |>
  hc_title(text = "Catarina off the coast of Brazil") |>
  hc_subtitle(text = "Surface wind \u00b7 27 March 2004, 18:00 UTC") |>
  hc_size(height = 500)

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
