# Scrollbar options for highcharter objects

The scrollbar is a means of panning over the X axis of a stock chart.
Scrollbars can also be applied to other types of axes.

## Usage

``` r
hc_scrollbar(hc, ...)
```

## Arguments

- hc:

  A `highchart` `htmlwidget` object.

- ...:

  Options defined in <https://api.highcharts.com/highstock/scrollbar>.

## Details

Another approach to scrollable charts is the chart.scrollablePlotArea
option that is especially suitable for simpler cartesian charts on
mobile.

In styled mode, all the presentational options for the scrollbar are
replaced by the classes `.highcharts-scrollbar-thumb`,
`.highcharts-scrollbar-arrow`, `.highcharts-scrollbar-button`,
`.highcharts-scrollbar-rifles` and `.highcharts-scrollbar-track`.

## Examples

``` r
# Scroll through a six-month window. Select All to hide the unneeded scrollbar.
solar <- subset(highcharter::monthly_generation, source == "Solar")
# Give the twelve monthly totals calendar dates for the Stock time axis.
monthly <- ts(solar$twh, start = 2025, frequency = 12)

highchart(type = "stock") |>
  hc_add_series(monthly, name = "Solar generation") |>
  hc_title(text = "Monthly solar generation") |>
  hc_subtitle(text = "Simulated generation on a 2025 calendar") |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_tooltip(xDateFormat = "%B %Y", valueDecimals = 1, valueSuffix = " TWh") |>
  hc_rangeSelector(selected = 2) |>
  hc_scrollbar(showFull = FALSE)

{"x":{"hc_opts":{"chart":{"reflow":true},"title":{"text":"Monthly solar generation"},"yAxis":{"title":{"text":"Generation (TWh)"}},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]}},"series":[{"data":[[1735689600000.0,62.0],[1738368000000.0,71.8],[1740787200000.0,98.5],[1743465600000.0,135.0],[1746057600000.0,171.5],[1748736000000.0,198.2],[1751328000000.0,208.0],[1754006400000.0,198.2],[1756684800000.0,171.5],[1759276800000.0,135.0],[1761955200000.0,98.5],[1764547200000.0,71.8]],"name":"Solar generation"}],"subtitle":{"text":"Simulated generation on a 2025 calendar"},"tooltip":{"xDateFormat":"%B %Y","valueDecimals":1.0,"valueSuffix":" TWh"},"rangeSelector":{"selected":2.0},"scrollbar":{"showFull":false}},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"stock"},"evals":[],"jsHooks":[]}
```
