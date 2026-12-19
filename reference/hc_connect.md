# Connect interactions between charts in an HTML document

Apply this helper to each widget, including widgets rendered in separate
Quarto HTML chunks. Each widget keeps its own data. The first X axis is
used for hover and zoom. Points are matched by their exact numeric X
value (including timestamps). Category axes should have the same
category order. A missing match clears the receiving tooltip and
crosshair.

## Usage

``` r
hc_connect(hc, group, sync = c("hover", "zoom"))
```

## Arguments

- hc:

  A highchart widget.

- group:

  A non-empty group name shared by the charts on the page.

- sync:

  Interactions to share. `"hover"` links tooltips and crosshairs,
  `"zoom"` links X ranges and reset buttons, and `"legend"` links series
  or pie points with the same explicit `id`. Enable an interaction on
  both widgets.

## Value

The highchart widget.

## See also

[Connected
charts](https://jkunst.com/highcharter/articles/connected-charts.html)
for monthly, quarterly and annual views with a shared legend
interaction.

## Examples

``` r
library(highcharter)

# The monthly chart uses the source names as its series IDs.
generation <- highcharter::monthly_generation
sources <- levels(generation$source)
link_legend <- function(chart) {
  chart |>
    hc_colors(c("#286AA3", "#16816F", "#CA720D")) |>
    hc_connect("electricity", sync = "legend")
}
monthly <- highcharts_demo() |> link_legend() |> hc_size(height = 330)

# Sum each group of three months. Keep one column series per source.
generation$quarter <- (generation$month - 1L) %/% 3L + 1L
quarterly <- aggregate(twh ~ source + quarter, generation, sum)
columns <- hchart(
  quarterly,
  "column",
  hcaes(x = quarter - 1L, y = twh, group = source),
  id = sources
) |>
  hc_title(text = "Quarterly generation") |>
  hc_xAxis(categories = paste0("Q", 1:4), title = list(text = NULL)) |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_plotOptions(column = list(stacking = "normal")) |>
  hc_tooltip(
    shared = TRUE,
    table = TRUE,
    valueDecimals = 1,
    valueSuffix = " TWh"
  ) |>
  link_legend() |>
  hc_size(height = 300)

# In a pie, the matching ID belongs to the slice.
annual <- aggregate(twh ~ source, generation, sum)
pie <- hchart(annual, "pie", hcaes(name = source, id = source, y = twh)) |>
  hc_title(text = "Annual share by source") |>
  hc_plotOptions(
    pie = list(
      showInLegend = TRUE,
      dataLabels = list(
        enabled = TRUE,
        distance = -22,
        format = "{point.percentage:.0f}%"
      )
    )
  ) |>
  hc_tooltip(pointFormat = "{point.y:,.1f} TWh ({point.percentage:.1f}%)") |>
  link_legend() |>
  hc_size(height = 300)

# Full-width monthly chart, then two equal columns that wrap on small screens.
panel <- "flex: 1 1 245px; min-width: 0;"
electricity <- htmltools::browsable(htmltools::tagList(
  monthly,
  htmltools::div(
    style = "display: flex; flex-wrap: wrap; gap: 1rem;",
    htmltools::div(style = panel, columns),
    htmltools::div(style = panel, pie)
  )
))

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(electricity)
}
electricity

{"x":{"hc_opts":{"chart":{"reflow":true,"type":"spline","height":330.0},"title":{"text":"A year of hydro, wind and solar"},"yAxis":{"title":{"text":"Generation (TWh)"},"type":"linear","min":0.0},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]},"scatter":{"marker":{"symbol":"circle"}},"spline":{"marker":{"enabled":false}}},"series":[{"name":"Hydro","data":[{"month":1,"source":"Hydro","twh":328.6,"x":0,"y":328.6},{"month":2,"source":"Hydro","twh":323.0,"x":1,"y":323.0},{"month":3,"source":"Hydro","twh":328.6,"x":2,"y":328.6},{"month":4,"source":"Hydro","twh":344.0,"x":3,"y":344.0},{"month":5,"source":"Hydro","twh":365.0,"x":4,"y":365.0},{"month":6,"source":"Hydro","twh":386.0,"x":5,"y":386.0},{"month":7,"source":"Hydro","twh":401.4,"x":6,"y":401.4},{"month":8,"source":"Hydro","twh":407.0,"x":7,"y":407.0},{"month":9,"source":"Hydro","twh":401.4,"x":8,"y":401.4},{"month":10,"source":"Hydro","twh":386.0,"x":9,"y":386.0},{"month":11,"source":"Hydro","twh":365.0,"x":10,"y":365.0},{"month":12,"source":"Hydro","twh":344.0,"x":11,"y":344.0}],"id":"Hydro"},{"name":"Wind","data":[{"month":1,"source":"Wind","twh":273.6,"x":0,"y":273.6},{"month":2,"source":"Wind","twh":280.0,"x":1,"y":280.0},{"month":3,"source":"Wind","twh":273.6,"x":2,"y":273.6},{"month":4,"source":"Wind","twh":256.0,"x":3,"y":256.0},{"month":5,"source":"Wind","twh":232.0,"x":4,"y":232.0},{"month":6,"source":"Wind","twh":208.0,"x":5,"y":208.0},{"month":7,"source":"Wind","twh":190.4,"x":6,"y":190.4},{"month":8,"source":"Wind","twh":184.0,"x":7,"y":184.0},{"month":9,"source":"Wind","twh":190.4,"x":8,"y":190.4},{"month":10,"source":"Wind","twh":208.0,"x":9,"y":208.0},{"month":11,"source":"Wind","twh":232.0,"x":10,"y":232.0},{"month":12,"source":"Wind","twh":256.0,"x":11,"y":256.0}],"id":"Wind"},{"name":"Solar","data":[{"month":1,"source":"Solar","twh":62.0,"x":0,"y":62.0},{"month":2,"source":"Solar","twh":71.8,"x":1,"y":71.8},{"month":3,"source":"Solar","twh":98.5,"x":2,"y":98.5},{"month":4,"source":"Solar","twh":135.0,"x":3,"y":135.0},{"month":5,"source":"Solar","twh":171.5,"x":4,"y":171.5},{"month":6,"source":"Solar","twh":198.2,"x":5,"y":198.2},{"month":7,"source":"Solar","twh":208.0,"x":6,"y":208.0},{"month":8,"source":"Solar","twh":198.2,"x":7,"y":198.2},{"month":9,"source":"Solar","twh":171.5,"x":8,"y":171.5},{"month":10,"source":"Solar","twh":135.0,"x":9,"y":135.0},{"month":11,"source":"Solar","twh":98.5,"x":10,"y":98.5},{"month":12,"source":"Solar","twh":71.8,"x":11,"y":71.8}],"id":"Solar"}],"xAxis":{"type":"linear","title":{},"categories":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]},"subtitle":{"text":"Simulated monthly electricity generation"},"tooltip":{"shared":true,"useHTML":true,"headerFormat":"<small>{point.key}\u003c/small><table>","pointFormat":"<tr><td style=\"color: {series.color}\">{series.name}: \u003c/td><td style=\"text-align: right\"><b>{point.y}\u003c/b>\u003c/td>\u003c/tr>","footerFormat":"\u003c/table>","valueDecimals":1.0,"valueSuffix":" TWh"},"colors":["#286AA3","#16816F","#CA720D"]},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart","connect":{"group":"electricity","sync":["legend"]}},"evals":[],"jsHooks":[]}
  
    
    {"x":{"hc_opts":{"chart":{"reflow":true,"height":300.0},"title":{"text":"Quarterly generation"},"yAxis":{"title":{"text":"Generation (TWh)"},"type":"linear"},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]},"scatter":{"marker":{"symbol":"circle"}},"column":{"stacking":"normal"}},"series":[{"name":"Hydro","data":[{"source":"Hydro","quarter":1,"twh":980.2,"x":0,"y":980.2},{"source":"Hydro","quarter":2,"twh":1095.0,"x":1,"y":1095.0},{"source":"Hydro","quarter":3,"twh":1209.8,"x":2,"y":1209.8},{"source":"Hydro","quarter":4,"twh":1095.0,"x":3,"y":1095.0}],"type":"column","id":"Hydro"},{"name":"Wind","data":[{"source":"Wind","quarter":1,"twh":827.2,"x":0,"y":827.2},{"source":"Wind","quarter":2,"twh":696.0,"x":1,"y":696.0},{"source":"Wind","quarter":3,"twh":564.8,"x":2,"y":564.8},{"source":"Wind","quarter":4,"twh":696.0,"x":3,"y":696.0}],"type":"column","id":"Wind"},{"name":"Solar","data":[{"source":"Solar","quarter":1,"twh":232.3,"x":0,"y":232.3},{"source":"Solar","quarter":2,"twh":504.7,"x":1,"y":504.7},{"source":"Solar","quarter":3,"twh":577.7,"x":2,"y":577.7},{"source":"Solar","quarter":4,"twh":305.3,"x":3,"y":305.3}],"type":"column","id":"Solar"}],"xAxis":{"type":"linear","title":{},"categories":["Q1","Q2","Q3","Q4"]},"tooltip":{"shared":true,"useHTML":true,"headerFormat":"<small>{point.key}\u003c/small><table>","pointFormat":"<tr><td style=\"color: {series.color}\">{series.name}: \u003c/td><td style=\"text-align: right\"><b>{point.y}\u003c/b>\u003c/td>\u003c/tr>","footerFormat":"\u003c/table>","valueDecimals":1.0,"valueSuffix":" TWh"},"colors":["#286AA3","#16816F","#CA720D"]},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart","connect":{"group":"electricity","sync":["legend"]}},"evals":[],"jsHooks":[]}

  
    
    {"x":{"hc_opts":{"chart":{"reflow":true,"height":300.0},"title":{"text":"Annual share by source"},"yAxis":{"title":{"text":"twh"},"type":"linear"},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]},"scatter":{"marker":{"symbol":"circle"}},"pie":{"showInLegend":true,"dataLabels":{"enabled":true,"distance":-22.0,"format":"{point.percentage:.0f}%"}}},"series":[{"group":"group","data":[{"source":"Hydro","twh":4380.0,"y":4380.0,"name":"Hydro","id":"Hydro"},{"source":"Wind","twh":2784.0,"y":2784.0,"name":"Wind","id":"Wind"},{"source":"Solar","twh":1620.0,"y":1620.0,"name":"Solar","id":"Solar"}],"type":"pie"}],"xAxis":{"title":{"text":null}},"tooltip":{"pointFormat":"{point.y:,.1f} TWh ({point.percentage:.1f}%)"},"colors":["#286AA3","#16816F","#CA720D"]},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart","connect":{"group":"electricity","sync":["legend"]}},"evals":[],"jsHooks":[]}
```
