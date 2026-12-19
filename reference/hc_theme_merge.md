# Merge chart themes

Merge chart themes

## Usage

``` r
hc_theme_merge(...)
```

## Arguments

- ...:

  Themes built with
  [`hc_theme()`](https://jkunst.com/highcharter/reference/hc_theme.md).
  Later arguments take precedence.

## Value

An `hc_theme` object.

## Examples

``` r
theme <- hc_theme_merge(hc_theme("ft"), hc_theme(chart = list(backgroundColor = "white")))
highcharts_demo() |> hc_add_theme(theme)

{"x":{"hc_opts":{"chart":{"reflow":true,"type":"spline"},"title":{"text":"A year of hydro, wind and solar"},"yAxis":{"title":{"text":"Generation (TWh)"},"type":"linear","min":0.0},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]},"scatter":{"marker":{"symbol":"circle"}},"spline":{"marker":{"enabled":false}}},"series":[{"name":"Hydro","data":[{"month":1,"source":"Hydro","twh":328.6,"x":0,"y":328.6},{"month":2,"source":"Hydro","twh":323.0,"x":1,"y":323.0},{"month":3,"source":"Hydro","twh":328.6,"x":2,"y":328.6},{"month":4,"source":"Hydro","twh":344.0,"x":3,"y":344.0},{"month":5,"source":"Hydro","twh":365.0,"x":4,"y":365.0},{"month":6,"source":"Hydro","twh":386.0,"x":5,"y":386.0},{"month":7,"source":"Hydro","twh":401.4,"x":6,"y":401.4},{"month":8,"source":"Hydro","twh":407.0,"x":7,"y":407.0},{"month":9,"source":"Hydro","twh":401.4,"x":8,"y":401.4},{"month":10,"source":"Hydro","twh":386.0,"x":9,"y":386.0},{"month":11,"source":"Hydro","twh":365.0,"x":10,"y":365.0},{"month":12,"source":"Hydro","twh":344.0,"x":11,"y":344.0}],"id":"Hydro"},{"name":"Wind","data":[{"month":1,"source":"Wind","twh":273.6,"x":0,"y":273.6},{"month":2,"source":"Wind","twh":280.0,"x":1,"y":280.0},{"month":3,"source":"Wind","twh":273.6,"x":2,"y":273.6},{"month":4,"source":"Wind","twh":256.0,"x":3,"y":256.0},{"month":5,"source":"Wind","twh":232.0,"x":4,"y":232.0},{"month":6,"source":"Wind","twh":208.0,"x":5,"y":208.0},{"month":7,"source":"Wind","twh":190.4,"x":6,"y":190.4},{"month":8,"source":"Wind","twh":184.0,"x":7,"y":184.0},{"month":9,"source":"Wind","twh":190.4,"x":8,"y":190.4},{"month":10,"source":"Wind","twh":208.0,"x":9,"y":208.0},{"month":11,"source":"Wind","twh":232.0,"x":10,"y":232.0},{"month":12,"source":"Wind","twh":256.0,"x":11,"y":256.0}],"id":"Wind"},{"name":"Solar","data":[{"month":1,"source":"Solar","twh":62.0,"x":0,"y":62.0},{"month":2,"source":"Solar","twh":71.8,"x":1,"y":71.8},{"month":3,"source":"Solar","twh":98.5,"x":2,"y":98.5},{"month":4,"source":"Solar","twh":135.0,"x":3,"y":135.0},{"month":5,"source":"Solar","twh":171.5,"x":4,"y":171.5},{"month":6,"source":"Solar","twh":198.2,"x":5,"y":198.2},{"month":7,"source":"Solar","twh":208.0,"x":6,"y":208.0},{"month":8,"source":"Solar","twh":198.2,"x":7,"y":198.2},{"month":9,"source":"Solar","twh":171.5,"x":8,"y":171.5},{"month":10,"source":"Solar","twh":135.0,"x":9,"y":135.0},{"month":11,"source":"Solar","twh":98.5,"x":10,"y":98.5},{"month":12,"source":"Solar","twh":71.8,"x":11,"y":71.8}],"id":"Solar"}],"xAxis":{"type":"linear","title":{},"categories":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]},"subtitle":{"text":"Simulated monthly electricity generation"},"tooltip":{"shared":true,"useHTML":true,"headerFormat":"<small>{point.key}\u003c/small><table>","pointFormat":"<tr><td style=\"color: {series.color}\">{series.name}: \u003c/td><td style=\"text-align: right\"><b>{point.y}\u003c/b>\u003c/td>\u003c/tr>","footerFormat":"\u003c/table>","valueDecimals":1.0,"valueSuffix":" TWh"}},"theme":{"colors":["#0F5499","#EB5E8D","#70DCE6","#9DBF57","#208FCE","#7F062E","#C2B7AF","#CE3140"],"plotOptions":{"bar":{"colors":["#1E558C","#94D2E6","#1E8FCC","#B3325D","#FF75A3","#D9CCC3","#AECC70","#F34D5B"]},"column":{"colors":["#1E558C","#94D2E6","#1E8FCC","#B3325D","#FF75A3","#D9CCC3","#AECC70","#F34D5B"]}},"chart":{"backgroundColor":"white","style":{"fontFamily":"Roboto, sans-serif","fontWeight":"normal"}},"title":{"align":"left","style":{"color":"#33302E","fontWeight":"normal"}},"subtitle":{"align":"left","style":{"color":"#33302E"}},"xAxis":{"lineColor":"#CCC1B7","tickLength":0,"labels":{"style":{"color":"#33302E"}}},"yAxis":{"gridLineColor":"#CCC1B7","labels":{"style":{"color":"#33302E"}}},"legend":{"align":"left","itemStyle":{"color":"#33302E","fontWeight":"normal"}}},"conf_opts":{"lang":{"locale":"en"}},"type":"chart"},"evals":[],"jsHooks":[]}
```
