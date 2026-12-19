library(highcharter)
library(dplyr)

wdi <- read.csv(system.file("extdata/wdi-home.csv.gz", package = "highcharter"))
indicators <- c(
  "NY.GDP.PCAP.PP.KD" = "income",
  "SP.DYN.LE00.IN" = "life",
  "SP.POP.TOTL" = "population",
  "SP.URB.TOTL.IN.ZS" = "urban"
)
countries <- wdi |>
  filter(
    year == 2023,
    iso3 %in% c("KEN", "BRA", "CHL", "JPN"),
    indicator %in% names(indicators)
  ) |>
  transmute(country = name, indicator = unname(indicators[indicator]), value) |>
  tidyr::pivot_wider(names_from = indicator, values_from = value)

chart <- hchart(
  countries,
  "scatter",
  hcaes(x = income, y = life, id = country),
  marker = list(enabled = FALSE),
  dataLabels = list(enabled = TRUE, format = "{point.id}", y = 34),
  enableMouseTracking = FALSE
) |>
  hc_title(text = "Income and life expectancy, 2023") |>
  hc_subtitle(
    text = "Pie area shows population. Teal is urban and gold is rural."
  ) |>
  hc_xAxis(
    min = 0,
    max = 55000,
    title = list(text = "GDP per person (2021 international $ at PPP)")
  ) |>
  hc_yAxis(title = list(text = "Life expectancy (years)")) |>
  hc_plotOptions(
    pie = list(
      borderRadius = 0,
      colors = c("#117a75", "#e7b45b"),
      dataLabels = list(enabled = FALSE)
    )
  ) |>
  hc_legend(enabled = FALSE) |>
  hc_tooltip(
    headerFormat = "<b>{series.name}</b><br/>Population: {series.options.custom.population:,.0f}<br/>",
    pointFormat = "{point.name}: {point.y:.1f}%"
  ) |>
  hc_caption(text = "Source: World Bank, World Development Indicators.")

for (i in seq_len(nrow(countries))) {
  row <- countries[i, ]
  chart <- hc_add_series(
    chart,
    type = "pie",
    name = row$country,
    onPoint = list(id = row$country),
    size = 52 * sqrt(row$population / max(countries$population)),
    custom = list(population = row$population),
    data = list(
      list(name = "Urban", y = row$urban),
      list(name = "Rural", y = 100 - row$urban)
    )
  )
}

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
