# Palette options for highcharter objects

The palette object specifies colors for the charts and how to apply
them.

## Usage

``` r
hc_palette(hc, ...)
```

## Arguments

- hc:

  A `highchart` `htmlwidget` object.

- ...:

  Options defined in <https://api.highcharts.com/highcharts/palette>.

## Details

Each color scheme (`light` and `dark`) has three primary colors:
`backgroundColor`, `neutralColor`, and `highlightColor`. For the neutral
and highlight colors, a series of interpolated color variants are
generated, and accessed as CSS variables in the chart settings in their
prefixed and hyphenated form. For example,

- `var(--highcharts-neutral-color-80)` is a blend of the `neutralColor`
  and the `backgroundColor`, with a weight of 80% `neutralColor` and 20%
  `backgroundColor`. It is the default for the main title
  (`title.style.color`), axis labels and more.

- `var(--highcharts-highlight-color-80)` is a blend of the
  `highlightColor` and the `backgroundColor`, with a weight of 80%
  `highlightColor` and 20% `backgroundColor`. It is used for the zoom
  selection marker (with opacity), Stock Range Selector date input boxes
  and more.

The `colors` array is used for data series and points, and is not
blended with the `backgroundColor`. It is also accessible as CSS
variables, and this is the recommended way to hard-code colors to match
series and data. For example, `var(--highcharts-color-0)` is the first
color in the `colors` array, `var(--highcharts-color-1)` is the second
color, and so on.

The palette only accepts plain color strings in the options. Gradients
and patterns are only supported in other color settings, such as
`series.color` or `point.color`, but they can use CSS variables from the
palette.

## Examples

``` r
# Keep hydro blue, wind green and solar gold in both light and dark mode.
# Clear the theme's fixed series colors so the browser can switch palettes.
highcharts_demo() |>
  hc_add_theme(hc_theme()) |>
  hc_palette(
    light = list(colors = c("#21618C", "#11765D", "#986400")),
    dark = list(colors = c("#79C6F5", "#76D7AB", "#FFD166"))
  )

{"x":{"hc_opts":{"chart":{"reflow":true,"type":"spline"},"title":{"text":"A year of hydro, wind and solar"},"yAxis":{"title":{"text":"Generation (TWh)"},"type":"linear","min":0.0},"credits":{"enabled":false},"exporting":{"enabled":false},"boost":{"enabled":false},"plotOptions":{"series":{"label":{"enabled":false},"turboThreshold":0.0},"treemap":{"layoutAlgorithm":"squarified","levels":[{"level":1,"colorByPoint":true}]},"sunburst":{"levels":[{"level":1,"colorByPoint":true}]},"scatter":{"marker":{"symbol":"circle"}},"spline":{"marker":{"enabled":false}}},"series":[{"name":"Hydro","data":[{"month":1,"source":"Hydro","twh":328.6,"x":0,"y":328.6},{"month":2,"source":"Hydro","twh":323.0,"x":1,"y":323.0},{"month":3,"source":"Hydro","twh":328.6,"x":2,"y":328.6},{"month":4,"source":"Hydro","twh":344.0,"x":3,"y":344.0},{"month":5,"source":"Hydro","twh":365.0,"x":4,"y":365.0},{"month":6,"source":"Hydro","twh":386.0,"x":5,"y":386.0},{"month":7,"source":"Hydro","twh":401.4,"x":6,"y":401.4},{"month":8,"source":"Hydro","twh":407.0,"x":7,"y":407.0},{"month":9,"source":"Hydro","twh":401.4,"x":8,"y":401.4},{"month":10,"source":"Hydro","twh":386.0,"x":9,"y":386.0},{"month":11,"source":"Hydro","twh":365.0,"x":10,"y":365.0},{"month":12,"source":"Hydro","twh":344.0,"x":11,"y":344.0}],"id":"Hydro"},{"name":"Wind","data":[{"month":1,"source":"Wind","twh":273.6,"x":0,"y":273.6},{"month":2,"source":"Wind","twh":280.0,"x":1,"y":280.0},{"month":3,"source":"Wind","twh":273.6,"x":2,"y":273.6},{"month":4,"source":"Wind","twh":256.0,"x":3,"y":256.0},{"month":5,"source":"Wind","twh":232.0,"x":4,"y":232.0},{"month":6,"source":"Wind","twh":208.0,"x":5,"y":208.0},{"month":7,"source":"Wind","twh":190.4,"x":6,"y":190.4},{"month":8,"source":"Wind","twh":184.0,"x":7,"y":184.0},{"month":9,"source":"Wind","twh":190.4,"x":8,"y":190.4},{"month":10,"source":"Wind","twh":208.0,"x":9,"y":208.0},{"month":11,"source":"Wind","twh":232.0,"x":10,"y":232.0},{"month":12,"source":"Wind","twh":256.0,"x":11,"y":256.0}],"id":"Wind"},{"name":"Solar","data":[{"month":1,"source":"Solar","twh":62.0,"x":0,"y":62.0},{"month":2,"source":"Solar","twh":71.8,"x":1,"y":71.8},{"month":3,"source":"Solar","twh":98.5,"x":2,"y":98.5},{"month":4,"source":"Solar","twh":135.0,"x":3,"y":135.0},{"month":5,"source":"Solar","twh":171.5,"x":4,"y":171.5},{"month":6,"source":"Solar","twh":198.2,"x":5,"y":198.2},{"month":7,"source":"Solar","twh":208.0,"x":6,"y":208.0},{"month":8,"source":"Solar","twh":198.2,"x":7,"y":198.2},{"month":9,"source":"Solar","twh":171.5,"x":8,"y":171.5},{"month":10,"source":"Solar","twh":135.0,"x":9,"y":135.0},{"month":11,"source":"Solar","twh":98.5,"x":10,"y":98.5},{"month":12,"source":"Solar","twh":71.8,"x":11,"y":71.8}],"id":"Solar"}],"xAxis":{"type":"linear","title":{},"categories":["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]},"subtitle":{"text":"Simulated monthly electricity generation"},"tooltip":{"shared":true,"useHTML":true,"headerFormat":"<small>{point.key}\u003c/small><table>","pointFormat":"<tr><td style=\"color: {series.color}\">{series.name}: \u003c/td><td style=\"text-align: right\"><b>{point.y}\u003c/b>\u003c/td>\u003c/tr>","footerFormat":"\u003c/table>","valueDecimals":1.0,"valueSuffix":" TWh"},"palette":{"light":{"colors":["#21618C","#11765D","#986400"]},"dark":{"colors":["#79C6F5","#76D7AB","#FFD166"]}}},"theme":[],"conf_opts":{"lang":{"locale":"en"}},"type":"chart"},"evals":[],"jsHooks":[]}
```
