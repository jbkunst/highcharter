# plotOptions options for highcharter objects

The plotOptions is a wrapper object for config objects for each series
type. The config objects for each series can also be overridden for each
series item as given in the series array.

## Usage

``` r
hc_plotOptions(hc, ...)
```

## Arguments

- hc:

  A `highchart` `htmlwidget` object.

- ...:

  Options defined in
  <https://api.highcharts.com/highcharts/plotOptions>.

## Details

Configuration options for the series are given in three levels. Options
for all series in a chart are given in the plotOptions.series object.
Then options for all series of a specific type are given in the
plotOptions of that type, for example `plotOptions.line`. Next, options
for one single series are given in the series array.

## Examples

``` r
# How much electricity do the three sources generate together each month?
# The height of each stacked column gives the total; its segments show the mix.
highcharts_demo() |>
  hc_chart(type = "column") |>
  hc_plotOptions(column = list(stacking = "normal"))

{"x":{"hc_opts":{"chart":{"reflow":true,"type":"column"},"title":{"text":"A year of hydro, wind and solar"},"yAxis":{"title":{"text":"Generation (TWh)"},"type":"linear","min":0.0},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]},"scatter":{"marker":{"symbol":"circle"}},"spline":{"marker":{"enabled":false}},"column":{"stacking":"normal"}},"series":[{"name":"Hydro","data":[{"month":1,"source":"Hydro","twh":328.6,"x":0,"y":328.6},{"month":2,"source":"Hydro","twh":323.0,"x":1,"y":323.0},{"month":3,"source":"Hydro","twh":328.6,"x":2,"y":328.6},{"month":4,"source":"Hydro","twh":344.0,"x":3,"y":344.0},{"month":5,"source":"Hydro","twh":365.0,"x":4,"y":365.0},{"month":6,"source":"Hydro","twh":386.0,"x":5,"y":386.0},{"month":7,"source":"Hydro","twh":401.4,"x":6,"y":401.4},{"month":8,"source":"Hydro","twh":407.0,"x":7,"y":407.0},{"month":9,"source":"Hydro","twh":401.4,"x":8,"y":401.4},{"month":10,"source":"Hydro","twh":386.0,"x":9,"y":386.0},{"month":11,"source":"Hydro","twh":365.0,"x":10,"y":365.0},{"month":12,"source":"Hydro","twh":344.0,"x":11,"y":344.0}],"id":"Hydro"},{"name":"Wind","data":[{"month":1,"source":"Wind","twh":273.6,"x":0,"y":273.6},{"month":2,"source":"Wind","twh":280.0,"x":1,"y":280.0},{"month":3,"source":"Wind","twh":273.6,"x":2,"y":273.6},{"month":4,"source":"Wind","twh":256.0,"x":3,"y":256.0},{"month":5,"source":"Wind","twh":232.0,"x":4,"y":232.0},{"month":6,"source":"Wind","twh":208.0,"x":5,"y":208.0},{"month":7,"source":"Wind","twh":190.4,"x":6,"y":190.4},{"month":8,"source":"Wind","twh":184.0,"x":7,"y":184.0},{"month":9,"source":"Wind","twh":190.4,"x":8,"y":190.4},{"month":10,"source":"Wind","twh":208.0,"x":9,"y":208.0},{"month":11,"source":"Wind","twh":232.0,"x":10,"y":232.0},{"month":12,"source":"Wind","twh":256.0,"x":11,"y":256.0}],"id":"Wind"},{"name":"Solar","data":[{"month":1,"source":"Solar","twh":62.0,"x":0,"y":62.0},{"month":2,"source":"Solar","twh":71.8,"x":1,"y":71.8},{"month":3,"source":"Solar","twh":98.5,"x":2,"y":98.5},{"month":4,"source":"Solar","twh":135.0,"x":3,"y":135.0},{"month":5,"source":"Solar","twh":171.5,"x":4,"y":171.5},{"month":6,"source":"Solar","twh":198.2,"x":5,"y":198.2},{"month":7,"source":"Solar","twh":208.0,"x":6,"y":208.0},{"month":8,"source":"Solar","twh":198.2,"x":7,"y":198.2},{"month":9,"source":"Solar","twh":171.5,"x":8,"y":171.5},{"month":10,"source":"Solar","twh":135.0,"x":9,"y":135.0},{"month":11,"source":"Solar","twh":98.5,"x":10,"y":98.5},{"month":12,"source":"Solar","twh":71.8,"x":11,"y":71.8}],"id":"Solar"}],"xAxis":{"type":"linear","title":{},"categories":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]},"subtitle":{"text":"Simulated monthly electricity generation"},"tooltip":{"shared":true,"useHTML":true,"headerFormat":"<small>{point.key}\u003c/small><table>","pointFormat":"<tr><td style=\"color: {series.color}\">{series.name}: \u003c/td><td style=\"text-align: right\"><b>{point.y}\u003c/b>\u003c/td>\u003c/tr>","footerFormat":"\u003c/table>","valueDecimals":1.0,"valueSuffix":" TWh"}},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart"},"evals":[],"jsHooks":[]}
# For a printed report, put the latest available reading on each curve.
generation <- highcharter::monthly_generation |>
  dplyr::arrange(source, month) |>
  dplyr::group_by(source) |>
  dplyr::mutate(labelLast = month %in% tail(month[!is.na(twh)], 1)) |>
  dplyr::ungroup()

hchart(generation, "spline", hcaes(x = month - 1L, y = twh, group = source)) |>
  hc_title(text = "Latest monthly generation by source") |>
  hc_xAxis(categories = month.abb, title = list(text = NULL)) |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_plotOptions(
    spline = list(
      marker = list(enabled = FALSE),
      dataLabels = list(
        enabled = TRUE,
        filter = list(property = "labelLast", operator = "==", value = TRUE),
        format = "{series.name}: {point.y:.1f} TWh"
      )
    )
  ) |>
  hc_tooltip(
    shared = TRUE,
    table = TRUE,
    valueDecimals = 1,
    valueSuffix = " TWh"
  )

{"x":{"hc_opts":{"chart":{"reflow":true},"title":{"text":"Latest monthly generation by source"},"yAxis":{"title":{"text":"Generation (TWh)"},"type":"linear"},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]},"scatter":{"marker":{"symbol":"circle"}},"spline":{"marker":{"enabled":false},"dataLabels":{"enabled":true,"filter":{"property":"labelLast","operator":"==","value":true},"format":"{series.name}: {point.y:.1f} TWh"}}},"series":[{"name":"Hydro","data":[{"month":1,"source":"Hydro","twh":328.6,"labelLast":false,"x":0,"y":328.6},{"month":2,"source":"Hydro","twh":323.0,"labelLast":false,"x":1,"y":323.0},{"month":3,"source":"Hydro","twh":328.6,"labelLast":false,"x":2,"y":328.6},{"month":4,"source":"Hydro","twh":344.0,"labelLast":false,"x":3,"y":344.0},{"month":5,"source":"Hydro","twh":365.0,"labelLast":false,"x":4,"y":365.0},{"month":6,"source":"Hydro","twh":386.0,"labelLast":false,"x":5,"y":386.0},{"month":7,"source":"Hydro","twh":401.4,"labelLast":false,"x":6,"y":401.4},{"month":8,"source":"Hydro","twh":407.0,"labelLast":false,"x":7,"y":407.0},{"month":9,"source":"Hydro","twh":401.4,"labelLast":false,"x":8,"y":401.4},{"month":10,"source":"Hydro","twh":386.0,"labelLast":false,"x":9,"y":386.0},{"month":11,"source":"Hydro","twh":365.0,"labelLast":false,"x":10,"y":365.0},{"month":12,"source":"Hydro","twh":344.0,"labelLast":true,"x":11,"y":344.0}],"type":"spline"},{"name":"Wind","data":[{"month":1,"source":"Wind","twh":273.6,"labelLast":false,"x":0,"y":273.6},{"month":2,"source":"Wind","twh":280.0,"labelLast":false,"x":1,"y":280.0},{"month":3,"source":"Wind","twh":273.6,"labelLast":false,"x":2,"y":273.6},{"month":4,"source":"Wind","twh":256.0,"labelLast":false,"x":3,"y":256.0},{"month":5,"source":"Wind","twh":232.0,"labelLast":false,"x":4,"y":232.0},{"month":6,"source":"Wind","twh":208.0,"labelLast":false,"x":5,"y":208.0},{"month":7,"source":"Wind","twh":190.4,"labelLast":false,"x":6,"y":190.4},{"month":8,"source":"Wind","twh":184.0,"labelLast":false,"x":7,"y":184.0},{"month":9,"source":"Wind","twh":190.4,"labelLast":false,"x":8,"y":190.4},{"month":10,"source":"Wind","twh":208.0,"labelLast":false,"x":9,"y":208.0},{"month":11,"source":"Wind","twh":232.0,"labelLast":false,"x":10,"y":232.0},{"month":12,"source":"Wind","twh":256.0,"labelLast":true,"x":11,"y":256.0}],"type":"spline"},{"name":"Solar","data":[{"month":1,"source":"Solar","twh":62.0,"labelLast":false,"x":0,"y":62.0},{"month":2,"source":"Solar","twh":71.8,"labelLast":false,"x":1,"y":71.8},{"month":3,"source":"Solar","twh":98.5,"labelLast":false,"x":2,"y":98.5},{"month":4,"source":"Solar","twh":135.0,"labelLast":false,"x":3,"y":135.0},{"month":5,"source":"Solar","twh":171.5,"labelLast":false,"x":4,"y":171.5},{"month":6,"source":"Solar","twh":198.2,"labelLast":false,"x":5,"y":198.2},{"month":7,"source":"Solar","twh":208.0,"labelLast":false,"x":6,"y":208.0},{"month":8,"source":"Solar","twh":198.2,"labelLast":false,"x":7,"y":198.2},{"month":9,"source":"Solar","twh":171.5,"labelLast":false,"x":8,"y":171.5},{"month":10,"source":"Solar","twh":135.0,"labelLast":false,"x":9,"y":135.0},{"month":11,"source":"Solar","twh":98.5,"labelLast":false,"x":10,"y":98.5},{"month":12,"source":"Solar","twh":71.8,"labelLast":true,"x":11,"y":71.8}],"type":"spline"}],"xAxis":{"type":"linear","title":{},"categories":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]},"tooltip":{"shared":true,"useHTML":true,"headerFormat":"<small>{point.key}\u003c/small><table>","pointFormat":"<tr><td style=\"color: {series.color}\">{series.name}: \u003c/td><td style=\"text-align: right\"><b>{point.y}\u003c/b>\u003c/td>\u003c/tr>","footerFormat":"\u003c/table>","valueDecimals":1.0,"valueSuffix":" TWh"}},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart"},"evals":[],"jsHooks":[]}
```
