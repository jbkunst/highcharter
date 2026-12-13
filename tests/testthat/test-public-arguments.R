test_that("theme names and objects work at each widget entry point", {
  theme <- hc_theme("carbon")
  for (value in list("carbon", theme)) {
    expect_identical(highchart(theme = value)$x$theme, theme)
    expect_identical(highchartstock(theme = value)$x$theme, theme)
    expect_identical(hc_add_theme(highchart(), theme = value)$x$theme, theme)
  }
  expect_error(highchart(theme = "missing-theme"), "Choose a theme")
})

test_that("row lists support named points and unnamed arrays", {
  data <- data.frame(x = factor(c("a", "b")), y = c(3, NA_real_))
  rows <- list_parse(data = data)
  expect_identical(rows[[2]], list(x = "b", y = NA_real_))
  expect_identical(list_parse(data, keep_names = FALSE), lapply(rows, unname))
  expect_identical(list_parse(data[0, ], keep_names = FALSE), list())
  expect_error(list_parse(data, keep_names = NA))
  expect_false("list_parse2" %in% getNamespaceExports("highcharter"))
})

test_that("named collection and field arguments work together", {
  boxes <- data_to_boxplot(
    iris,
    Petal.Length,
    group = Species,
    series = Species
  )
  chart <- hc_add_series_list(highchart(), series = boxes)
  expect_length(chart$x$hc_opts$series, 3L)
  annotations <- list(list(id = "peak"))
  chart <- hc_add_annotations(chart, annotations = annotations)
  expect_identical(chart$x$hc_opts$annotations, annotations)
  expect_match(as.character(tooltip_chart(data_field = "detail")), "detail")
  expect_error(hcmap("jp", map_source = "invalid"), "arg")
})
