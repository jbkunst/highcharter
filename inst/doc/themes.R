## ----setup, include=FALSE-----------------------------------------------------
knitr::opts_chunk$set(error = FALSE)
old_options <- options("highcharter.theme")
old_bootstrap_theme <- shiny::getShinyOption("bootstrapTheme")
shiny::shinyOptions(bootstrapTheme = bslib::bs_theme(version = 5))

## -----------------------------------------------------------------------------
library(highcharter)

hc_set_theme("ft")

sales_chart <- function(...) {
  highchart(height = 260, ...) |>
    hc_title(text = "Monthly sales") |>
    hc_xAxis(categories = c("Jan", "Feb", "Mar", "Apr", "May", "Jun")) |>
    hc_yAxis(title = list(text = "Units")) |>
    hc_add_series(name = "North", data = c(14, 17, 15, 21, 23, 24)) |>
    hc_add_series(name = "South", data = c(12, 14, 16, 17, 17, 20))
}

sales_chart()

## -----------------------------------------------------------------------------
sales_chart() |> hc_add_theme(theme = "economist")

## -----------------------------------------------------------------------------
team <- hc_theme(
  colors = c("#005F73", "#CA6702"),
  title = list(align = "left"),
  chart = list(backgroundColor = "transparent")
)

team_carbon <- hc_theme("carbon", colors = team$colors)
hc_set_theme(team_carbon)
sales_chart()

## ----carbon-system-font-------------------------------------------------------
carbon_system <- hc_theme(
  "carbon",
  chart = list(style = list(fontFamily = "system-ui, sans-serif"))
)

sales_chart(theme = carbon_system)

## ----shiny, eval=FALSE, code=readLines(system.file("examples", "theme", "app.R", package="highcharter", mustWork=TRUE), encoding="UTF-8")----
# library(shiny)
# library(bslib)
# library(highcharter)
# 
# observations <- window(sunspot.month, start = c(1950, 1), end = c(2019, 12))
# annual <- aggregate(observations, nfrequency = 1, FUN = mean)
# sunspots <- data.frame(
#   year = as.integer(time(annual)),
#   count = as.numeric(annual)
# )
# 
# hc_set_theme("bslib")
# observatory <- bs_theme(
#   version = 5,
#   bg = "#FFF4DE",
#   fg = "#38261F",
#   primary = "#9C3C16",
#   base_font = "Georgia, serif"
# ) |>
#   bs_add_rules(
#     "
#     [data-bs-theme='dark'] {
#       --bs-body-bg: #101D30;
#       --bs-body-color: #F3E6CD;
#       --bs-primary: #FFBC65;
#       --bs-border-color: #40516A;
#     }
#   "
#   )
# 
# ui <- page_fluid(
#   theme = observatory,
#   style = "max-width: 48rem;",
#   title = "Solar cycles",
#   div(
#     class = "d-flex justify-content-end align-items-center gap-2 py-2",
#     "Color mode",
#     input_dark_mode(mode = "light")
#   ),
#   highchartOutput("cycles", height = "320px")
# )
# 
# server <- function(input, output, session) {
#   output$cycles <- renderHighchart({
#     hchart(
#       sunspots,
#       "area",
#       hcaes(x = year, y = count),
#       name = "Annual mean",
#       fillOpacity = 0.18,
#       marker = list(enabled = FALSE)
#     ) |>
#       hc_title(text = "Solar cycles, 1950–2019") |>
#       hc_xAxis(
#         title = list(text = NULL),
#         labels = list(format = "{value:.0f}")
#       ) |>
#       hc_yAxis(min = 0, title = list(text = "Mean sunspot number")) |>
#       hc_legend(enabled = FALSE) |>
#       hc_exporting(enabled = TRUE) |>
#       hc_tooltip(headerFormat = "<b>{point.x:.0f}</b><br/>", valueDecimals = 1)
#   })
# }
# 
# shinyApp(ui, server)

## ----gallery, echo=FALSE------------------------------------------------------
panels <- lapply(hc_themes(), function(name) {
  chart <- if (name %in% c("sparkline", "sparkline_vb")) {
    highchart(height = 85) |>
      hc_add_series(
        type = if (name == "sparkline_vb") "area" else "line",
        name = "Sales",
        data = c(14, 17, 15, 21, 23, 24)
      )
  } else {
    sales_chart()
  }
  chart <- hc_add_theme(chart, hc_theme(name))
  if (name == "sparkline_vb") {
    chart <- htmltools::div(style = "background-color: #166B70", chart)
  }
  bslib::nav_panel(name, chart)
})
do.call(bslib::navset_pill, panels)

## -----------------------------------------------------------------------------
change_theme <- hc_theme(
  "carbon",
  colorAxis = list(
    min = -10,
    max = 10,
    stops = list(list(0, "#491D8B"), list(0.5, "#FFFFFF"), list(1, "#004144"))
  )
)

## -----------------------------------------------------------------------------
bars <- hc_theme(
  "tufte",
  xAxis = list(lineWidth = 1, lineColor = "#737373", tickWidth = 0),
  yAxis = list(
    lineWidth = 1,
    tickWidth = 0,
    gridLineColor = "white",
    gridZIndex = 4
  )
)
sales_chart() |> hc_chart(type = "column") |> hc_add_theme(bars)

## ----restore, include=FALSE---------------------------------------------------
options(old_options)
shiny::shinyOptions(bootstrapTheme = old_bootstrap_theme)

