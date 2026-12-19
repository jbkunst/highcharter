# From the repository root, run pkgload::load_all(".") and source this file.
library(highcharter)

# Illustrative routes for a Chilean produce cooperative.
sites <- data.frame(
  name = c("Limache", "Melipilla", "Santiago", "Providencia", "La Florida"),
  role = c("Grower", "Grower", "Depot", "Market", "Market"),
  color = c("#318064", "#318064", "#354C76", "#B46532", "#B46532"),
  stage = c(0, 0, 1, 2, 2),
  lane = c(1, -1, 0, 1, -1)
)
routes <- data.frame(
  from = c("Limache", "Melipilla", "Santiago", "Santiago", "La Florida"),
  to = c("Santiago", "Santiago", "Providencia", "La Florida", "Santiago")
)
graph <- igraph::graph_from_data_frame(
  routes,
  directed = TRUE,
  vertices = sites
)
fixed_layout <- function(g) {
  cbind(igraph::V(g)$stage, igraph::V(g)$lane)
}
labels <- list(
  enabled = TRUE,
  format = "{point.name}",
  linkFormat = "",
  y = -16,
  allowOverlap = TRUE
)

fixed <- hchart(
  graph,
  type = "igraph",
  layout = fixed_layout,
  marker = list(radius = 9),
  dataLabels = labels
) |>
  hc_xAxis(min = -0.55, max = 2.55, visible = FALSE) |>
  hc_yAxis(
    min = -1.55,
    max = 1.55,
    startOnTick = FALSE,
    endOnTick = FALSE,
    visible = FALSE
  ) |>
  hc_plotOptions(line = list(lineWidth = 2, lineColor = "#356676")) |>
  hc_legend(enabled = FALSE) |>
  hc_title(text = "Growers, depot and markets") |>
  hc_subtitle(
    text = "igraph · Read left to right. La Florida sends empty crates back to Santiago."
  ) |>
  hc_size(height = 370)

native <- hchart(
  graph,
  type = "networkgraph",
  marker = list(radius = 9),
  dataLabels = labels,
  link = list(width = 2, color = "#356676"),
  layoutAlgorithm = list(enableSimulation = TRUE, linkLength = 110)
) |>
  hc_title(text = "Explore the delivery routes") |>
  hc_subtitle(
    text = "networkgraph · Drag the depot or a market to follow its connections."
  ) |>
  hc_size(height = 370)

preview <- htmltools::browsable(htmltools::div(
  style = "max-width: 900px; margin: 0 auto;",
  fixed,
  native
))
if (interactive()) {
  print(preview)
}
preview
