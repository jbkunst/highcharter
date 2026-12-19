# Give the empty state a specific message instead of a generic "No data".
highchart(
  hc_opts = list(
    lang = list(noData = "No generation data for this period.")
  )
) |>
  hc_title(text = "Monthly electricity generation") |>
  hc_noData(style = list(color = "#526472", fontSize = "16px"))
