library(highcharter)

volcanoes <- read.csv(system.file(
  "extdata",
  "holocene-volcanoes.csv.gz",
  package = "highcharter",
  mustWork = TRUE
))
plates <- jsonlite::read_json(system.file(
  "extdata",
  "plate-boundaries.geojson.gz",
  package = "highcharter",
  mustWork = TRUE
))

chart <- hcmap(
  "custom/world.topo.json",
  name = "Land",
  showInLegend = FALSE,
  nullColor = "#424242",
  borderWidth = 0.3,
  enableMouseTracking = FALSE
) |>
  hc_chart(backgroundColor = "#161C20") |>
  hc_mapView(
    center = c(-73, -39),
    zoom = 5
  ) |>
  hc_add_series(
    type = "mapline",
    name = "Plate boundaries",
    data = lapply(plates$features, function(f) list(geometry = f$geometry)),
    color = "#d35400",
    lineWidth = 1.2,
    enableMouseTracking = FALSE
  ) |>
  hc_add_series(
    volcanoes,
    "mappoint",
    hcaes(name = name, lon = lon, lat = lat),
    name = "Holocene volcanoes",
    color = "rgba(241,196,15,0.65)",
    marker = list(symbol = "triangle", radius = 3),
    dataLabels = list(enabled = FALSE),
    turboThreshold = 0
  ) |>
  hc_title(
    text = "Volcanoes and plate boundaries",
    style = list(color = "#f0f0f0")
  ) |>
  hc_subtitle(
    text = "1,215 Holocene volcanoes · Smithsonian Global Volcanism Program",
    style = list(color = "#c4c4c4")
  ) |>
  hc_legend(enabled = TRUE, itemStyle = list(color = "#f0f0f0")) |>
  hc_mapNavigation(enabled = TRUE, enableMouseWheelZoom = FALSE) |>
  hc_tooltip(
    headerFormat = "",
    pointFormat = "<b>{point.name}</b> · {point.country}<br>{point.landform}<br>Elevation: {point.elevation:,.0f} m"
  ) |>
  hc_caption(
    text = "Use the minus (−) zoom button to explore the rest of the world.<br>Volcanoes: Smithsonian GVP · Boundaries: Peter Bird (PB2002), via Nordpil.",
    style = list(color = "#c4c4c4")
  )

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
