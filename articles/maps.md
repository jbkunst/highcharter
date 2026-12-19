# Maps

## Draw a map and join selected regions

Pass a two-letter country code to
[`hcmap()`](https://jkunst.com/highcharter/reference/hcmap.md) to draw
its installed boundaries. Use
[`hc_maps()`](https://jkunst.com/highcharter/reference/hc_maps.md) to
list the available countries and regional maps.

``` r

hcmap("jp", nullColor = "rgba(106,120,124,0.16)", showInLegend = FALSE) |>
  hc_title(text = "Prefectures of Japan")
```

Keep the full map and supply a table for just the prefectures you want
to highlight. Here `joinBy` matches the map’s `name` property to the
table’s `prefecture` column. Hover over a highlighted prefecture to see
its mountain road.

``` r

# fmt: skip
roads <- tibble::tribble(
  ~prefecture, ~road,
  "Gunma",     "Mount Haruna",
  "Tochigi",   "Irohazaka",
  "Saitama",   "Shomaru Pass",
  "Ibaraki",   "Tsukuba Fruits Line",
  "Kanagawa",  "Hakone Turnpike"
) |> mutate(selected = 1)

hcmap(
  "jp",
  data = roads,
  value = "selected",
  joinBy = c("name", "prefecture"),
  nullColor = "rgba(106,120,124,0.16)",
  borderColor = "#879392",
  borderWidth = 0.5
) |>
  hc_colorAxis(
    visible = FALSE,
    dataClasses = list(list(from = 1, to = 1, color = "rgba(177,85,45,0.65)"))
  ) |>
  hc_title(text = "Mountain roads in Japan") |>
  hc_mapNavigation(enabled = TRUE, enableMouseWheelZoom = FALSE) |>
  hc_tooltip(
    headerFormat = "",
    pointFormat = "<b>{point.name}</b><br>{point.road}"
  )
```

To discover the join keys on another map, inspect its properties with
[`get_data_from_map()`](https://jkunst.com/highcharter/reference/get_data_from_map.md).
Collection paths such as `"countries/jp/jp-all"` also work. Use
[`download_map_data()`](https://jkunst.com/highcharter/reference/download_map_data.md)
to save other [collection
boundaries](https://code.highcharts.com/mapdata/) for offline use.

## Drill through geographic levels

Click **South America**, then any of its 12 countries to explore its
administrative divisions. For example, Chile opens its 16 regions. Use
the breadcrumbs to return one level or jump back to the continents.

Each clickable point has a `drilldown` ID matching a child series. All
three levels use geographic coordinates and the same projection. With
`mapZooming = TRUE`, the view zooms toward the selection as the series
changes. The geometry is bundled with this article, so a click works
offline.

``` r

atlas <- jsonlite::read_json("data/drilldown-south-america.json.gz")
atlas$cl <- readRDS(system.file("maps/cl.rds", package = "highcharter"))
codes <- setdiff(names(atlas), c("continents", "south_america"))
countries <- data.frame(code = codes, value = 1, drilldown = codes)

divisions <- lapply(codes, function(code) {
  list(
    id = code,
    name = atlas[[code]]$title,
    type = "map",
    mapData = atlas[[code]],
    colorAxis = FALSE,
    nullColor = "rgba(57,131,113,0.35)",
    nullInteraction = TRUE
  )
})
```

``` r

continents <- data.frame(code = "sa", value = 1, drilldown = "countries")
south_america <- list(
  id = "countries",
  name = "South America",
  type = "map",
  mapData = atlas$south_america,
  data = list_parse(countries),
  joinBy = c("hc-key", "code")
)

hcmap(
  atlas$continents,
  data = continents,
  value = "value",
  joinBy = c("hc-key", "code"),
  name = "Continents"
) |>
  hc_mapView(projection = list(name = "EqualEarth")) |>
  hc_plotOptions(map = list(nullColor = "rgba(106,120,124,0.16)")) |>
  hc_colorAxis(
    visible = FALSE,
    dataClasses = list(list(from = 1, to = 1, color = "rgba(24,124,101,0.62)"))
  ) |>
  hc_drilldown(
    mapZooming = TRUE,
    animation = list(duration = 650),
    series = c(list(south_america), divisions)
  ) |>
  hc_title(text = "Explore administrative divisions") |>
  hc_tooltip(
    headerFormat = "",
    pointFormat = "{point.name}",
    nullFormat = "{point.name}"
  )
```

## Map a continuous value on a globe

An orthographic projection shows one hemisphere at a time. Drag the
globe to rotate it. Filter the 2024 World Bank data to reported incomes,
then join them to the full map. Countries without a reported value stay
gray. Hover over Cuba to see “No data” or Brazil to see its income in
current US dollars per person. The fill uses a logarithmic scale. The
graticule marks parallels and meridians. The ocean circle uses the
radius of the orthographic projection and shares the graticule’s
transform during rotation and zoom.

``` r

hcmap(
  "custom/world.topo.json",
  data = filter(
    highcharter::world_income,
    year == 2024,
    !is.na(gni_per_capita)
  ),
  value = "gni_per_capita",
  joinBy = c("iso-a3", "iso3"),
  name = "GNI per capita",
  nullColor = "rgba(106,120,124,0.22)",
  nullInteraction = TRUE,
  borderWidth = 0.3,
  zIndex = 1
) |>
  hc_add_series(
    id = "graticule",
    data = geojsonio::geojson_list(sf::st_graticule()),
    type = "mapline",
    color = "rgba(86,121,130,0.35)",
    colorAxis = FALSE,
    lineWidth = 0.6,
    enableMouseTracking = FALSE,
    showInLegend = FALSE
  ) |>
  hc_chart(
    events = list(
      render = JS(
        "function () {
    const group = this.get('graticule').transformGroups[0];
    if (!group.ocean) {
      const radius = this.mapView.projection.def.bounds.x2;
      group.ocean = this.renderer.circle(0, 0, radius)
        .attr({ fill: '#e4f3fa', zIndex: -1, 'pointer-events': 'none' }).add(group);
    }
  }"
      )
    )
  ) |>
  hc_mapView(projection = list(name = "Orthographic", rotation = c(60, 15))) |>
  hc_colorAxis(
    type = "logarithmic",
    stops = color_stops(colors = c("#3B245F", "#AF4664", "#F29145", "#FFEA99"))
  ) |>
  hc_title(text = "Gross national income per capita, 2024") |>
  hc_mapNavigation(enabled = TRUE, enableMouseWheelZoom = FALSE) |>
  hc_tooltip(
    valuePrefix = "$",
    valueDecimals = 0,
    nullFormat = "{point.name}: No data"
  )
```

## Color regions by category

Use `dataClasses` to give discrete groups their own colors and legend
entries. These European countries are grouped by standard time. Summer
time is excluded.

``` r

zones <- data.frame(
  # fmt: skip
  country = c("PT", "IE", "GB", "IS", "FR", "DE", "ES", "IT", "NO", "SE",
              "PL", "AT", "CH", "FI", "EE", "LV", "LT", "GR", "RO", "BG"),
  value = c(rep(0, 4), rep(1, 9), rep(2, 7))
)
hcmap(
  "custom/europe",
  data = zones,
  value = "value",
  joinBy = c("iso-a2", "country"),
  name = "Standard time",
  nullColor = "rgba(106,120,124,0.16)"
) |>
  hc_colorAxis(
    dataClasses = list(
      list(from = 0, to = 0, name = "UTC", color = "rgba(110,79,140,0.72)"),
      list(from = 1, to = 1, name = "UTC + 1", color = "rgba(46,135,116,0.72)"),
      list(from = 2, to = 2, name = "UTC + 2", color = "rgba(192,115,43,0.72)")
    )
  ) |>
  hc_title(text = "Standard time in Europe")
```

## Pies on a map

Germany and Czechia both succeeded in half their trials. Czechia ran 40
trials to Germany’s 20, so its pie has twice the area. Hover over a
slice to see the country’s total and the count and percentage for that
outcome.

Match each row to a country with `joinBy = c("iso-a2", "id")` and pass
the same code to `onPoint` so the pie follows its country when you zoom.
Scale the diameter (`size`) by the square root of the total trial count,
as in the [scatterpie
example](https://jkunst.com/highcharter/articles/chart-types.html#scatterpie).

``` r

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
```

## South Atlantic wind field

On 27 March 2004, Hurricane Catarina approached southern Brazil. This
snapshot shows ERA5 wind at 10 m at 18:00 UTC. Each arrow points
downwind and its color gives the speed. Sampling the 0.25° reanalysis
every 0.75° keeps the circulation legible at this scale. Hover over an
arrow for its speed and bearing. [Copernicus
ERA5](https://doi.org/10.24381/cds.adbb2d47) · [NASA satellite image of
Catarina](https://science.nasa.gov/earth/earth-observatory/rare-south-atlantic-tropical-cyclone-12939/).

`hc_chart(plotBackgroundColor = "#eaf3f6")` gives the ocean its pale
blue background. Land polygons cover that color onshore. The title and
legend sit outside the plot area and keep the chart background.

The land is a `map` layer and coastal cities are `mappoint` locations.
The wind arrows are GeoJSON `LineString` geometries drawn with
`mapline`. Arrow length is fixed for legibility; `colorKey = "value"`
connects wind speed to the color axis. The arrow geometry includes both
the shaft and the head.

``` r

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
```

## Overlay geometry on web tiles

Put a `tiledwebmap` series first, then add the Laguna Seca circuit. The
satellite imagery loads online as you pan or zoom. The track surface,
pit lane and corner apexes come from one local GeoJSON file. The
translucent surface lets you see the pavement under the overlay.

``` r

path <- system.file("extdata", "laguna-seca.geojson", package = "highcharter")
circuit <- geojsonio::geojson_list(geojsonio::as.json(path))

highchart(type = "map") |>
  hc_add_series(
    type = "tiledwebmap",
    provider = list(type = "Esri", theme = "WorldImagery"),
    showInLegend = FALSE
  ) |>
  hc_add_series(
    data = circuit,
    name = c("Track surface", "Pit lane", "Apexes")
  ) |>
  hc_mapView(projection = list(name = "WebMercator"), padding = "6%") |>
  hc_plotOptions(
    map = list(color = "rgba(92,213,211,0.32)", borderColor = "#87DED7"),
    mapline = list(color = "#FFD166", lineWidth = 3),
    mappoint = list(
      color = "#FF905E",
      marker = list(symbol = "circle", radius = 4)
    ),
    series = list(dataLabels = list(enabled = FALSE))
  ) |>
  hc_title(text = "Laguna Seca") |>
  hc_mapNavigation(enabled = TRUE, enableMouseWheelZoom = FALSE) |>
  hc_tooltip(headerFormat = "", pointFormat = "<b>{point.name}</b>") |>
  hc_legend(enabled = TRUE) |>
  hc_credits(enabled = TRUE) |>
  hc_caption(
    text = "Circuit: Track Atlas · <a href='https://www.openstreetmap.org/copyright'>© OpenStreetMap contributors (ODbL)</a>"
  )
```

Toggle **Track surface** to compare the outline with the imagery. [Track
Atlas circuit
data](https://github.com/tobi/track-atlas/blob/8c12ac414ea74ffe4a3ef74b294a2eafab7ee60d/tracks/laguna-seca/raw/layers/gp.surface.geojson).

## Bring your own GeoJSON or TopoJSON

### Join a table to a TopoJSON file

Read your boundary file with
[`jsonlite::read_json()`](https://rdrr.io/pkg/jsonlite/man/read_json.html)
to preserve nested coordinates. Inspect its properties to choose a join
key. Here the boundary file stores district codes as text, including the
leading zeros.

``` r

path <- system.file("extdata", "districts.topo.json", package = "highcharter")
districts <- jsonlite::read_json(path)
get_data_from_map(districts) |> select(name, code)
```

    ## # A tibble: 2 × 2
    ##   name  code 
    ##   <chr> <chr>
    ## 1 West  01   
    ## 2 East  02

``` r

visits <- data.frame(district_id = c("01", "02"), visits = c(18, 42))
hcmap(
  districts,
  data = visits,
  value = "visits",
  joinBy = c("code", "district_id")
) |>
  hc_colorAxis(
    minColor = "rgba(44,130,113,0.20)",
    maxColor = "rgba(44,130,113,0.85)"
  ) |>
  hc_title(text = "Visits by district") |>
  hc_tooltip(pointFormat = "{point.name}: {point.value} visits")
```

### Layer mixed GeoJSON over a basemap

Manchester Airport is a single GeoJSON FeatureCollection. Its 26
polygons outline terminals and aprons, 254 lines trace runways and
taxiways, and 136 points mark gates and other airfield features. Pass
the collection to
[`hchart()`](https://jkunst.com/highcharter/reference/hchart.md) to draw
the three layers. Hover over a gate to see its reference, such as **Gate
21**.

``` r

path <- system.file(
  "extdata",
  "manchester-airport.geojson",
  package = "highcharter"
)
airport <- geojsonio::geojson_list(geojsonio::as.json(path))
```

``` r

hchart(airport, name = c("Areas", "Lines", "Points")) |>
  hc_tooltip(headerFormat = "", pointFormat = "<b>{point.name}</b>") |>
  hc_mapNavigation(enabled = TRUE, enableMouseWheelZoom = FALSE)
```

The map shows the three geometry layers over a local MapLibre basemap.
Toggle a layer in the legend or use the zoom buttons to explore. The
GeoJSON preserves named features and labels the others with their
airfield category and reference where available. [Airport data from
POSCON
UK](https://github.com/POSCON-United-Kingdom/UK-Radar-Data/blob/6a020b03fbfeffe9f7eb53e4b4559de48134e351/AirfieldGeoJson/EGCC.geojson)
· [Basemap example
code](https://github.com/jbkunst/highcharter/blob/main/vignettes/_manchester.Rmd).
