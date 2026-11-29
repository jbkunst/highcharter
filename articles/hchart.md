# hchart Function

[`hchart()`](https://jkunst.com/highcharter/reference/hchart.md) chooses
a chart based on the class of its input. Find your object type below,
then use the `hc_*` functions to customize the resulting chart.

## Data objects

### Data frames

For a data frame, choose the chart type with `type` and map columns to
`x` and `y` with
[`hcaes()`](https://jkunst.com/highcharter/reference/hcaes.md). In the
scatter plot below, `group = species` creates a separate series for each
penguin species.

``` r

library(highcharter)
library(dplyr)

hchart(
  palmerpenguins::penguins,
  "scatter",
  hcaes(x = body_mass_g, y = flipper_length_mm, group = species)
)
```

``` r

penguins2 <- palmerpenguins::penguins |>
  count(species, island)

hchart(penguins2, "column", hcaes(x = island, y = n, group = species))
```

Check automatically if the x column is date class:

``` r

economics_long2 <- ggplot2::economics_long |>
  filter(variable %in% c("pop", "uempmed", "unemploy"))

hchart(economics_long2, "line", hcaes(x = date, y = value01, group = variable))
```

### Numeric & histograms

``` r

set.seed(123)
x <- rgamma(1000, shape = 2)
hchart(x)
```

### Densities

``` r

hchart(density(x), type = "area", color = "#B71C1C", name = "Gamma sample")
```

### Empirical cumulative distributions

The height at each x-value is the fraction of the sample at or below it.
For example, 626 of the 1,000 observations are at or below 2.

``` r

hchart(ecdf(x), name = "Gamma sample")
```

### Precomputed histograms

Pass a histogram object when you want R to choose the breaks before
charting. The bin boundaries and counts are preserved.

``` r

hchart(hist(x, breaks = 30, plot = FALSE), name = "Gamma sample")
```

### Character & factor

``` r

hchart(ggplot2::diamonds$cut, type = "column")
```

### Frequency tables

Each cell shows how many cars have that combination of cylinders and
gears. Zero counts remain visible in the heatmap. For a one-way table,
see [Category
order](https://jkunst.com/highcharter/articles/highcharts-api.html#category-order).

``` r

hchart(table(Cylinders = mtcars$cyl, Gears = mtcars$gear))
```

### Matrix

The `volcano` matrix has 87 rows and 61 columns. Both views use the same
distance for one step across a column or down a row.

``` r

volcano_layout <- function(chart) {
  chart |>
    hc_chart(margin = c(0, 96, 0, 0)) |>
    hc_legend(layout = "vertical", align = "right", verticalAlign = "middle")
}
```

``` r

# fmt: skip
volcano_colors <- c("#000004", "#56106E", "#BB3754", "#F98C0A", "#FCFFA4")

hchart(volcano) |>
  volcano_layout() |>
  hc_colorAxis(stops = color_stops(colors = volcano_colors))
```

The elevations in `volcano` are whole metres. Place contour lines half a
metre above each multiple of ten so that flat areas keep their band
color. Blue, yellow and coral mark increasing elevation, as in the
[Highcharts contour
demo](https://www.highcharts.com/docs/chart-and-series-types/contour).
This view requires WebGPU in the browser.

``` r

hchart(
  volcano,
  type = "contour",
  contourInterval = 10,
  contourOffset = 0.5,
  lineColor = "#888888"
) |>
  volcano_layout() |>
  hc_colorAxis(
    min = min(volcano),
    max = max(volcano),
    startOnTick = FALSE,
    endOnTick = FALSE,
    stops = color_stops(3, c("#447CFF", "#F5FF66", "#FF5E4F")),
    labels = list(format = "{value} m")
  )
```

### Distance matrix

``` r

hchart(dist(mtcars[1:20, ]))
```

### Correlation matrix

``` r

hchart(cor(mtcars))
```

### Principal components

Each point represents one state. Axis titles give the share of variance
explained by each component. Hover over a point to see the state’s name.

Use `loadings = TRUE` to show how the variables relate to the chosen
components. Use `scale = 0` for the raw observation scores.

``` r

fit <- prcomp(USArrests, scale. = TRUE)
hchart(fit, choices = c(1, 3), loadings = TRUE)
```

### GeoJSON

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

The [Maps
vignette](https://jkunst.com/highcharter/articles/maps.html#laguna-seca)
shows how to style these geometry types separately on a racing circuit.

## Time series

``` r

hchart(LakeHuron, name = "Level") |>
  hc_title(text = "Level of Lake Huron 1875–1972")
```

### Multivariate time series

``` r

hchart(cbind(mdeaths, fdeaths))
```

### Seasonal decomposition

The four panels share a time axis and show the observed series,
seasonality, trend and remainder. Gaps at the ends of the trend are part
of the fitted decomposition.

``` r

hchart(stats::decompose(AirPassengers, type = "multiplicative"))
```

### Seasonal decomposition of time series by loess

``` r

hchart(stl(log(AirPassengers), "per"))
```

### Seasonal adjustment with X-13

With the optional `seasonal` package installed, compare monthly male
deaths from lung diseases in the UK (`mdeaths`) with the X-13-adjusted
series on the same scale. Labels mark automatically detected outliers at
the adjusted value: AO for an additive outlier and LS for a level shift.

``` r

hchart(seasonal::seas(mdeaths))
```

### Causal impact

A simulated campaign lifts daily sales by 10 units from day 71 onward.
An unaffected control series helps estimate what sales would have been
without the campaign. The top panel compares observed sales with that
counterfactual. The next two show the estimated daily lift and its
running total. Shaded bands show the posterior intervals.

``` r

set.seed(274)
dates <- as.Date("2025-01-01") + 0:99
control <- 50 + cumsum(rnorm(100))
sales <- 2 * control + rnorm(100, sd = 2) + 10 * (dates >= dates[71])
impact <- CausalImpact::CausalImpact(
  zoo::zoo(cbind(sales, control), dates),
  pre.period = dates[c(1, 70)],
  post.period = dates[c(71, 100)]
)
hchart(impact)
```

### Forecast package

The legend distinguishes the observed series from the forecast.
Prediction intervals are linked to the forecast series. Supply `name` to
label the subject; the chart adds the observed/forecast suffixes.

``` r

fit <- forecast::ets(USAccDeaths)
hchart(forecast::forecast(fit, h = 48, level = 95))
```

### Exponential-smoothing components

An `ets` model shows its observed values and fitted level, slope or
seasonal states in aligned panels. To show future values instead, pass
the model to `forecast()` and chart the resulting forecast object.

``` r

hchart(forecast::ets(AirPassengers))
```

### Autocovariance & autocorrelation

``` r

changes <- diff(AirPassengers)
hchart(acf(changes, plot = FALSE))
```

``` r

hchart(pacf(changes, plot = FALSE))
```

With two monthly series, the diagonal panels show each series’
autocorrelation. The other two panels show their cross-correlation at
positive and negative lags. The horizontal axes use years, the time unit
of these monthly series.

``` r

hchart(acf(cbind(mdeaths, fdeaths), lag.max = 12, plot = FALSE))
```

### Stock prices

An `xts` series with open, high, low and close prices produces a Stock
candlestick chart.

``` r

data(sample_matrix, package = "xts")
hchart(xts::as.xts(sample_matrix))
```

## Fitted models

### Random forests

Can a car’s length, height and curb weight distinguish two-door models
from four-door models? Hover at a tree count to compare the overall
out-of-bag error with the error for each class.

``` r

data("imports85", package = "randomForest")
set.seed(42)
forest <- randomForest::randomForest(
  numOfDoors ~ length + height + curbWeight,
  data = imports85,
  na.action = na.omit,
  ntree = 150
)
hchart(forest)
```

### Cross-validated regularization

Each point shows mean cross-validated prediction error. Its whiskers
extend one standard error in either direction. The two vertical lines
identify the best-scoring lambda and the more regularized
one-standard-error choice. Move the horizontal crosshair to an interval
endpoint to see which other intervals reach that value.

``` r

x <- as.matrix(mtcars[c("disp", "hp", "wt", "qsec")])
set.seed(42)
folds <- sample(rep_len(1:5, nrow(x)))
cv <- glmnet::cv.glmnet(x, mtcars$mpg, foldid = folds)
hchart(cv)
```

### Survival package

Survival models can be charted.

``` r

library(survival)

fit <- survfit(Surv(time, status) ~ sex, data = survival::cancer)

hchart(fit, ranges = TRUE)
```

## Decision trees

Node area shows how many training observations reach each split or leaf.
For classification, select a donut or a bar to see the class
proportions. For regression, the node color follows the mean response.
Hover over a node for its summary, or click a split to fold the subtree.

``` r

fit <- partykit::ctree(Species ~ Petal.Length + Petal.Width, data = iris)
hchart(fit, node_shape = "bar") |>
  hc_colors(c("#087B71", "#AD591D", "#7655A0"))
```

### Boosted trees

Select a tree by its one-based index. Hover over a split for its gain
and the direction taken by missing values, or over a leaf for its margin
contribution. Marker size follows cover.

``` r

x <- as.matrix(iris[c("Sepal.Length", "Sepal.Width", "Petal.Length")])
d <- xgboost::xgb.DMatrix(x, label = iris$Petal.Width)
fit <- xgboost::xgb.train(
  list(objective = "reg:squarederror", max_depth = 2L, nthread = 1L),
  d,
  nrounds = 3L,
  verbose = 0
)
hchart(fit, tree = 2)
```

## Dendrograms and phylogenies

The cluster-tree comparison and phylogeny use the same nine bird
families from **ape**.

### Cluster dendrograms

The tree is ultrametric, so all tips are the same distance from the
root. In its dendrogram, the height of each join gives the distance
between tips on opposite branches of that join. Hover over a join to see
how many families it contains. Both `hchart(fit)` and
`hchart(as.dendrogram(fit))` use this layout. The left panel preserves
merge heights. The right uses `hchart(fit, type = "treegraph")` for
Highcharts’ native layout by tree depth; its spacing does not represent
merge heights. Change branches cycles the left panel through
rectangular, curved and triangular links.

``` r

# Compare merge heights and native treegraph layouts.
# From the checkout, first run pkgload::load_all(".").
library(highcharter)
hc_set_theme("hcrt")

# The same nine bird families as the hchart article.
data("bird.families", package = "ape")
birds <- ape::keep.tip(
  bird.families,
  c(
    "Rheidae",
    "Casuariidae",
    "Struthionidae",
    "Phasianidae",
    "Numididae",
    "Odontophoridae",
    "Anhimidae",
    "Dendrocygnidae",
    "Anatidae"
  )
)
fit <- as.hclust(birds)
heights <- hchart(fit, dataLabels = list(rotation = -45, y = 35)) |>
  hc_title(text = "Dendrogram: merge heights") |>
  hc_chart(marginBottom = 100)
tree <- hchart(fit, type = "treegraph") |>
  hc_title(text = "Dendrogram: native treegraph") |>
  hc_subtitle(text = "Spacing represents tree depth, not merge height")

dendrogram_comparison <- htmltools::browsable(htmltools::tagList(
  htmltools::tags$meta(
    name = "viewport",
    content = "width=device-width, initial-scale=1"
  ),
  htmltools::tags$style(
    ".layout-comparison { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 1rem; }
     .layout-comparison > div { min-width: 0; }
     @media (max-width: 800px) { .layout-comparison { grid-template-columns: 1fr; } }"
  ),
  htmltools::tags$section(
    htmltools::tags$button(
      "Change branches",
      type = "button",
      class = "btn btn-outline-primary btn-sm",
      onclick = "
        const panel = this.closest('section');
        const chart = Highcharts.charts.find(c => c && panel.contains(c.renderTo));
        const series = chart.series[0], styles = ['orthogonal', 'curved', 'straight'];
        const next = (styles.indexOf(series.options.link.type) + 1) % styles.length;
        series.update({ link: { type: styles[next] } });
      "
    ),
    htmltools::div(class = "layout-comparison", heights, tree)
  )
))

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(dendrogram_comparison)
}
dendrogram_comparison
```

Change branches

### Phylogenies

In the fan layout, radial distance measures branch length from the root.
With no lengths, each edge counts as one step. Use
`layout = "rectangular"` for a side-by-side reading of tip labels.

``` r

hchart(birds)
```

## Networks

Compare the same 77 characters and 254 co-appearance links from Les
Misérables, compiled by Donald Knuth for the [Stanford
GraphBase](https://www-cs.stanford.edu/~knuth/sgb.html). The left chart
uses `hchart(characters, layout = layout_with_kk)` to calculate fixed
positions in igraph. The right uses `type = "networkgraph"` with a live
Highcharts simulation: drag a character to explore its connections.
Colors identify detected communities, point size reflects the number of
connections, and link width reflects co-appearance counts.

``` r

# Compare igraph and native networkgraph layouts.
# From the checkout, first run pkgload::load_all(".").
library(highcharter)
library(igraph)

hc_set_theme("hcrt")

# Les Miserables: 77 characters and 254 weighted co-appearance links.
# Knuth's Stanford GraphBase data; provenance in extdata/README.md.
links <- read.csv(system.file(
  "extdata",
  "les-miserables.csv",
  package = "highcharter",
  mustWork = TRUE
))
characters <- graph_from_data_frame(links, directed = FALSE)
communities <- membership(cluster_walktrap(characters))
V(characters)$degree <- degree(characters)
V(characters)$community <- as.integer(communities)
V(characters)$color <- colorize(communities)
V(characters)$size <- 3 + sqrt(degree(characters)) * 1.4
E(characters)$width <- sqrt(E(characters)$weight) / 2
E(characters)$color <- "rgba(71,71,92,0.25)"

# Label well-connected characters; every character has a hover tooltip.
fixed <- hchart(
  characters,
  layout = layout_with_kk,
  dataLabels = list(
    enabled = TRUE,
    inside = FALSE,
    format = "{point.name}",
    y = -10,
    filter = list(property = "degree", operator = ">", value = 15),
    style = list(textOutline = "2px contrast")
  )
) |>
  hc_title(text = "Les Miserables: igraph") |>
  hc_subtitle(text = "Fixed positions calculated in R") |>
  hc_legend(enabled = FALSE)

native <- hchart(
  characters,
  type = "networkgraph",
  layoutAlgorithm = list(
    enableSimulation = TRUE,
    integration = "verlet",
    linkLength = 40,
    maxIterations = 200
  ),
  tooltip = list(
    nodeFormat = "<b>{point.name}</b><br>Connections: {point.custom.degree}",
    linkFormat = "{point.fromNode.name} - {point.toNode.name}<br>Co-appearances: {point.weight}"
  ),
  dataLabels = list(
    filter = list(property = "degree", operator = ">", value = 15)
  )
) |>
  hc_title(text = "Les Miserables: networkgraph") |>
  hc_subtitle(text = "Drag a character to explore the network")

network_comparison <- htmltools::browsable(htmltools::tagList(
  htmltools::tags$meta(
    name = "viewport",
    content = "width=device-width, initial-scale=1"
  ),
  htmltools::tags$style(
    ".layout-comparison { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 1rem; }
     .layout-comparison > div { min-width: 0; }
     @media (max-width: 800px) { .layout-comparison { grid-template-columns: 1fr; } }"
  ),
  htmltools::div(class = "layout-comparison", fixed, native)
))

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(network_comparison)
}
network_comparison
```

This is the same installed `examples/hchart/networks.R` recipe used for
local review. The separate `examples/hchart/dendrograms.R` script
compares the cluster-tree layouts using the bird families above.
