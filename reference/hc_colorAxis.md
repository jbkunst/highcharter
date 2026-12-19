# colorAxis options for highcharter objects

A color axis for series. Visually, the color axis will appear as a
gradient or as separate items inside the legend, depending on whether
the axis is scalar or based on data classes.

## Usage

``` r
hc_colorAxis(hc, ...)
```

## Arguments

- hc:

  A `highchart` `htmlwidget` object.

- ...:

  Options defined in <https://api.highcharts.com/highcharts/colorAxis>.

## Details

For supported color formats, see the docs article about colors.

A scalar color axis is represented by a gradient. The colors either
range between the minColor and the maxColor, or for more fine grained
control the colors can be defined in stops. Often times, the color axis
needs to be adjusted to get the right color spread for the data. In
addition to stops, consider using a logarithmic axis type, or setting
min and max to avoid the colors being determined by outliers.

When dataClasses are used, the ranges are subdivided into separate
classes like categories based on their values. This can be used for
ranges between two values, but also for a true category. However, when
your data is categorized, it may be as convenient to add each category
to a separate series.

Color axis does not work with: `sankey`, `sunburst`, `dependencywheel`,
`networkgraph`, `venn`, `gauge` and `solidgauge` series types.

Since v7.2.0 `colorAxis` can also be an array of options objects.

See the Axis object for programmatic access to the axis.

## Examples

``` r
# Shade each source-month cell by its generation in TWh.
generation <- xtabs(twh ~ source + month, highcharter::monthly_generation)
colnames(generation) <- month.abb

hchart(generation) |>
  hc_title(text = "Monthly generation by source") |>
  hc_colorAxis(
    min = 0,
    stops = color_stops(5),
    labels = list(format = "{value} TWh")
  ) |>
  hc_tooltip(pointFormat = "{point.name}: {point.value:.1f} TWh")

{"x":{"hc_opts":{"chart":{"reflow":true},"title":{"text":"Monthly generation by source"},"yAxis":{"title":{"text":"source"},"categories":["Hydro","Wind","Solar"],"reversed":true},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0,"showInLegend":false,"dataLabels":{"enabled":false}},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]}},"series":[{"data":[{"x":0,"y":0,"value":328.6,"name":"Jan ~ Hydro"},{"x":0,"y":1,"value":273.6,"name":"Jan ~ Wind"},{"x":0,"y":2,"value":62.0,"name":"Jan ~ Solar"},{"x":1,"y":0,"value":323.0,"name":"Feb ~ Hydro"},{"x":1,"y":1,"value":280.0,"name":"Feb ~ Wind"},{"x":1,"y":2,"value":71.8,"name":"Feb ~ Solar"},{"x":2,"y":0,"value":328.6,"name":"Mar ~ Hydro"},{"x":2,"y":1,"value":273.6,"name":"Mar ~ Wind"},{"x":2,"y":2,"value":98.5,"name":"Mar ~ Solar"},{"x":3,"y":0,"value":344.0,"name":"Apr ~ Hydro"},{"x":3,"y":1,"value":256.0,"name":"Apr ~ Wind"},{"x":3,"y":2,"value":135.0,"name":"Apr ~ Solar"},{"x":4,"y":0,"value":365.0,"name":"May ~ Hydro"},{"x":4,"y":1,"value":232.0,"name":"May ~ Wind"},{"x":4,"y":2,"value":171.5,"name":"May ~ Solar"},{"x":5,"y":0,"value":386.0,"name":"Jun ~ Hydro"},{"x":5,"y":1,"value":208.0,"name":"Jun ~ Wind"},{"x":5,"y":2,"value":198.2,"name":"Jun ~ Solar"},{"x":6,"y":0,"value":401.4,"name":"Jul ~ Hydro"},{"x":6,"y":1,"value":190.4,"name":"Jul ~ Wind"},{"x":6,"y":2,"value":208.0,"name":"Jul ~ Solar"},{"x":7,"y":0,"value":407.0,"name":"Aug ~ Hydro"},{"x":7,"y":1,"value":184.0,"name":"Aug ~ Wind"},{"x":7,"y":2,"value":198.2,"name":"Aug ~ Solar"},{"x":8,"y":0,"value":401.4,"name":"Sep ~ Hydro"},{"x":8,"y":1,"value":190.4,"name":"Sep ~ Wind"},{"x":8,"y":2,"value":171.5,"name":"Sep ~ Solar"},{"x":9,"y":0,"value":386.0,"name":"Oct ~ Hydro"},{"x":9,"y":1,"value":208.0,"name":"Oct ~ Wind"},{"x":9,"y":2,"value":135.0,"name":"Oct ~ Solar"},{"x":10,"y":0,"value":365.0,"name":"Nov ~ Hydro"},{"x":10,"y":1,"value":232.0,"name":"Nov ~ Wind"},{"x":10,"y":2,"value":98.5,"name":"Nov ~ Solar"},{"x":11,"y":0,"value":344.0,"name":"Dec ~ Hydro"},{"x":11,"y":1,"value":256.0,"name":"Dec ~ Wind"},{"x":11,"y":2,"value":71.8,"name":"Dec ~ Solar"}],"type":"heatmap"}],"tooltip":{"headerFormat":"","pointFormat":"{point.name}: {point.value:.1f} TWh","valueDecimals":2.0},"legend":{"enabled":true},"colorAxis":{"visible":true,"min":0.0,"stops":[[0.0,"#440154"],[0.25,"#324870"],[0.5,"#21908C"],[0.75,"#8FBB58"],[1.0,"#FDE725"]],"labels":{"format":"{value} TWh"}},"xAxis":{"categories":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"],"title":{"text":"month"},"opposite":true}},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart"},"evals":[],"jsHooks":[]}
```
