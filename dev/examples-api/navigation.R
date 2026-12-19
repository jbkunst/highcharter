# Give each export menu item a larger click target.
highcharts_demo() |>
  hc_exporting(enabled = TRUE) |>
  hc_navigation(
    menuItemStyle = list(fontSize = "14px", padding = "10px 16px")
  )
