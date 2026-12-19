# Ejecuta la preparación una vez y después el bloque que quieras ver.
library(highcharter)
library(dplyr)

monthly <- highcharter::city_weather |>
  mutate(month = as.integer(format(date, "%m")) - 1L) |>
  summarise(temp = mean(temp_mean), .by = c(city, month)) |>
  arrange(city, month)

# Monthly averages from the original citytemp dataset (WorldClimate.com).
classic <- data.frame(
  month = rep(0:11, 3),
  city = rep(c("Tokyo", "London", "Berlin"), each = 12),
  temp = c(
    7,
    6.9,
    9.5,
    14.5,
    18.2,
    21.5,
    25.2,
    26.5,
    23.3,
    18.3,
    13.9,
    9.6,
    3.9,
    4.2,
    5.7,
    8.5,
    11.9,
    15.2,
    17,
    16.6,
    14.2,
    10.3,
    6.6,
    4.8,
    -0.9,
    0.6,
    3.5,
    8.4,
    13.5,
    17,
    18.6,
    17.9,
    14.3,
    9,
    3.9,
    1
  )
)

temperature_chart <- function(data, title, subtitle) {
  colors <- c(
    Berlin = "#23699B",
    London = "#28836B",
    Nairobi = "#28836B",
    Santiago = "#7759A1",
    Tokyo = "#C3542E"
  )
  data <- arrange(data, city, month)
  hchart(data, "line", hcaes(x = month, y = temp, group = city)) |>
    hc_title(text = title) |>
    hc_subtitle(text = subtitle) |>
    hc_colors(unname(colors[unique(data$city)])) |>
    hc_xAxis(categories = month.abb, title = list(text = NULL)) |>
    hc_yAxis(
      min = -5,
      max = 35,
      tickInterval = 10,
      title = list(text = "°C")
    ) |>
    hc_tooltip(
      shared = TRUE,
      table = TRUE,
      valueDecimals = 1,
      valueSuffix = " °C"
    ) |>
    hc_size(height = 290)
}

source_2025 <- "Temperatura media mensual en 2025 · ERA5 / Open-Meteo"

# 1. Tokio y Berlín ----
monthly |>
  filter(city %in% c("Tokyo", "Berlin")) |>
  temperature_chart("Tokio y Berlín", source_2025)

# 2. El demo clásico ----
temperature_chart(
  classic,
  "El demo clásico",
  "Fuente: WorldClimate.com"
)

# 3. Cuatro ciudades en dos paneles ----
htmltools::browsable(htmltools::tagList(
  monthly |>
    filter(city %in% c("Tokyo", "Santiago")) |>
    temperature_chart("Estaciones opuestas: Tokio y Santiago", source_2025),
  monthly |>
    filter(city %in% c("Berlin", "Nairobi")) |>
    temperature_chart("Contraste estacional: Berlín y Nairobi", source_2025)
))
# 4. Tokio: cuánto dura el día ----
# Hora local el día indicado de cada mes de 2026 (no son medias mensuales).
# https://eco2.mtk.nao.ac.jp/koyomi/yoko/2026/rekiyou264.html
sun <- data.frame(
  date = as.Date(paste0(
    "2026-",
    c(
      "01-01",
      "02-10",
      "03-02",
      "04-01",
      "05-01",
      "06-10",
      "07-10",
      "08-09",
      "09-08",
      "10-08",
      "11-07",
      "12-07"
    )
  )),
  Sunrise = c(
    "06:51",
    "06:33",
    "06:10",
    "05:28",
    "04:50",
    "04:25",
    "04:33",
    "04:55",
    "05:18",
    "05:41",
    "06:08",
    "06:37"
  ),
  Sunset = c(
    "16:38",
    "17:17",
    "17:37",
    "18:02",
    "18:27",
    "18:56",
    "18:59",
    "18:38",
    "17:59",
    "17:16",
    "16:41",
    "16:28"
  )
)

sun |>
  tidyr::pivot_longer(
    c(Sunrise, Sunset),
    names_to = "event",
    values_to = "clock"
  ) |>
  mutate(
    minutes = as.integer(substr(clock, 1, 2)) *
      60 +
      as.integer(substr(clock, 4, 5))
  ) |>
  hchart("line", hcaes(x = date, y = minutes, group = event)) |>
  hc_title(text = "When does Tokyo wake up?") |>
  hc_subtitle(
    text = "Sunrise and sunset in Tokyo, 2026 · National Astronomical Observatory of Japan"
  ) |>
  hc_yAxis(
    title = list(text = "Local time"),
    tickInterval = 180,
    labels = list(
      formatter = JS("function () { return (this.value / 60) + ':00'; }")
    )
  ) |>
  hc_tooltip(
    shared = TRUE,
    table = TRUE,
    pointFormat = "<tr><th>{series.name}</th><td>{point.clock}</td></tr>"
  )

# 5. El auge de los viajes en avión ----
# https://stat.ethz.ch/R-manual/R-devel/library/datasets/html/AirPassengers.html
data.frame(
  year = as.character(floor(time(datasets::AirPassengers))),
  month = as.integer(cycle(datasets::AirPassengers)) - 1L,
  passengers = as.numeric(datasets::AirPassengers)
) |>
  filter(year %in% c("1950", "1955", "1960")) |>
  hchart("line", hcaes(x = month, y = passengers, group = year)) |>
  hc_title(text = "The summer travel boom") |>
  hc_subtitle(
    text = "Monthly international airline passengers · Box & Jenkins"
  ) |>
  hc_xAxis(categories = month.abb, title = list(text = NULL)) |>
  hc_yAxis(title = list(text = "Passengers (thousands)")) |>
  hc_tooltip(shared = TRUE, table = TRUE, valueSuffix = "k")
