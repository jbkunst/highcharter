# Pass a CSV string to Highcharts. The browser reads month names as categories.
solar <- subset(highcharter::monthly_generation, source == "Solar")
csv <- paste(
  c("Month,Solar", sprintf("%s,%.1f", month.abb[solar$month], solar$twh)),
  collapse = "\n"
)

highchart() |>
  hc_chart(type = "column") |>
  hc_title(text = "Monthly solar generation") |>
  hc_xAxis(type = "category") |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_tooltip(valueSuffix = " TWh") |>
  hc_data(csv = csv)
