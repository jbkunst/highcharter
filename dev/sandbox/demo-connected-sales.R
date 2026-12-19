# Run from the checkout after pkgload::load_all(".").
# Source: https://ggplot2.tidyverse.org/reference/txhousing.html
library(highcharter)
library(dplyr)

markets <- c("Houston" = "#256C91", "Dallas" = "#C46635", "Austin" = "#40846A")
monthly <- ggplot2::txhousing |>
  filter(year == 2014, city %in% names(markets)) |>
  select(city, month, sales) |>
  arrange(city, month)

quarterly <- monthly |>
  mutate(quarter = (month - 1L) %/% 3L + 1L) |>
  summarise(sales = sum(sales), .by = c(city, quarter))
annual <- monthly |>
  summarise(sales = sum(sales), .by = city)

# Explicit IDs link each market's series to the matching slice of the pie.
market_chart <- function(data, type, categories) {
  series <- lapply(names(markets), function(city) {
    list(
      id = city,
      name = city,
      color = markets[[city]],
      data = data$sales[data$city == city]
    )
  })
  highchart() |>
    hc_chart(type = type) |>
    hc_add_series_list(series) |>
    hc_xAxis(categories = categories) |>
    hc_yAxis(min = 0, title = list(text = "Home sales")) |>
    hc_tooltip(shared = TRUE, table = TRUE, valueDecimals = 0) |>
    hc_connect("texas-sales", sync = "legend")
}

lines <- market_chart(monthly, "line", month.abb) |>
  hc_title(text = "Monthly home sales in three Texas markets") |>
  hc_subtitle(
    text = "2014 · Select a market in the legend to toggle it in all three charts"
  ) |>
  hc_size(height = 320)

columns <- market_chart(
  arrange(quarterly, quarter),
  "column",
  paste("Q", 1:4)
) |>
  hc_title(text = "Quarterly home sales") |>
  hc_plotOptions(column = list(stacking = "normal")) |>
  hc_legend(enabled = FALSE) |>
  hc_size(height = 270)

shares <- annual |>
  transmute(id = city, name = city, y = sales, color = unname(markets[city]))
pie <- highchart() |>
  hc_add_series(type = "pie", name = "Sales", data = list_parse(shares)) |>
  hc_title(text = "Annual share of the three markets") |>
  hc_tooltip(pointFormat = "{point.y:,.0f} sales ({point.percentage:.1f}%)") |>
  hc_connect("texas-sales", sync = "legend") |>
  hc_size(height = 270)

htmltools::browsable(htmltools::div(
  style = "max-width: 900px; margin: auto;",
  lines,
  columns,
  pie
))
