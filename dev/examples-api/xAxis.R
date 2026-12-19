# Mark the boundary between the two halves of the year without obscuring the data.
highcharts_demo() |>
  hc_xAxis(
    plotLines = list(list(
      value = 5.5,
      color = "#526472",
      width = 2,
      dashStyle = "Dash",
      label = list(text = "Second half of the year")
    ))
  )

# Give the monthly values and quarterly averages their own category axes.
solar <- subset(highcharter::monthly_generation, source == "Solar")
quarter <- (solar$month - 1L) %/% 3L + 1L
averages <- as.numeric(tapply(solar$twh, quarter, mean))

highchart() |>
  hc_title(text = "Solar generation by month and quarter") |>
  hc_yAxis(title = list(text = "Generation (TWh per month)")) |>
  hc_xAxis(
    list(id = "month", categories = month.abb),
    list(id = "quarter", categories = paste0("Q", 1:4), opposite = TRUE)
  ) |>
  hc_add_series(
    name = "Quarterly average",
    type = "column",
    data = averages,
    xAxis = "quarter",
    pointPadding = 0,
    groupPadding = 0.04
  ) |>
  hc_add_series(
    name = "Monthly generation",
    type = "spline",
    data = solar$twh,
    xAxis = "month",
    zIndex = 1
  ) |>
  hc_tooltip(valueDecimals = 1, valueSuffix = " TWh per month")
