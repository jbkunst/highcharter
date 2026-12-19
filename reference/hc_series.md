# Series options for highcharter objects

Series options for specific data and the data itself. In TypeScript you
have to cast the series options to specific series types, to get all
possible options for a series. (see online documentation for example)

## Usage

``` r
hc_series(hc, ...)
```

## Arguments

- hc:

  A `highchart` `htmlwidget` object.

- ...:

  Options defined in <https://api.highcharts.com/highcharts/series>.

## Examples

``` r
# Show how a dashed series can continue a solid one at the September point.
# Use the final quarter of the simulated year as an illustrative forecast.
wind <- subset(highcharter::monthly_generation, source == "Wind")
highcharts_demo() |>
  hc_title(text = "Wind generation and a fourth-quarter forecast") |>
  hc_subtitle(text = "Simulated monthly generation in TWh") |>
  hc_tooltip(shared = FALSE) |>
  hc_series(
    list(
      name = "Wind through September",
      color = "#16816F",
      data = wind$twh[wind$month <= 9]
    ),
    list(
      name = "Wind forecast",
      color = "#16816F",
      dashStyle = "Dash",
      pointStart = 8,
      data = wind$twh[wind$month >= 9]
    )
  )

{"x":{"hc_opts":{"chart":{"reflow":true,"type":"spline"},"title":{"text":"Wind generation and a fourth-quarter forecast"},"yAxis":{"title":{"text":"Generation (TWh)"},"type":"linear","min":0.0},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]},"scatter":{"marker":{"symbol":"circle"}},"spline":{"marker":{"enabled":false}}},"series":[{"name":"Wind through September","color":"#16816F","data":[273.6,280.0,273.6,256.0,232.0,208.0,190.4,184.0,190.4]},{"name":"Wind forecast","color":"#16816F","dashStyle":"Dash","pointStart":8.0,"data":[190.4,208.0,232.0,256.0]}],"xAxis":{"type":"linear","title":{},"categories":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]},"subtitle":{"text":"Simulated monthly generation in TWh"},"tooltip":{"shared":false,"useHTML":true,"headerFormat":"<small>{point.key}\u003c/small><table>","pointFormat":"<tr><td style=\"color: {series.color}\">{series.name}: \u003c/td><td style=\"text-align: right\"><b>{point.y}\u003c/b>\u003c/td>\u003c/tr>","footerFormat":"\u003c/table>","valueDecimals":1.0,"valueSuffix":" TWh"}},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart"},"evals":[],"jsHooks":[]}
```
