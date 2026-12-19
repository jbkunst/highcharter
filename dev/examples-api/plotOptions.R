# How much electricity do the three sources generate together each month?
# The height of each stacked column gives the total; its segments show the mix.
highcharts_demo() |>
  hc_chart(type = "column") |>
  hc_plotOptions(column = list(stacking = "normal"))

# For a printed report, put the latest available reading on each curve.
generation <- highcharter::monthly_generation |>
  dplyr::arrange(source, month) |>
  dplyr::group_by(source) |>
  dplyr::mutate(labelLast = month %in% tail(month[!is.na(twh)], 1)) |>
  dplyr::ungroup()

hchart(generation, "spline", hcaes(x = month - 1L, y = twh, group = source)) |>
  hc_title(text = "Latest monthly generation by source") |>
  hc_xAxis(categories = month.abb, title = list(text = NULL)) |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_plotOptions(
    spline = list(
      marker = list(enabled = FALSE),
      dataLabels = list(
        enabled = TRUE,
        filter = list(property = "labelLast", operator = "==", value = TRUE),
        format = "{series.name}: {point.y:.1f} TWh"
      )
    )
  ) |>
  hc_tooltip(
    shared = TRUE,
    table = TRUE,
    valueDecimals = 1,
    valueSuffix = " TWh"
  )
