#' Plot igraph objects using Highcharts
#'
#' @param object An igraph object.
#' @param layout An igraph layout function, used only with `type = "igraph"`.
#' @param type `"igraph"` uses positions calculated in R; `"networkgraph"`
#'   lets Highcharts arrange the network in the browser. Both draw arrows for
#'   directed edges. Edges in opposite directions curve to opposite sides.
#' @details The native networkgraph retains isolated vertices and stores vertex
#'   attributes in each node's `custom` field. Vertex `label` (or `name`) supplies
#'   the displayed name, `color` sets the node color and `size` sets its radius
#'   in pixels. Edge attributes, including `color` and `width`, are retained.
#'   Pass `layoutAlgorithm = list(enableSimulation = TRUE)` for a live simulation.
#'   Customize node tooltips with `tooltip = list(nodeFormat = "{point.name}")`;
#'   `linkFormat` controls edge tooltips.
#' @param ... Additional arguments for the data series
#'    (\url{https://api.highcharts.com/highcharts/series}).
#' @importFrom dplyr left_join select
#' @importFrom stats setNames
#' @importFrom rlang .data
#' @examplesIf requireNamespace("igraph", quietly = TRUE)
#' net <- igraph::make_graph("Zachary")
#' hchart(net, layout = igraph::layout_with_kk)
#' hchart(net, type = "networkgraph")
#' @export
hchart.igraph <- function(
  object,
  ...,
  layout = NULL,
  type = c("igraph", "networkgraph")
) {
  rlang::check_installed("igraph", reason = "to chart an igraph object.")
  type <- match.arg(type)
  if (type == "networkgraph") {
    if (!is.null(layout)) {
      warning(
        "`layout` is ignored for type = 'networkgraph'; use `layoutAlgorithm`.",
        call. = FALSE
      )
    }
    hc <- .hchart_igraph_networkgraph(object, ...)
  } else {
    hc <- .hchart_igraph_layout(object, ..., layout = layout)
  }
  if (igraph::is_directed(object) && igraph::ecount(object) > 0L) {
    ends <- igraph::as_edgelist(object, names = FALSE)
    key <- paste(ends[, 1], ends[, 2])
    reverse <- paste(ends[, 2], ends[, 1])
    # Separate repeated links and bend reciprocal links away from each other.
    lane <- stats::ave(seq_along(key), key, FUN = seq_along) - 1L
    lane <- lane + (reverse %in% key)
    series <- hc$x$hc_opts$series
    if (type == "networkgraph") {
      for (i in seq_along(key)) {
        series[[1]]$data[[i]]$custom$igraphLane <- lane[i]
      }
    } else {
      edges <- which(vapply(
        series,
        function(s) identical(s$linkedTo, "e"),
        logical(1)
      ))
      for (i in seq_along(edges)) {
        series[[edges[i]]]$custom$igraphEdge <- list(
          from = ends[i, 1] - 1L,
          to = ends[i, 2] - 1L,
          lane = lane[i]
        )
      }
    }
    hc$x$hc_opts$series <- series
  }
  hc
}

.hchart_igraph_layout <- function(object, ..., layout = NULL) {
  # data
  if (is.null(layout)) {
    layout <- igraph::layout_nicely
  }
  dfv <- layout(object) |>
    round(5) |>
    data.frame() |>
    tibble::as_tibble() |>
    setNames(c("x", "y"))

  dfvex <- object |>
    igraph::vertex_attr() |>
    data.frame(stringsAsFactors = FALSE) |>
    tibble::as_tibble()

  if (nrow(dfvex) > 0) {
    dfv <- tibble::as_tibble(cbind(dfv, dfvex))
  }

  if (is.null(dfv[["name"]])) {
    dfv <- dfv |> mutate(name = seq(nrow(dfv)))
  }

  names(dfv) <- str_replace_all(names(dfv), "\\.", "_")

  dfe <- object |>
    igraph::as_edgelist() |>
    data.frame(stringsAsFactors = FALSE) |>
    tibble::as_tibble() |>
    setNames(c("from", "to")) |>
    left_join(
      dfv |>
        select("name", "x", "y") |>
        setNames(c("from", "xf", "yf")),
      by = "from"
    ) |>
    left_join(
      dfv |>
        select("name", "x", "y") |>
        setNames(c("to", "xt", "yt")),
      by = "to"
    ) |>
    mutate(linkedTo = "e")

  dfex <- object |>
    igraph::edge_attr() |>
    data.frame(stringsAsFactors = FALSE) |>
    tibble::as_tibble()

  if (nrow(dfex) > 0) {
    dfe <- tibble::as_tibble(cbind(dfe, dfex))
  }

  # Checking opts
  type <- "scatter"

  if ("size" %in% names(dfv)) {
    dfv <- dfv |> rename(z = "size")
    type <- "bubble"
  }

  if ("group" %in% names(dfv)) {
    dfv <- dfv |> rename(groupvar = "group")
  }

  if ("width" %in% names(dfe)) {
    dfe <- dfe |> rename(lineWidth = "width")
  }

  if (!"color" %in% names(dfe)) {
    dfe <- dfe |> mutate("color" = hex_to_rgba("#d3d3d3", 0.5))
  }

  dse <- list_parse(dfe) |>
    map(function(x) {
      x$data <- list(
        list(x = x$xf, y = x$yf),
        list(x = x$xt, y = x$yt)
      )
      x[c("xf", "yf", "xt", "yt")] <- NULL
      x
    })

  vattrs <- setdiff(names(dfv), c("x", "y", "z", "color", "label", "name"))

  tltip_fmt <- tooltip_table(
    str_to_title(str_replace_all(vattrs, "_", " ")),
    sprintf("{point.%s}", vattrs)
  )

  hc <- highchart() |>
    hc_chart(zoomType = "xy", type = "line") |>
    hc_tooltip(
      useHTML = TRUE
    ) |>
    hc_plotOptions(
      line = list(enableMouseTracking = FALSE),
      bubble = list(
        marker = list(fillOpacity = 0.65),
        minSize = 5,
        maxSize = 20
      )
    ) |>
    hc_add_theme(
      hc_theme_merge(
        getOption("highcharter.theme"),
        hc_theme("void", legend = list(enabled = TRUE))
      )
    )

  hc <- hc |>
    hc_add_series(
      data = list_parse(dfv),
      type = type,
      name = "nodes",
      zIndex = 3,
      tooltip = list(
        headerFormat = as.character(tags$small("{point.key}")),
        pointFormat = tltip_fmt
      ),
      ...
    )

  if ("label" %in% names(dfv)) {
    hc <- hc |>
      hc_add_series(
        data = list_parse(dfv |> select("x", "y", "label")),
        type = "scatter",
        name = "labels",
        zIndex = 4,
        marker = list(radius = 0),
        enableMouseTracking = FALSE,
        dataLabels = list(enabled = TRUE, format = "{point.label}")
      )
  }

  hc <- hc |>
    hc_add_series(data = NULL, name = "edges", id = "e") |>
    hc_add_series_list(dse)

  hc
}

.hchart_igraph_networkgraph <- function(object, ...) {
  # Numeric vertex IDs keep connectivity independent of names and labels.
  vertices <- igraph::vertex_attr(object)
  nodes <- lapply(seq_len(igraph::vcount(object)), function(i) {
    attrs <- lapply(vertices, `[[`, i)
    node <- list(id = as.character(i), custom = attrs)
    label <- attrs$label
    if (is.null(label)) {
      label <- attrs$name
    }
    if (is.null(label)) {
      label <- i
    }
    node$name <- as.character(label)
    if (!is.null(attrs$color)) {
      node$color <- attrs$color
    }
    if (!is.null(attrs$size)) {
      node$marker <- list(radius = attrs$size)
    }
    node
  })
  endpoints <- igraph::as_edgelist(object, names = FALSE)
  edges <- igraph::edge_attr(object)
  links <- lapply(seq_len(nrow(endpoints)), function(i) {
    link <- lapply(edges, `[[`, i)
    link$from <- as.character(endpoints[i, 1])
    link$to <- as.character(endpoints[i, 2])
    link
  })
  series <- .merge_options(
    list(
      type = "networkgraph",
      data = links,
      nodes = nodes,
      dataLabels = list(
        enabled = TRUE,
        format = "{point.name}",
        linkFormat = "",
        style = list(fontWeight = "normal", textOutline = "none")
      ),
      tooltip = list(
        headerFormat = "",
        nodeFormat = "{point.name}",
        linkFormat = "{point.fromNode.name} - {point.toNode.name}"
      )
    ),
    list(...)
  )
  highchart() |>
    hc_legend(enabled = FALSE) |>
    hc_add_series_list(list(series))
}
