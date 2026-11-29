test_that("native trees preserve topology without forcing merge-height positions", {
  fit <- hclust(dist(USArrests[1:8, ]))
  dend <- as.dendrogram(fit)
  original <- hchart(fit)$x$hc_opts
  native <- hchart(fit, type = "treegraph")$x$hc_opts
  expect_equal(native, hchart(dend, type = "treegraph")$x$hc_opts)
  nodes <- native$series[[1]]$data
  expect_equal(
    lapply(nodes, `[[`, "parent"),
    lapply(original$series[[1]]$data, `[[`, "parent")
  )
  expect_equal(
    lapply(nodes, `[[`, "name"),
    lapply(original$series[[1]]$data, `[[`, "name")
  )
  expect_true(all(vapply(
    nodes,
    function(node) is.null(node$x),
    logical(1)
  )))
  expect_equal(
    vapply(nodes, function(node) node$custom$height, numeric(1)),
    vapply(original$series[[1]]$data, `[[`, numeric(1), "x")
  )
  expect_true(native$chart$inverted)
  tips <- Filter(function(node) node$custom$members == 1L, nodes)
  expect_length(unique(vapply(tips, `[[`, integer(1), "level")), 1)
  expect_equal(native$series[[1]]$link$type, "orthogonal")
  expect_error(hchart(fit, type = "unknown"), "arg")
  expect_equal(
    hchart(
      fit,
      type = "treegraph",
      marker = list(radius = 7)
    )$x$hc_opts$series[[1]]$marker$radius,
    7
  )
})

test_that("native networks preserve identities, isolates and attributes", {
  skip_if_not_installed("igraph")
  net <- igraph::make_empty_graph(4, directed = TRUE)
  net <- igraph::add_edges(net, c(1, 2, 2, 3))
  net <- igraph::set_vertex_attr(net, "name", value = c("a", "b", "c", "alone"))
  net <- igraph::set_vertex_attr(
    net,
    "label",
    value = c("Same", "Same", "Third", "Isolate")
  )
  net <- igraph::set_vertex_attr(net, "color", value = rep("#123456", 4))
  net <- igraph::set_vertex_attr(net, "size", value = 4:7)
  net <- igraph::set_vertex_attr(net, "score", value = 11:14)
  net <- igraph::set_edge_attr(net, "width", value = c(2, 3))
  series <- hchart(net, type = "networkgraph")$x$hc_opts$series[[1]]
  expect_equal(series$type, "networkgraph")
  expect_equal(series$tooltip$nodeFormat, "{point.name}")
  expect_length(series$nodes, 4)
  expect_equal(
    vapply(series$nodes, `[[`, character(1), "id"),
    as.character(1:4)
  )
  expect_equal(series$nodes[[4]]$name, "Isolate")
  expect_equal(series$nodes[[4]]$custom$score, 14L)
  expect_equal(series$nodes[[4]]$marker$radius, 7L)
  expect_equal(series$nodes[[4]]$color, "#123456")
  expect_equal(series$data[[1]]$from, "1")
  expect_equal(series$data[[1]]$to, "2")
  expect_equal(series$data[[2]]$width, 3)
  expect_warning(
    hchart(net, type = "networkgraph", layout = function(x) {
      stop("must not run")
    }),
    "ignored"
  )
  expect_length(
    hchart(
      igraph::make_empty_graph(0),
      type = "networkgraph"
    )$x$hc_opts$series[[1]]$nodes,
    0
  )
  expect_equal(
    hchart(
      net,
      type = "networkgraph",
      layoutAlgorithm = list(enableSimulation = TRUE)
    )$x$hc_opts$series[[1]]$layoutAlgorithm$enableSimulation,
    TRUE
  )
  unnamed <- hchart(
    igraph::make_ring(3),
    type = "networkgraph"
  )$x$hc_opts$series[[1]]
  expect_equal(
    vapply(unnamed$nodes, `[[`, character(1), "name"),
    as.character(1:3)
  )
})
