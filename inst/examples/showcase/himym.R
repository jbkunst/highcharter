library(highcharter)

favorite_bars <- data.frame(
  bar = c(
    "Mclaren's",
    "McGee's",
    "P & G",
    "White Horse Tavern",
    "King Cole Bar"
  ),
  percent = c(30, 28, 27, 12, 3)
)
favorite_pies <- data.frame(
  pie = c(
    "Strawberry Rhubarb",
    "Pumpkin",
    "Lemon Meringue",
    "Blueberry",
    "Key Lime"
  ),
  percent = c(85, 64, 75, 100, 57)
)

chart <- highchart() |>
  # Data
  hc_add_series(
    favorite_pies,
    "column",
    hcaes(
      x = pie,
      y = percent
    ),
    name = "Pie"
  ) |>
  hc_add_series(
    favorite_bars,
    "pie",
    hcaes(
      name = bar,
      y = percent
    ),
    name = "Bars"
  ) |>
  # Options for each type of series
  hc_plotOptions(
    series = list(
      showInLegend = FALSE,
      pointFormat = "{point.y}%",
      colorByPoint = TRUE
    ),
    pie = list(
      center = c("83%", "46%"),
      size = "62%",
      dataLabels = list(enabled = FALSE)
    )
  ) |>
  # Axis
  hc_yAxis(
    width = "64%",
    title = list(text = "percentage of tastiness"),
    labels = list(format = "{value}%"),
    max = 100
  ) |>
  hc_xAxis(
    width = "64%",
    categories = favorite_pies$pie
  ) |>
  # Titles, subtitle, caption and credits
  hc_title(
    text = "How I Met Your Mother: Pie Chart Bar Graph"
  ) |>
  hc_subtitle(
    text = "This is a bar graph describing my favorite pies
    including a pie chart describing my favorite bars"
  ) |>
  hc_caption(
    text = "The values represented are in percentage of tastiness and awesomeness."
  ) |>
  hc_credits(
    enabled = TRUE,
    text = "Source: HIMYM",
    href = "https://www.youtube.com/watch?v=f_J8QU1m0Ng",
    style = list(fontSize = "12px")
  )

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
