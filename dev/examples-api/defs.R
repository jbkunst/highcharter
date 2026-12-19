hydro <- subset(highcharter::monthly_generation, source == "Hydro")
peak <- hydro[which.max(hydro$twh), ]
point <- function(month, value) {
  list(xAxis = 0, yAxis = 0, x = month - 1L, y = unname(value))
}

# Define a reusable SVG marker, then point to the peak in hydro generation.
highcharts_demo() |>
  hc_defs(
    diamond = list(
      tagName = "marker",
      attributes = list(
        id = "diamond",
        markerWidth = 10,
        markerHeight = 10,
        refX = 5,
        refY = 5,
        orient = "0"
      ),
      children = list(list(
        tagName = "path",
        attributes = list(d = "M 5 1 L 9 5 L 5 9 L 1 5 Z")
      ))
    )
  ) |>
  hc_annotations(list(
    shapes = list(list(
      type = "path",
      points = list(
        point(peak$month - 2L, peak$twh + 35),
        point(peak$month, peak$twh)
      ),
      stroke = "#B44816",
      strokeWidth = 2,
      fill = "none",
      markerEnd = "diamond"
    ))
  ))
