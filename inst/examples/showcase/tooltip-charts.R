library(dplyr)
library(purrr)
library(highcharter)

gp <- gapminder::gapminder |>
  arrange(desc(year)) |>
  distinct(country, .keep_all = TRUE)

gp2 <- gapminder::gapminder |>
  select(country, x = year, y = pop) |>
  group_nest(country, .key = "ttdata") |>
  mutate(ttdata = map(ttdata, list_parse))

gptot <- left_join(gp, gp2, by = "country")

tooltip_population <- hchart(
  gptot,
  "point",
  hcaes(lifeExp, gdpPercap, name = country, size = pop, group = continent)
) |>
  hc_yAxis(type = "logarithmic") |>
  hc_tooltip(
    useHTML = TRUE,
    headerFormat = "<b>{point.key}</b>",
    pointFormatter = tooltip_chart(
      data_field = "ttdata",
      hc_opts = list(
        series = list(list(name = "point.name")),
        tooltip = list(
          headerFormat = "{point.x}<br>",
          pointFormat = "{series.name}: {point.y:,.0f}"
        )
      )
    )
  )

donutdata <- gp |>
  group_by(continent) |>
  summarise(pop = sum(as.double(pop)), .groups = "drop")

donutdata2 <- gp |>
  select(continent, name = country, x = lifeExp, y = gdpPercap) |>
  group_nest(continent, .key = "ttdata") |>
  mutate(ttdata = map(ttdata, list_parse)) |>
  left_join(donutdata, by = "continent")

tooltip_donut <- hchart(
  donutdata2,
  "pie",
  hcaes(name = continent, y = pop),
  name = "Population share",
  innerSize = "78%"
) |>
  hc_tooltip(
    useHTML = TRUE,
    headerFormat = "<b>{point.key}</b>",
    pointFormatter = tooltip_chart(
      data_field = "ttdata",
      hc_opts = list(
        chart = list(type = "scatter"),
        series = list(list(name = "point.name")),
        tooltip = list(
          headerFormat = "<b>{point.name}</b><br>",
          pointFormat = "Life expectancy: {point.x:.1f} years<br>GDP per capita: ${point.y:,.0f}"
        ),
        credits = list(enabled = FALSE),
        plotOptions = list(scatter = list(marker = list(radius = 2)))
      ),
      width = 200,
      height = 150
    ),
    positioner = JS(
      "function (width, height) {
      const chart = this.chart, center = chart.series[0].center;
      return {
        x: chart.plotLeft + center[0] - width / 2,
        y: chart.plotTop + center[1] - height / 2
      };
    }"
    ),
    shadow = FALSE,
    borderWidth = 0,
    backgroundColor = "transparent",
    hideDelay = 1000
  )

tooltip_charts <- htmltools::browsable(htmltools::tagList(
  tooltip_population,
  tooltip_donut
))
if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(tooltip_charts)
}
tooltip_charts
