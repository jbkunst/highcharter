# Run from the checkout with Rscript tests/browser/directed-igraph.R.
pkgload::load_all(".", quiet = TRUE)
library(igraph)

edges <- data.frame(from = c("A", "B", "B", "A"), to = c("B", "A", "C", "A"))
directed <- graph_from_data_frame(edges, directed = TRUE)
undirected <- graph_from_data_frame(edges[2:3, ], directed = FALSE)
charts <- function(g) {
  list(
    hchart(g, layout = layout_in_circle, marker = list(radius = 9)),
    hchart(
      g,
      type = "networkgraph",
      marker = list(radius = 9),
      layoutAlgorithm = list(enableSimulation = TRUE)
    )
  )
}

widgets <- c(charts(directed), charts(undirected))
page <- file.path(tempdir(), "directed-igraph.html")
htmltools::save_html(
  htmltools::tagList(lapply(widgets, hc_size, height = 220)),
  page
)
browser <- chromote::ChromoteSession$new()
browser$Page$navigate(paste0(
  "file:///",
  sub("^/", "", normalizePath(page, winslash = "/"))
))
evaluate <- function(js) {
  result <- browser$Runtime$evaluate(js, returnByValue = TRUE)
  if (!is.null(result$exceptionDetails)) {
    stop(result$result$description)
  }
  result$result$value
}
for (i in seq_len(100)) {
  if (
    isTRUE(evaluate("window.Highcharts?.charts.filter(Boolean).length === 4"))
  ) {
    break
  }
  Sys.sleep(0.1)
}

# Inspect the rendered paths. The tip must meet the destination node's rim.
check <- "(() => Highcharts.charts.filter(Boolean).map((chart, index) => {
  const series = chart.series[0], native = series.type === 'networkgraph';
  const links = native ? series.data : chart.series.filter(s => s.options.linkedTo === 'e');
  return links.map((link, i) => {
    const graphic = native ? link.graphic : link.graph;
    const d = graphic.element.getAttribute('d');
    const moves = d.match(/M/g).length;
    if (index >= 2) {
      if (moves !== 1) throw Error('Arrow on an undirected edge');
      return d;
    }
    const target = native ? link.toNode : series.data[link.options.custom.igraphEdge.to];
    const tip = d.split('M')[2]?.trim().split(' ');
    if (moves !== 2 || tip[2] !== 'L') throw Error('Missing arrowhead: ' + d);
    const distance = Math.hypot(Number(tip[3]) - target.plotX, Number(tip[4]) - target.plotY);
    if (Math.abs(distance - 9) > 1) throw Error('Arrow misses its target: ' + distance);
    if (i < 2 && !d.includes('Q')) throw Error('Missing reciprocal curve');
    if (i === 3 && !d.includes('C')) throw Error('Missing self-loop');
    return d;
  });
}))()"
Sys.sleep(1)
initial <- evaluate(check)
stopifnot(identical(lengths(initial), c(4L, 4L, 2L, 2L)))
browser$Emulation$setDeviceMetricsOverride(
  width = 600L,
  height = 1000L,
  deviceScaleFactor = 1,
  mobile = FALSE
)
Sys.sleep(0.8)
resized <- evaluate(check)
stopifnot(!identical(initial[[1]], resized[[1]]))

position <- evaluate(
  "(() => {
  const chart = Highcharts.charts[1];
  const box = chart.series[0].nodes[1].graphic.element.getBoundingClientRect();
  return [box.x + box.width / 2, box.y + box.height / 2];
})()"
)
mouse <- function(type, offset, buttons) {
  browser$Input$dispatchMouseEvent(
    type = type,
    x = position[[1]] + offset,
    y = position[[2]],
    button = "left",
    buttons = buttons,
    clickCount = 1L
  )
}
mouse("mousePressed", 0, 1L)
for (i in seq(5, 50, 5)) {
  mouse("mouseMoved", i, 1L)
}
mouse("mouseReleased", 50, 0L)
Sys.sleep(1)
dragged <- evaluate(check)
stopifnot(!identical(resized[[2]], dragged[[2]]))
browser$close()
