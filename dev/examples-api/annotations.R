hydro <- subset(highcharter::monthly_generation, source == "Hydro")
peak <- hydro[which.max(hydro$twh), ]

highcharts_demo() |>
  hc_annotations(list(
    labels = list(list(
      point = list(
        xAxis = 0,
        yAxis = 0,
        x = peak$month - 1L,
        y = peak$twh
      ),
      format = "Hydro peak: {y:.1f} TWh",
      y = -14
    ))
  ))
