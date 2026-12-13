library(highcharter)

survey <- data.frame(
  item = c("I read for pleasure", "I discuss books", "I prefer print"),
  strongly_disagree = c(5, 12, 15),
  disagree = c(10, 28, 20),
  neutral = c(15, 20, 30),
  agree = c(40, 30, 20),
  strongly_agree = c(30, 10, 15)
)

chart <- highchart() |>
  hc_chart(type = "bar") |>
  hc_title(text = "How do you feel about reading?") |>
  hc_xAxis(categories = survey$item) |>
  hc_yAxis(
    min = -100,
    max = 100,
    title = list(text = "Share of responses"),
    labels = list(
      formatter = JS("function () { return Math.abs(this.value) + '%'; }")
    )
  ) |>
  hc_plotOptions(series = list(stacking = "normal", borderWidth = 0)) |>
  hc_add_series(
    name = "Strongly disagree",
    data = -survey$strongly_disagree,
    color = "#96422f",
    legendIndex = 0
  ) |>
  hc_add_series(
    name = "Disagree",
    data = -survey$disagree,
    color = "#dc9b82",
    legendIndex = 1
  ) |>
  hc_add_series(
    name = "Strongly agree",
    data = survey$strongly_agree,
    color = "#22685d",
    legendIndex = 4
  ) |>
  hc_add_series(
    name = "Agree",
    data = survey$agree,
    color = "#76b5a4",
    legendIndex = 3
  ) |>
  hc_add_series(
    name = "Neutral",
    id = "neutral",
    data = survey$neutral / 2,
    color = "#c8c8c8",
    legendIndex = 2
  ) |>
  hc_add_series(
    name = "Neutral",
    linkedTo = "neutral",
    data = -survey$neutral / 2,
    color = "#c8c8c8"
  ) |>
  hc_tooltip(
    formatter = JS(
      "function () {
    const share = Math.abs(this.y) * (this.series.name === 'Neutral' ? 2 : 1);
    return this.category + '<br>' + this.series.name + ': ' + share + '%';
  }"
    )
  )

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
