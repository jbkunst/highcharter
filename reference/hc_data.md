# Data options for highcharter objects

The Data module provides a simplified interface for adding data to a
chart from sources like CVS, HTML tables or grid views. See also the
tutorial article on the Data module.

## Usage

``` r
hc_data(hc, ...)
```

## Arguments

- hc:

  A `highchart` `htmlwidget` object.

- ...:

  Options defined in <https://api.highcharts.com/highcharts/data>.

## Details

It requires the `modules/data.js` file to be loaded.

Please note that the default way of adding data in Highcharts, without
the need of a module, is through the series.*type*.data option.

## Examples

``` r
# Pass a CSV string to Highcharts. The browser reads month names as categories.
solar <- subset(highcharter::monthly_generation, source == "Solar")
csv <- paste(
  c("Month,Solar", sprintf("%s,%.1f", month.abb[solar$month], solar$twh)),
  collapse = "\n"
)

highchart() |>
  hc_chart(type = "column") |>
  hc_title(text = "Monthly solar generation") |>
  hc_xAxis(type = "category") |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_tooltip(valueSuffix = " TWh") |>
  hc_data(csv = csv)

{"x":{"hc_opts":{"chart":{"reflow":true,"type":"column"},"title":{"text":"Monthly solar generation"},"yAxis":{"title":{"text":"Generation (TWh)"}},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]}},"xAxis":{"type":"category"},"tooltip":{"valueSuffix":" TWh"},"data":{"csv":"Month,Solar\nJan,62.0\nFeb,71.8\nMar,98.5\nApr,135.0\nMay,171.5\nJun,198.2\nJul,208.0\nAug,198.2\nSep,171.5\nOct,135.0\nNov,98.5\nDec,71.8"}},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart"},"evals":[],"jsHooks":[]}
```
