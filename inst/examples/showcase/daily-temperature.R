library(highcharter)

santiago <- subset(city_weather, city == "Santiago")

chart <- hchart(
  santiago,
  type = "columnrange",
  hcaes(x = date, low = temp_min, high = temp_max, color = temp_mean)
) |>
  hc_chart(polar = TRUE) |>
  hc_yAxis(
    title = list(text = NULL),
    labels = list(format = "{value} °C"),
    showFirstLabel = FALSE
  ) |>
  hc_xAxis(
    title = list(text = NULL),
    gridLineWidth = 0.5,
    labels = list(format = "{value:%b}")
  ) |>
  hc_tooltip(
    headerFormat = "<b>{point.x:%e %B %Y}</b><br>",
    pointFormat = "Min: {point.low} °C<br>Mean: {point.temp_mean} °C<br>Max: {point.high} °C"
  ) |>
  hc_title(text = "Daily temperature range in Santiago, 2025") |>
  hc_subtitle(text = "ERA5 reanalysis via Open-Meteo") |>
  hc_size(
    height = 600
  )

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
