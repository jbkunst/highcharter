# Connected charts

## One year at three scales

The curves in
[`highcharts_demo()`](https://jkunst.com/highcharter/reference/highcharts_demo.md)
show a simulated year of hydro, wind and solar generation. Solar
overtakes wind in July and August. The columns sum the same monthly
values by quarter, and the pie shows each source’s share of the annual
total for these three sources.

Click **Wind** in any legend. Its line, its part of each quarterly
column and its annual slice disappear together. Click **Wind** again to
bring them back. On a narrow screen, the two lower charts stack.

### Connect the legends

Give all three widgets the same `group` and use `sync = "legend"`. The
matching `id` belongs to a **series** in the line and column charts and
to a **point** in the pie. For example, all three use the ID `"Wind"`.
Colors keep the source recognizable when you move between charts.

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
```

## Connect tooltips and zoom

For charts with the same time scale, add `"hover"` or `"zoom"` to `sync`
on both widgets. Hover matches exact numeric X values, including
timestamps. Use the same category order on category axes. A missing
match clears the receiving tooltip and crosshair. To let readers drag
across a time range, enable the gesture with
`hc_chart(zooming = list(type = "x"))`.

The [chart language
example](https://jkunst.com/highcharter/articles/modules.html#chart-language)
lets you try both interactions across monthly series. In the electricity
example, the widgets share only the legend because months, quarters and
annual slices represent different periods. Connections also work across
separate Quarto HTML chunks on the same page. Give independent groups
different names.
