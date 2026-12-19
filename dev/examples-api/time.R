# Place the simulated months on a 2025 calendar. Each month starts at local
# midnight in Santiago, including months with daylight-saving transitions.
solar <- subset(highcharter::monthly_generation, source == "Solar")
zone <- "America/Santiago"
start <- as.POSIXct("2025-01-01 00:00:00", tz = zone)

highchart() |>
  hc_add_series(
    name = "Solar",
    data = solar$twh,
    pointStart = datetime_to_timestamp(start),
    pointIntervalUnit = "month"
  ) |>
  hc_title(text = "Solar generation by reporting month") |>
  hc_subtitle(text = "Month boundaries follow Santiago local time") |>
  hc_xAxis(type = "datetime", labels = list(format = "{value:%b}")) |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_tooltip(xDateFormat = "%e %b %Y, %H:%M", valueSuffix = " TWh") |>
  hc_time(timezone = zone)
