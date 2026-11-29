# Compare igraph and native networkgraph layouts.
# From the checkout, first run pkgload::load_all(".").
library(highcharter)
library(igraph)

hc_set_theme("hcrt")

# Les Miserables: 77 characters and 254 weighted co-appearance links.
# Knuth's Stanford GraphBase data; provenance in extdata/README.md.
links <- read.csv(system.file(
  "extdata",
  "les-miserables.csv",
  package = "highcharter",
  mustWork = TRUE
))
characters <- graph_from_data_frame(links, directed = FALSE)
communities <- membership(cluster_walktrap(characters))
V(characters)$degree <- degree(characters)
V(characters)$community <- as.integer(communities)
V(characters)$color <- colorize(communities)
V(characters)$size <- 3 + sqrt(degree(characters)) * 1.4
E(characters)$width <- sqrt(E(characters)$weight) / 2
E(characters)$color <- "rgba(71,71,92,0.25)"

# Label well-connected characters; every character has a hover tooltip.
fixed <- hchart(
  characters,
  layout = layout_with_kk,
  dataLabels = list(
    enabled = TRUE,
    inside = FALSE,
    format = "{point.name}",
    y = -10,
    filter = list(property = "degree", operator = ">", value = 15),
    style = list(textOutline = "2px contrast")
  )
) |>
  hc_title(text = "Les Miserables: igraph") |>
  hc_subtitle(text = "Fixed positions calculated in R") |>
  hc_legend(enabled = FALSE)

native <- hchart(
  characters,
  type = "networkgraph",
  layoutAlgorithm = list(
    enableSimulation = TRUE,
    integration = "verlet",
    linkLength = 40,
    maxIterations = 200
  ),
  tooltip = list(
    nodeFormat = "<b>{point.name}</b><br>Connections: {point.custom.degree}",
    linkFormat = "{point.fromNode.name} - {point.toNode.name}<br>Co-appearances: {point.weight}"
  ),
  dataLabels = list(
    filter = list(property = "degree", operator = ">", value = 15)
  )
) |>
  hc_title(text = "Les Miserables: networkgraph") |>
  hc_subtitle(text = "Drag a character to explore the network")

network_comparison <- htmltools::browsable(htmltools::tagList(
  htmltools::tags$meta(
    name = "viewport",
    content = "width=device-width, initial-scale=1"
  ),
  htmltools::tags$style(
    ".layout-comparison { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 1rem; }
     .layout-comparison > div { min-width: 0; }
     @media (max-width: 800px) { .layout-comparison { grid-template-columns: 1fr; } }"
  ),
  htmltools::div(class = "layout-comparison", fixed, native)
))

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(network_comparison)
}
network_comparison
