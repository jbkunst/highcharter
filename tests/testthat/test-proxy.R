local_proxy_session <- function() {
  messages <- list()
  session <- list(
    sendCustomMessage = function(type, message) {
      messages[[length(messages) + 1]] <<- list(type = type, message = message)
    }
  )
  list(
    session = session,
    messages = function() messages
  )
}

test_that("empty series and point selections send no proxy messages", {
  capture <- local_proxy_session()
  proxy <- highchartProxy("chart", capture$session)
  empty <- data.frame(x = numeric(), y = numeric())

  result <- proxy |>
    hcpxy_add_series(empty, type = "line", mapping = hcaes(x, y)) |>
    hcpxy_remove_series(character()) |>
    hcpxy_update_series(character(), visible = FALSE) |>
    hcpxy_update_point("sales", integer(), y = 5)

  expect_identical(result, proxy)
  expect_length(capture$messages(), 0)
})

test_that("prepared point colors survive chart creation and proxy updates", {
  rows <- data.frame(
    x = 1:2,
    y = 3:4,
    id = c("a", "b"),
    color = c("#377EB8", "red")
  )
  rows$custom <- list(list(label = "First"), list(label = "Second"))
  points <- list_parse(rows)
  chart <- hchart(rows, "line")
  added <- hc_add_series(highchart(), rows, "line")
  expect_identical(chart$x$hc_opts$series[[1]]$data, points)
  expect_identical(added$x$hc_opts$series[[1]]$data, points)

  capture <- local_proxy_session()
  highchartProxy("chart", capture$session) |>
    hcpxy_add_series(rows, type = "line") |>
    hcpxy_set_data(type = "line", data = rows)
  messages <- capture$messages()
  expect_identical(messages[[1]]$message$series$data, points)
  expect_identical(messages[[2]]$message$data, points)

  mapped <- hchart(rows, "line", hcaes(x, y))
  names(rows)[names(rows) == "color"] <- "colorv"
  expect_identical(mapped$x$hc_opts$series[[1]]$data, list_parse(rows))
})

test_that("hcpxy_set_data can target a series by ID", {
  capture <- local_proxy_session()
  proxy <- highchartProxy("stock", capture$session)

  result <- suppressWarnings(
    hcpxy_set_data(
      proxy,
      type = "line",
      data = data.frame(x = 1:2, y = 3:4),
      mapping = hcaes(x, y),
      id = "price"
    )
  )

  expect_identical(result, proxy)
  messages <- capture$messages()
  expect_length(messages, 1)
  expect_identical(messages[[1]]$type, "setData")
  expect_identical(messages[[1]]$message$idSeries, "price")
  expect_identical(messages[[1]]$message$serie, 0)
})

test_that("hcpxy_set_data keeps position fallback", {
  capture <- local_proxy_session()
  proxy <- highchartProxy("chart", capture$session)

  suppressWarnings(
    hcpxy_set_data(
      proxy,
      type = "line",
      data = data.frame(x = 1:2, y = 3:4),
      mapping = hcaes(x, y)
    )
  )

  expect_null(capture$messages()[[1]]$message$idSeries)
  expect_error(
    suppressWarnings(
      hcpxy_set_data(
        proxy,
        type = "line",
        data = data.frame(x = 1:2, y = 3:4),
        mapping = hcaes(x, y),
        id = c("one", "two")
      )
    )
  )
})

test_that("hcpxy_set_extremes sends numeric and date ranges", {
  capture <- local_proxy_session()
  proxy <- highchartProxy("stock", capture$session)
  from <- as.Date("2026-01-01")
  to <- as.Date("2026-02-01")

  result <- hcpxy_set_extremes(
    proxy,
    from,
    to,
    axis = "dates",
    animation = FALSE
  )

  expect_identical(result, proxy)
  message <- capture$messages()[[1]]
  expect_identical(message$type, "setExtremes")
  expect_identical(message$message$axis, "dates")
  expect_identical(message$message$min, datetime_to_timestamp(from))
  expect_identical(message$message$max, datetime_to_timestamp(to))
  expect_false(message$message$animation)
})

test_that("hcpxy_set_extremes can reset the first x axis", {
  capture <- local_proxy_session()
  proxy <- highchartProxy("chart", capture$session)

  hcpxy_set_extremes(proxy)

  message <- capture$messages()[[1]]$message
  expect_identical(message$axis, 0)
  expect_null(message$min)
  expect_null(message$max)
  expect_error(hcpxy_set_extremes(proxy, axis = -1))
})

test_that("mapped proxy updates follow chart series and handle empty data", {
  capture <- local_proxy_session()
  proxy <- highchartProxy("chart", capture$session)
  df <- data.frame(x = 1:3, v = c(2, NA, 5), team = c("B", "A", "B"))
  mapping <- (function(k) hcaes(x, v * k, group = team))(10)
  series <- hchart(df, "line", mapping)$x$hc_opts$series

  hcpxy_set_data(proxy, "line", df, mapping, id = c("a", "b"))
  messages <- lapply(capture$messages(), "[[", "message")
  expect_identical(lapply(messages, "[[", "data"), lapply(series, "[[", "data"))
  expect_identical(vapply(messages, "[[", "", "idSeries"), c("a", "b"))
  hcpxy_set_data(proxy, "line", df[0, ], mapping)
  expect_length(capture$messages(), 2)
})

test_that("proxy updates reject unnamed options before sending a message", {
  capture <- local_proxy_session()
  proxy <- highchartProxy("sales", capture$session)
  expect_error(hcpxy_update(proxy, "red"), "Name each option in hcpxy_update")
  expect_error(hcpxy_update_series(proxy, "units", "red"), "Name each option")
  expect_error(hcpxy_update_point(proxy, "units", 0, "red"), "Name each option")
  expect_length(capture$messages(), 0)
})

test_that("point operations send the series ID and zero-based point indices", {
  capture <- local_proxy_session()
  proxy <- highchartProxy("chart", capture$session)
  hcpxy_add_point(proxy, series_id = "sales", point = list(y = 9))
  hcpxy_update_point(proxy, series_id = "sales", point_index = 0:1, y = 7)
  hcpxy_remove_point(proxy, series_id = "sales", point_index = 0L)
  messages <- capture$messages()
  expect_identical(
    vapply(messages, function(m) m$message$idSeries, ""),
    rep("sales", 4)
  )
  expect_identical(messages[[2]]$message$idPoint, 0L)
  expect_identical(messages[[3]]$message$idPoint, 1L)
  expect_identical(messages[[4]]$message$i, 0L)
})
