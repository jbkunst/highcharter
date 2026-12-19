# Open the chart menu to download the image or the underlying generation data.
highcharts_demo() |>
  hc_exporting(
    enabled = TRUE,
    filename = "monthly-electricity-generation",
    buttons = list(
      contextButton = list(menuItems = c("downloadPNG", "downloadCSV"))
    )
  )
