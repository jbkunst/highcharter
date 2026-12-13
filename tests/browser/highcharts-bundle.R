# Install this checkout, then run from the repository root:
# Rscript tests/browser/highcharts-bundle.R dev/highcharts-bundle/preview/v13
library(highcharter)
library(htmltools)
library(chromote)

args <- commandArgs(trailingOnly = TRUE)
destination <- if (length(args)) args[[1L]] else tempfile("highcharts-bundle-")
dir.create(destination, recursive = TRUE, showWarnings = FALSE)
destination <- normalizePath(destination, winslash = "/")

chart <- function(id, ...) {
  highchart(elementId = id, height = 320, ...) |>
    hc_chart(animation = FALSE) |>
    hc_plotOptions(series = list(animation = FALSE)) |>
    hc_title(text = id)
}
linked <- function(id, group = "linked") {
  chart(id) |>
    hc_add_series(data = c(2, 4, 3, 5, 4, 6, 5, 7), id = "a", name = "A") |>
    hc_add_series(data = c(3, 5, 4, 6, 5, 7, 6, 8), id = "b", name = "B") |>
    hc_tooltip(shared = TRUE, table = TRUE) |>
    hc_legend(useHTML = TRUE) |>
    hc_connect(group, sync = c("hover", "zoom", "legend")) |>
    hc_exporting(enabled = TRUE, fallbackToExportServer = FALSE)
}
sorted <- chart("sorted") |>
  hc_xAxis(type = "category") |>
  hc_add_series(
    type = "bar",
    data = list(
      list(name = "Low", y = 1),
      list(name = "High", y = 3),
      list(name = "Middle", y = 2)
    ),
    dataSorting = list(enabled = TRUE)
  )
gauge <- chart("gauge") |>
  hc_yAxis(min = 0, max = 100) |>
  hc_add_series(type = "gauge", data = 65)
solid <- chart("solid") |>
  hc_yAxis(min = 0, max = 100) |>
  hc_add_series(
    type = "solidgauge",
    data = 70,
    radius = "100%",
    innerRadius = "60%",
    dataLabels = list(useHTML = TRUE, format = "<strong>{y}</strong>")
  ) |>
  hc_add_series(type = "solidgauge", data = 35, radius = 40, innerRadius = 20)
polar <- chart("polar") |>
  hc_chart(polar = TRUE) |>
  hc_add_series(data = c(2, 5, 3, 4, 2))
html <- chart("html") |>
  hc_add_series(
    type = "treemap",
    data = list(list(name = "HTML label", value = 4)),
    dataLabels = list(
      enabled = TRUE,
      useHTML = TRUE,
      format = "<strong>{point.name}</strong><br>second line"
    )
  ) |>
  hc_exporting(enabled = TRUE, allowHTML = TRUE, fallbackToExportServer = FALSE)
tools <- highchartstock(elementId = "tools", height = 420) |>
  hc_add_series(AirPassengers, id = "passengers") |>
  hc_exporting(enabled = TRUE, fallbackToExportServer = FALSE)

# The base page proves sorting does not depend on loading the Stock Tools addon.
# The mixed page exercises the same options with addon defaults present.
for (addon in c(FALSE, TRUE)) {
  page <- if (addon) "mixed" else "base"
  save_html(
    tagList(
      tags$style(
        "body { margin: 12px; font-family: sans-serif; }
        .grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); }
        .html-widget { min-width: 0; }"
      ),
      tags$button(id = "before", "Before charts"),
      tags$div(
        class = "grid",
        linked("first"),
        linked("second"),
        sorted,
        gauge,
        solid,
        polar,
        html,
        linked("isolated", "separate")
      ),
      if (addon) tools
    ),
    file.path(destination, paste0(page, ".html"))
  )
}

run_checks <- function() {
  browser <- ChromoteSession$new()
  on.exit(browser$close(), add = TRUE)
  errors <- character()
  browser$Runtime$enable()
  browser$Runtime$exceptionThrown(function(event) {
    errors <<- c(errors, event$exceptionDetails$exception$description)
  })
  evaluate <- function(code) {
    result <- browser$Runtime$evaluate(
      code,
      awaitPromise = TRUE,
      returnByValue = TRUE,
      userGesture = TRUE
    )
    if (!is.null(result$exceptionDetails)) {
      stop(result$exceptionDetails$exception$description)
    }
    result$result$value
  }
  version <- jsonlite::read_json(
    "dev/highcharts-bundle/package.json"
  )$devDependencies$highcharts
  checks <- paste0(
    "window.expectedHighchartsVersion = ",
    jsonlite::toJSON(version, auto_unbox = TRUE),
    ";\n",
    paste(readLines("tests/browser/highcharts-bundle.js"), collapse = "\n")
  )
  browser$Emulation$setDeviceMetricsOverride(
    width = 1280L,
    height = 1000L,
    deviceScaleFactor = 1,
    mobile = FALSE
  )
  downloads <- tempfile("highcharts-downloads-")
  dir.create(downloads)
  browser$parent$Browser$setDownloadBehavior(
    behavior = "allow",
    downloadPath = normalizePath(downloads)
  )
  for (page in c("base", "mixed")) {
    url <- paste0("file:///", destination, "/", page, ".html")
    browser$Page$navigate(url)
    evaluate(
      paste0(
        "new Promise((resolve, reject) => {
      const deadline = Date.now() + 10000;
      const timer = setInterval(() => {
        if (location.href === ",
        jsonlite::toJSON(url, auto_unbox = TRUE),
        " &&
            document.readyState === 'complete' &&
            window.HighcharterWidget?.getChart('isolated')?.hasRendered) {
          clearInterval(timer); resolve(true);
        } else if (Date.now() > deadline) {
          clearInterval(timer); reject(Error('Widgets did not render'));
        }
      }, 20);
    })"
      )
    )
    result <- evaluate(checks)
    exported <- file.path(downloads, paste0(page, "-export.png"))
    for (attempt in seq_len(50L)) {
      if (file.exists(exported)) {
        break
      }
      Sys.sleep(0.1)
    }
    stopifnot(file.exists(exported), file.info(exported)$size > 1000)
    stopifnot(identical(
      readBin(exported, "raw", 8L),
      as.raw(c(137, 80, 78, 71, 13, 10, 26, 10))
    ))
    file.copy(exported, destination, overwrite = TRUE)
    message(page, ": ", result, "; PNG download verified")

    # Use Chrome keyboard events, not calls to Highcharts' keyboard handlers.
    evaluate("document.getElementById('before').focus()")
    for (key in c("Tab", "ArrowRight")) {
      keycode <- if (key == "Tab") 9L else 39L
      browser$Input$dispatchKeyEvent(
        type = "keyDown",
        key = key,
        code = key,
        windowsVirtualKeyCode = keycode
      )
      browser$Input$dispatchKeyEvent(
        type = "keyUp",
        key = key,
        code = key,
        windowsVirtualKeyCode = keycode
      )
    }
    stopifnot(isTRUE(evaluate(
      "(() => {
      const c = HighcharterWidget.getChart('first');
      return c.renderTo.contains(document.activeElement) && c.highlightedPoint?.x === 1;
    })()"
    )))
    message(page, ": keyboard focus and arrow navigation passed")
    browser$screenshot(filename = file.path(destination, paste0(page, ".png")))
  }
  stopifnot(length(errors) == 0L)
  message("No uncaught browser errors. Artifacts: ", destination)
}
run_checks()
