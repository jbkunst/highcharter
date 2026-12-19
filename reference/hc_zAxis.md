# zAxis options for highcharter objects

The Z axis or depth axis for 3D plots.

## Usage

``` r
hc_zAxis(hc, ...)
```

## Arguments

- hc:

  A `highchart` `htmlwidget` object.

- ...:

  Options defined in <https://api.highcharts.com/highcharts/zAxis>.

## Details

See the Axis class for programmatic access to the axis.

Named options update the first axis. Supply unnamed axis lists,
individually or in one list, to replace the collection. Series can
select an axis by ID.

## Examples

``` r
# Each point is a month. Its three coordinates are generation by source.
mix <- as.data.frame.matrix(xtabs(
  twh ~ month + source,
  highcharter::monthly_generation
))
mix$month <- month.abb

hchart(mix, "scatter3d", hcaes(x = Hydro, y = Wind, z = Solar, name = month)) |>
  hc_title(text = "Monthly electricity mix") |>
  hc_chart(
    options3d = list(enabled = TRUE, alpha = 15, beta = 30, depth = 250)
  ) |>
  hc_xAxis(title = list(text = "Hydro (TWh)")) |>
  hc_yAxis(title = list(text = "Wind (TWh)")) |>
  hc_zAxis(
    title = list(text = "Solar (TWh)"),
    min = 0,
    labels = list(format = "{value}")
  ) |>
  hc_legend(enabled = FALSE) |>
  hc_tooltip(
    headerFormat = "<b>{point.name}</b><br/>",
    pointFormat = "Hydro: {point.x:.1f} TWh<br/>Wind: {point.y:.1f} TWh<br/>Solar: {point.z:.1f} TWh"
  )

{"x":{"hc_opts":{"chart":{"reflow":true,"options3d":{"enabled":true,"alpha":15.0,"beta":30.0,"depth":250.0}},"title":{"text":"Monthly electricity mix"},"yAxis":{"title":{"text":"Wind (TWh)"},"type":"linear"},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]},"scatter":{"marker":{"symbol":"circle"}}},"series":[{"group":"group","data":[{"Hydro":328.6,"Wind":273.6,"Solar":62.0,"month":"Jan","x":328.6,"y":273.6,"z":62.0,"name":"Jan"},{"Hydro":323.0,"Wind":280.0,"Solar":71.8,"month":"Feb","x":323.0,"y":280.0,"z":71.8,"name":"Feb"},{"Hydro":328.6,"Wind":273.6,"Solar":98.5,"month":"Mar","x":328.6,"y":273.6,"z":98.5,"name":"Mar"},{"Hydro":344.0,"Wind":256.0,"Solar":135.0,"month":"Apr","x":344.0,"y":256.0,"z":135.0,"name":"Apr"},{"Hydro":365.0,"Wind":232.0,"Solar":171.5,"month":"May","x":365.0,"y":232.0,"z":171.5,"name":"May"},{"Hydro":386.0,"Wind":208.0,"Solar":198.2,"month":"Jun","x":386.0,"y":208.0,"z":198.2,"name":"Jun"},{"Hydro":401.4,"Wind":190.4,"Solar":208.0,"month":"Jul","x":401.4,"y":190.4,"z":208.0,"name":"Jul"},{"Hydro":407.0,"Wind":184.0,"Solar":198.2,"month":"Aug","x":407.0,"y":184.0,"z":198.2,"name":"Aug"},{"Hydro":401.4,"Wind":190.4,"Solar":171.5,"month":"Sep","x":401.4,"y":190.4,"z":171.5,"name":"Sep"},{"Hydro":386.0,"Wind":208.0,"Solar":135.0,"month":"Oct","x":386.0,"y":208.0,"z":135.0,"name":"Oct"},{"Hydro":365.0,"Wind":232.0,"Solar":98.5,"month":"Nov","x":365.0,"y":232.0,"z":98.5,"name":"Nov"},{"Hydro":344.0,"Wind":256.0,"Solar":71.8,"month":"Dec","x":344.0,"y":256.0,"z":71.8,"name":"Dec"}],"type":"scatter3d"}],"xAxis":{"type":"linear","title":{"text":"Hydro (TWh)"}},"zAxis":{"title":{"text":"Solar (TWh)"},"min":0.0,"labels":{"format":"{value}"}},"legend":{"enabled":false},"tooltip":{"headerFormat":"<b>{point.name}\u003c/b><br/>","pointFormat":"Hydro: {point.x:.1f} TWh<br/>Wind: {point.y:.1f} TWh<br/>Solar: {point.z:.1f} TWh"}},"theme":{"symbols":["circle","circle","circle","circle","circle"],"colors":["#47475c","#61BC7B","#508CC8","#F49952","#9C9EDB","#6699a1"],"chart":{"style":{"fontFamily":"IBM Plex Sans","color":"#666666"}},"title":{"align":"left","style":{"fontFamily":"Alegreya Sans SC","fontSize":"24px","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"fontFamily":"IBM Plex Sans","fontSize":"16px"}},"caption":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"14px"}},"credits":{"style":{"fontFamily":"IBM Plex Sans","fontSize":"10px"}},"legend":{"align":"right","verticalAlign":"bottom","itemStyle":{"fontWeight":"normal","color":"#666666"}},"xAxis":{"gridLineWidth":1,"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"yAxis":{"gridLineColor":"#F3F3F3","lineColor":"#F3F3F3","minorGridLineColor":"#F3F3F3","tickColor":"#F3F3F3","tickWidth":1},"plotOptions":{"series":{"dataLabels":{"style":{"fontWeight":"normal"}}},"line":{"marker":{"enabled":false}},"spline":{"marker":{"enabled":false}},"area":{"marker":{"enabled":false}},"areaspline":{"marker":{"enabled":false}},"arearange":{"marker":{"enabled":false}},"bubble":{"maxSize":"10%"}},"tooltip":{"className":"highcharter-regular-tooltip","valueDecimals":2.0}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart"},"evals":[],"jsHooks":[]}
```
