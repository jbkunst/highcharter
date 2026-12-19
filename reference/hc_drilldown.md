# Drilldown options for highcharter objects

Options for drill down, the concept of inspecting increasingly high
resolution data through clicking on chart items like columns or pie
slices.

## Usage

``` r
hc_drilldown(hc, ...)
```

## Arguments

- hc:

  A `highchart` `htmlwidget` object.

- ...:

  Options defined in <https://api.highcharts.com/highcharts/drilldown>.

## Examples

``` r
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

{"x":{"hc_opts":{"chart":{"reflow":true},"title":{"text":"Quarterly electricity generation"},"yAxis":{"title":{"text":"Generation (TWh)"},"type":"linear"},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]},"scatter":{"marker":{"symbol":"circle"}}},"series":[{"group":"group","data":[{"quarter":"Q1","twh":2039.7,"y":2039.7,"name":"Q1","drilldown":"Q1"},{"quarter":"Q2","twh":2295.7,"y":2295.7,"name":"Q2","drilldown":"Q2"},{"quarter":"Q3","twh":2352.3,"y":2352.3,"name":"Q3","drilldown":"Q3"},{"quarter":"Q4","twh":2096.3,"y":2096.3,"name":"Q4","drilldown":"Q4"}],"type":"column","name":"Generation","colorByPoint":true}],"xAxis":{"title":{},"type":"category"},"subtitle":{"text":"Hydro, wind and solar combined. Select a quarter to see its months."},"tooltip":{"valueDecimals":1.0,"valueSuffix":" TWh"},"legend":{"enabled":false},"drilldown":{"series":[{"id":"Q1","name":"Q1","type":"column","data":[{"name":"Jan","y":664.2},{"name":"Feb","y":674.8},{"name":"Mar","y":700.7}]},{"id":"Q2","name":"Q2","type":"column","data":[{"name":"Apr","y":735.0},{"name":"May","y":768.5},{"name":"Jun","y":792.2}]},{"id":"Q3","name":"Q3","type":"column","data":[{"name":"Jul","y":799.8},{"name":"Aug","y":789.2},{"name":"Sep","y":763.3}]},{"id":"Q4","name":"Q4","type":"column","data":[{"name":"Oct","y":729.0},{"name":"Nov","y":695.5},{"name":"Dec","y":671.8}]}],"breadcrumbs":{"showFullPath":false,"format":"Back to quarters"}}},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart"},"evals":[],"jsHooks":[]}
```
