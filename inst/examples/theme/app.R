library(shiny)
library(bslib)
library(highcharter)

# Three sans-serif app themes and an editorial theme using packaged fonts.
app_themes <- list(
  solarized = bs_theme(
    version = 5,
    bg = "#FDF6E3",
    fg = "#586E75",
    primary = "#B58900",
    base_font = "system-ui, 'Segoe UI', sans-serif"
  ),
  dark = bs_theme(
    version = 5,
    bg = "#181B24",
    fg = "#E8EAF0",
    primary = "#C98245",
    base_font = "'Segoe UI', Arial, sans-serif"
  ),
  modern = bs_theme(
    version = 5,
    bg = "#F6F7FA",
    fg = "#243047",
    primary = "#365CF5",
    base_font = "Raleway, 'Segoe UI', sans-serif"
  ),
  editorial = bs_theme(
    version = 5,
    bg = "#FFFFFF",
    fg = "#2A2D32",
    primary = "#546270",
    base_font = "Cardo, Georgia, serif"
  )
)

baseline <- data.frame(day = 1:80)
baseline$value <- round(
  30 + 6 * sin(baseline$day / 6) + baseline$day * 0.12,
  1
)
# Simulated measurements vary slightly around the smooth baseline.
set.seed(42)
observations <- transform(
  baseline,
  value = round(value + rnorm(nrow(baseline), sd = 0.8), 1)
)
scenario_data <- function(growth) {
  transform(baseline, value = round(value * (1 + growth / 100), 1))
}
totals_data <- function(data) {
  data.frame(day = "All 80 days", value = sum(data$value))
}
initial_growth <- 25
max_growth <- 50
# Both sparklines keep the same scale as Scenario growth changes.
sparkline_max <- max(observations$value, scenario_data(max_growth)$value)

activity_chart <- function(scenario, reference, title, units, type = "line") {
  hchart(
    scenario,
    type = type,
    mapping = hcaes(x = day, y = value),
    id = "scenario",
    name = "Scenario"
  ) |>
    hc_add_series(
      reference,
      type = type,
      mapping = hcaes(x = day, y = value),
      id = "reference",
      name = "Reference"
    ) |>
    hc_add_theme("bslib") |>
    hc_chart(
      animation = FALSE,
      zooming = list(type = if (type == "line") "x" else NULL),
      marginLeft = 65,
      marginRight = 20
    ) |>
    hc_plotOptions(series = list(animation = FALSE)) |>
    hc_title(text = title) |>
    hc_xAxis(
      title = list(text = if (type == "line") "Day" else NULL),
      crosshair = type == "line"
    ) |>
    hc_yAxis(title = list(text = units)) |>
    hc_tooltip(
      shared = TRUE,
      table = TRUE,
      headerFormat = if (type == "line") {
        "<small>Day {point.key}</small><table>"
      } else {
        "<small>{point.key}</small><table>"
      },
      # The table helper uses bold values; keep this demo's text regular.
      pointFormat = paste0(
        '<tr><td style="color: {series.color}; padding-right: 1rem">',
        '{series.name}</td><td style="text-align: right">',
        "{point.y:.1f}</td></tr>"
      )
    ) |>
    hc_connect(
      "app-theme",
      sync = if (type == "line") c("hover", "zoom", "legend") else "legend"
    )
}

sparkline_chart <- function(
  data,
  id,
  name,
  color = "currentColor",
  background = "var(--bs-body-bg)"
) {
  compact_theme <- hc_theme(
    "sparkline",
    tooltip = hc_theme("sparkline_vb")$tooltip
  )
  hchart(
    data,
    type = "area",
    mapping = hcaes(x = day, y = value),
    id = id,
    name = name
  ) |>
    hc_add_theme(hc_theme_merge(hc_theme("bslib"), compact_theme)) |>
    hc_colors(color) |>
    hc_chart(backgroundColor = "transparent", zooming = list(type = "x")) |>
    hc_xAxis(visible = FALSE) |>
    hc_yAxis(visible = FALSE, min = 0, max = sparkline_max) |>
    hc_plotOptions(
      area = list(
        marker = list(enabled = FALSE),
        lineWidth = 1.5,
        fillOpacity = 0.25
      )
    ) |>
    hc_tooltip(
      pointFormat = "Day {point.x}: {point.y:,.1f}",
      style = list(
        color = "currentColor",
        textOutline = paste("5px", background)
      )
    ) |>
    hc_connect("app-theme", sync = c("hover", "zoom", "legend"))
}

ui <- page_sidebar(
  theme = app_themes$modern,
  window_title = "App themes",
  lang = "en",
  fillable = FALSE,
  sidebar = sidebar(
    width = 250,
    selectInput(
      "theme",
      "App theme",
      c(
        "Solarized" = "solarized",
        "Dark" = "dark",
        "Modern" = "modern",
        "Editorial" = "editorial"
      ),
      selected = "modern",
      selectize = FALSE,
      width = "100%"
    ),
    sliderInput(
      "growth",
      "Scenario growth",
      min = 0,
      max = max_growth,
      value = initial_growth,
      step = 1,
      post = "%"
    ),
    checkboxInput("animate", "Animate updates", TRUE),
    actionButton("apply", "Apply scenario", class = "btn-primary"),
    p(
      class = "small text-body-secondary",
      "The controls, Scenario value box and series share the app's primary color."
    )
  ),
  htmltools::htmlDependency(
    name = "highcharter-font-cardo",
    version = "5.3.0.1",
    src = "fonts/cardo",
    package = "highcharter",
    stylesheet = "font.css"
  ),
  htmltools::htmlDependency(
    name = "highcharter-font-raleway",
    version = "5.3.0.1",
    src = "fonts/raleway",
    package = "highcharter",
    stylesheet = "font.css"
  ),
  layout_columns(
    value_box(
      title = span(class = "fw-normal", "Scenario total"),
      value = span(
        class = "fw-normal",
        textOutput("scenario_total", inline = TRUE)
      ),
      p(class = "fw-normal", "Across all 80 days"),
      showcase = highchartOutput("scenario_sparkline", height = "70px"),
      showcase_layout = showcase_bottom(height = "70px", max_height = "70px"),
      theme = "primary",
      height = "210px",
      fill = FALSE,
      id = "scenario_box"
    ),
    value_box(
      title = span(class = "fw-normal", "Reference total"),
      value = span(
        id = "reference_total",
        class = "fw-normal",
        format(
          sum(observations$value),
          big.mark = ",",
          nsmall = 1,
          trim = TRUE
        )
      ),
      p(class = "fw-normal", "Baseline across all 80 days"),
      showcase = highchartOutput("reference_sparkline", height = "70px"),
      showcase_layout = showcase_bottom(height = "70px", max_height = "70px"),
      height = "210px",
      fill = FALSE,
      id = "reference_box"
    ),
    col_widths = c(6, 6),
    class = "mb-4"
  ),
  layout_columns(
    card(highchartOutput("daily", height = "350px")),
    card(highchartOutput("total", height = "350px")),
    col_widths = c(6, 6)
  )
)

server <- function(input, output, session) {
  # Only Bootstrap CSS changes. No renderHighchart() depends on the theme.
  # A theme built with bs_theme(brand = TRUE) can be supplied here too.
  observeEvent(
    input$theme,
    session$setCurrentTheme(app_themes[[input$theme]]),
    ignoreInit = TRUE
  )

  output$daily <- renderHighchart({
    activity_chart(
      scenario_data(initial_growth),
      observations,
      "Daily activity",
      "Activity"
    )
  })
  output$total <- renderHighchart({
    activity_chart(
      totals_data(scenario_data(initial_growth)),
      totals_data(observations),
      "Total by series",
      "Total activity",
      type = "bar"
    )
  })
  output$scenario_sparkline <- renderHighchart({
    sparkline_chart(
      scenario_data(initial_growth),
      id = "scenario",
      name = "Scenario",
      # Inherit the value box's contrasting text on its primary background.
      background = "var(--bs-primary)"
    )
  })
  output$reference_sparkline <- renderHighchart({
    sparkline_chart(
      observations,
      id = "reference",
      name = "Reference",
      color = hc_theme("bslib")$colors[[2L]]
    )
  })

  applied_growth <- reactiveVal(initial_growth)
  observeEvent(input$apply, {
    scenario <- scenario_data(input$growth)
    animation <- if (isTRUE(input$animate)) list(duration = 400) else FALSE
    highchartProxy("daily", session) |>
      hcpxy_set_data(
        "line",
        scenario,
        hcaes(x = day, y = value),
        id = "scenario",
        redraw = TRUE,
        animation = animation
      )
    highchartProxy("total", session) |>
      hcpxy_set_data(
        "bar",
        totals_data(scenario),
        hcaes(x = day, y = value),
        id = "scenario",
        redraw = TRUE,
        animation = animation
      )
    highchartProxy("scenario_sparkline", session) |>
      hcpxy_set_data(
        "area",
        scenario,
        hcaes(x = day, y = value),
        id = "scenario",
        redraw = TRUE,
        animation = animation
      )
    applied_growth(input$growth)
  })
  output$scenario_total <- renderText({
    format(
      sum(scenario_data(applied_growth())$value),
      big.mark = ",",
      nsmall = 1,
      trim = TRUE
    )
  })
}

shinyApp(ui, server)
