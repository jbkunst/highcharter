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
