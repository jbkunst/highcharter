# Ember, Monthly Electricity Data (CC BY 4.0). World estimate, 2024, in TWh.
# https://ember-energy.org/data/monthly-electricity-data/
# Original CSV: https://files.ember-energy.org/public-downloads/generation/outputs/release_generation_monthly_global.csv
# Filter: Area = World; Date in 2024; Electricity source = Hydro, Wind or Solar.
library(highcharter)
library(dplyr)

generation <- tibble::tibble(
  month = 1:12,
  Hydro = c(
    336.005,
    311.555,
    333.478,
    336.364,
    389.987,
    415.160,
    452.101,
    430.985,
    363.854,
    346.515,
    311.634,
    325.440
  ),
  Wind = c(
    221.160,
    222.425,
    228.816,
    219.544,
    195.581,
    186.227,
    181.008,
    164.105,
    190.728,
    214.766,
    221.022,
    250.395
  ),
  Solar = c(
    118.031,
    134.085,
    173.632,
    188.459,
    216.821,
    215.666,
    221.689,
    228.306,
    194.459,
    180.920,
    152.076,
    150.735
  )
) |>
  tidyr::pivot_longer(-month, names_to = "source", values_to = "twh")

colors <- c(Hydro = "#286AA3", Wind = "#16816F", Solar = "#CA720D")

by_source <- function(data, type, categories) {
  series <- lapply(names(colors), function(source) {
    list(
      id = source,
      name = source,
      color = colors[[source]],
      data = data$twh[data$source == source]
    )
  })
  highchart() |>
    hc_chart(type = type) |>
    hc_add_series_list(series) |>
    hc_xAxis(categories = categories, title = list(text = NULL)) |>
    hc_tooltip(
      shared = TRUE,
      table = TRUE,
      valueDecimals = 1,
      valueSuffix = " TWh"
    ) |>
    hc_connect("electricity", sync = "legend")
}

monthly <- by_source(generation, "spline", month.abb) |>
  hc_yAxis(min = 0, title = list(text = "Generation (TWh)")) |>
  hc_title(text = "Hydro, wind and solar around the world") |>
  hc_subtitle(text = "Estimated monthly electricity generation in 2024 · Ember")

quarterly <- generation |>
  mutate(quarter = (month - 1L) %/% 3L) |>
  summarise(twh = sum(twh), .by = c(source, quarter)) |>
  arrange(quarter) |>
  by_source("column", paste("Q", 1:4)) |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_title(text = "Quarterly generation") |>
  hc_plotOptions(column = list(stacking = "normal")) |>
  hc_legend(enabled = FALSE)

annual <- generation |>
  summarise(y = sum(twh), .by = source) |>
  transmute(id = source, name = source, y, color = unname(colors[source]))

pie <- highchart() |>
  hc_add_series(type = "pie", name = "Generation", data = list_parse(annual)) |>
  hc_title(text = "Annual share among these three sources") |>
  hc_tooltip(pointFormat = "{point.y:,.1f} TWh ({point.percentage:.1f}%)") |>
  hc_connect("electricity", sync = "legend")

htmltools::browsable(htmltools::div(
  style = "max-width: 900px; margin: auto;",
  monthly |> hc_size(height = 320),
  quarterly |> hc_size(height = 275),
  pie |> hc_size(height = 270)
))
