library(highcharter)

background_file <- system.file(
  "extdata",
  "stars-field.jpg",
  package = "highcharter",
  mustWork = TRUE
)
background <- paste0(
  "data:image/jpeg;base64,",
  gsub(
    "\n",
    "",
    jsonlite::base64_enc(readBin(
      background_file,
      "raw",
      n = file.info(background_file)$size
    )),
    fixed = TRUE
  )
)

stars <- read.csv(system.file(
  "extdata",
  "stars.csv",
  package = "highcharter",
  mustWork = TRUE
))

colors <- c(
  "#FB1108",
  "#FD150B",
  "#FA7806",
  "#FBE426",
  "#FCFB8F",
  "#F3F5E7",
  "#C7E4EA",
  "#ABD6E6",
  "#9AD2E1"
)

stars$color <- highcharter::colorize(log(stars$temp), colors)

x <- c("Luminosity", "Temperature", "Distance", "Radius")
y <- sprintf("{point.%s:.2f}", c("lum", "temp", "distance", "radiussun"))

tltip <- tooltip_table(x, y)

chart <- hchart(
  stars,
  "scatter",
  hcaes(
    temp,
    lum,
    size = radiussun,
    color = color
  ),
  minSize = 2,
  maxSize = 20
) |>
  hc_chart(
    # backgroundColor = "black"
    backgroundColor = hex_to_rgba("#071426", 0.88),
    divBackgroundImage = background
  ) |>
  hc_xAxis(
    title = list(text = "Temperature", style = list(color = "#F2F6FF")),
    type = "logarithmic",
    gridLineWidth = 0,
    reversed = TRUE,
    labels = list(style = list(color = "#F2F6FF")),
    lineColor = "#A9B9D2"
  ) |>
  hc_yAxis(
    title = list(text = "Luminosity", style = list(color = "#F2F6FF")),
    type = "logarithmic",
    gridLineWidth = 0,
    labels = list(style = list(color = "#F2F6FF")),
    lineColor = "#A9B9D2"
  ) |>
  hc_title(
    style = list(color = "#F2F6FF"),
    text = "Our nearest Stars"
  ) |>
  hc_subtitle(
    style = list(color = "#DCE5EF"),
    text = "In a Hertzsprung-Russell diagram"
  ) |>
  hc_tooltip(
    useHTML = TRUE,
    headerFormat = "",
    pointFormat = tltip
  ) |>
  hc_size(
    height = 700
  )

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(chart)
}
chart
