# Run after library(highcharter), or pkgload::load_all(".") in the checkout.
library(highcharter)

## ---- datawrapper-line ----
passengers <- data.frame(
  date = seq(as.Date("1949-01-01"), by = "month", length.out = 144),
  passengers = as.numeric(datasets::AirPassengers)
)

# Keep the data, series color, range and height identical in both previews.
passenger_chart <- hchart(
  passengers,
  type = "line",
  mapping = hcaes(x = date, y = passengers),
  color = "#4D869B",
  name = "Passengers"
) |>
  hc_chart(animation = FALSE) |>
  hc_plotOptions(series = list(animation = FALSE)) |>
  hc_size(height = 360) |>
  hc_title(text = "International air travel") |>
  hc_subtitle(text = "Monthly passengers, thousands · 1949–1960") |>
  hc_xAxis(title = list(text = "")) |>
  hc_yAxis(min = 100, max = 700, title = list(text = "")) |>
  hc_tooltip(xDateFormat = "%B %Y", valueSuffix = " thousand") |>
  hc_caption(text = "Source: R datasets::AirPassengers.")

datawrapper_before <- passenger_chart |> hc_add_theme("smpl")
datawrapper_line <- passenger_chart |> hc_add_theme("datawrapper")

## ---- datawrapper-area ----
seatbelts <- window(datasets::Seatbelts, start = c(1979, 1), end = c(1984, 12))
seatbelts <- data.frame(
  date = rep(seq(as.Date("1979-01-01"), by = "month", length.out = 72), 3),
  casualties = as.vector(seatbelts[, c("drivers", "front", "rear")]),
  occupants = factor(
    rep(c("Drivers", "Front seat", "Rear seat"), each = 72),
    levels = c("Drivers", "Front seat", "Rear seat")
  )
)

datawrapper_area <- hchart(
  seatbelts,
  type = "area",
  mapping = hcaes(x = date, y = casualties, group = occupants)
) |>
  hc_add_theme("datawrapper") |>
  hc_chart(animation = FALSE) |>
  hc_size(height = 400) |>
  hc_title(text = "Road casualties in Great Britain") |>
  hc_subtitle(
    text = "People killed or seriously injured per month · 1979–1984"
  ) |>
  # Leave a clear strip for the inside labels before the first filled area.
  hc_xAxis(title = list(text = ""), minPadding = 0.08, maxPadding = 0) |>
  hc_yAxis(min = 0, title = list(text = "")) |>
  hc_plotOptions(
    series = list(animation = FALSE),
    area = list(
      stacking = "normal",
      fillOpacity = 1,
      lineColor = "#FFFFFF",
      lineWidth = 1,
      label = list(
        enabled = TRUE,
        onArea = TRUE,
        connectorAllowed = FALSE,
        style = list(
          color = "#111111",
          fontSize = "13px",
          fontWeight = "normal"
        )
      )
    )
  ) |>
  hc_legend(enabled = FALSE) |>
  hc_tooltip(
    shared = TRUE,
    table = TRUE,
    xDateFormat = "%B %Y",
    valueDecimals = 0,
    valueSuffix = " people"
  ) |>
  hc_caption(
    text = "Source: R datasets::Seatbelts (Durbin & Koopman, 2001)."
  ) |>
  # The narrow view identifies all three areas in a conventional legend.
  hc_responsive(
    rules = list(list(
      condition = list(maxWidth = 480),
      chartOptions = list(
        legend = list(enabled = TRUE),
        plotOptions = list(area = list(label = list(enabled = FALSE)))
      )
    ))
  )

## ---- datawrapper-preview ----
datawrapper_examples <- list(
  smpl = datawrapper_before,
  datawrapper = datawrapper_line,
  area = datawrapper_area
)
if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(htmltools::browsable(htmltools::tagList(datawrapper_examples)))
}
invisible(datawrapper_examples)
