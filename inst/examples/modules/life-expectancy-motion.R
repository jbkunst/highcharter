library(highcharter)
library(dplyr)

history <- gapminder::gapminder |>
  group_by(continent, year) |>
  summarise(lifeExp = weighted.mean(lifeExp, pop), .groups = "drop")

years <- sort(unique(history$year))
points <- history |>
  arrange(continent, year) |>
  group_by(name = as.character(continent)) |>
  summarise(y = first(lifeExp), sequence = list(lifeExp), .groups = "drop")

chart <- highchart() |>
  hc_chart(type = "bar", spacingBottom = 88) |>
  hc_title(text = "Longer lives, different trajectories") |>
  hc_subtitle(text = "Population-weighted life expectancy by continent") |>
  hc_xAxis(categories = points$name) |>
  hc_yAxis(
    min = 25,
    max = 85,
    title = list(text = "Life expectancy (years)")
  ) |>
  hc_add_series(
    name = "Life expectancy",
    data = list_parse(points),
    colorByPoint = TRUE
  ) |>
  hc_tooltip(valueDecimals = 1, valueSuffix = " years") |>
  hc_motion(
    labels = as.character(years),
    startIndex = 0,
    magnet = list(step = 1),
    updateInterval = 900
  ) |>
  hc_credits(enabled = TRUE, position = list(y = -65)) |>
  hc_caption(
    text = "Source: Gapminder. The continent means are weighted by population."
  ) |>
  hc_size(height = 460)

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
