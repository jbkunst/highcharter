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

# Summarize the packaged weather data once; every chart shows twelve months.
weather <- aggregate(
  temp_mean ~ city + month,
  transform(city_weather, month = as.integer(format(date, "%m")) - 1L),
  mean
)
annual_means <- tapply(city_weather$temp_mean, city_weather$city, mean)
cities <- sort(unique(weather$city))
initial_cities <- c(primary = "Santiago", comparison = "Tokyo")
city_data <- function(city) {
  weather[weather$city == city, ]
}
temperature_range <- range(weather$temp_mean)

temperature_chart <- function(primary, comparison) {
  hchart(
    city_data(primary),
    type = "line",
    mapping = hcaes(x = month, y = temp_mean),
    id = "primary",
    name = primary
  ) |>
    hc_add_series(
      city_data(comparison),
      type = "line",
      mapping = hcaes(x = month, y = temp_mean),
      id = "comparison",
      name = comparison
    ) |>
    hc_add_theme("bslib") |>
    hc_chart(animation = list(duration = 400)) |>
    hc_plotOptions(series = list(animation = FALSE)) |>
    hc_title(text = "Monthly temperatures, 2025") |>
    hc_xAxis(
      categories = month.abb,
      title = list(text = NULL),
      crosshair = TRUE
    ) |>
    hc_yAxis(title = list(text = ""), labels = list(format = "{value} °C")) |>
    hc_tooltip(
      shared = TRUE,
      table = TRUE,
      headerFormat = "<small>{point.key}</small><table>",
      pointFormat = paste0(
        '<tr><td style="color: {series.color}; padding-right: 1rem">',
        '{series.name}</td><td style="text-align: right">',
        "{point.y:.1f} °C</td></tr>"
      )
    ) |>
    hc_connect("app-theme", sync = c("hover", "legend"))
}

sparkline_chart <- function(
  city,
  id,
  color = "currentColor",
  background = "var(--bs-body-bg)"
) {
  compact_theme <- hc_theme(
    "sparkline",
    tooltip = hc_theme("sparkline_vb")$tooltip
  )
  hchart(
    city_data(city),
    type = "area",
    mapping = hcaes(x = month, y = temp_mean),
    id = id,
    name = city
  ) |>
    hc_add_theme(hc_theme_merge(hc_theme("bslib"), compact_theme)) |>
    hc_colors(color) |>
    hc_chart(
      backgroundColor = "transparent",
      animation = list(duration = 400)
    ) |>
    hc_xAxis(categories = month.abb, visible = FALSE) |>
    hc_yAxis(
      visible = FALSE,
      min = temperature_range[1],
      max = temperature_range[2]
    ) |>
    hc_plotOptions(
      area = list(
        marker = list(enabled = FALSE),
        pointPlacement = "on",
        lineWidth = 1.5,
        fillOpacity = 0.25,
        threshold = NULL
      )
    ) |>
    hc_tooltip(
      pointFormat = "{point.category}: {point.y:.1f} °C",
      style = list(
        color = "currentColor",
        textOutline = paste("5px", background)
      )
    ) |>
    hc_connect("app-theme", sync = c("hover", "legend"))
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
    selectInput(
      "city",
      "City",
      cities,
      selected = initial_cities[["primary"]],
      selectize = FALSE,
      width = "100%"
    ),
    selectInput(
      "comparison",
      "Compare with",
      cities,
      selected = initial_cities[["comparison"]],
      selectize = FALSE,
      width = "100%"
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
      title = span(
        class = "fw-normal",
        textOutput("primary_city", inline = TRUE)
      ),
      value = span(
        class = "fw-normal",
        textOutput("primary_mean", inline = TRUE)
      ),
      p(class = "fw-normal", "Mean temperature in 2025"),
      showcase = highchartOutput("primary_sparkline", height = "70px"),
      showcase_layout = showcase_bottom(height = "70px", max_height = "70px"),
      theme = "primary",
      height = "210px",
      fill = FALSE,
      id = "primary_box"
    ),
    value_box(
      title = span(
        class = "fw-normal",
        textOutput("comparison_city", inline = TRUE)
      ),
      value = span(
        class = "fw-normal",
        textOutput("comparison_mean", inline = TRUE)
      ),
      p(class = "fw-normal", "Mean temperature in 2025"),
      showcase = highchartOutput("comparison_sparkline", height = "70px"),
      showcase_layout = showcase_bottom(height = "70px", max_height = "70px"),
      height = "210px",
      fill = FALSE,
      id = "comparison_box"
    ),
    col_widths = c(6, 6),
    class = "mb-4"
  ),
  card(highchartOutput("monthly", height = "350px")),
  p(
    class = "small text-body-secondary mt-3",
    "Source: ",
    a(
      href = "https://open-meteo.com/en/docs/historical-weather-api",
      "Open-Meteo"
    ),
    " / ERA5, 2025."
  )
)

server <- function(input, output, session) {
  # Bootstrap CSS updates the existing charts when only the app theme changes.
  observeEvent(
    input$theme,
    session$setCurrentTheme(app_themes[[input$theme]]),
    ignoreInit = TRUE
  )

  output$monthly <- renderHighchart({
    temperature_chart(
      initial_cities[["primary"]],
      initial_cities[["comparison"]]
    )
  })
  output$primary_sparkline <- renderHighchart({
    sparkline_chart(
      initial_cities[["primary"]],
      id = "primary",
      background = "var(--bs-primary)"
    )
  })
  output$comparison_sparkline <- renderHighchart({
    sparkline_chart(
      initial_cities[["comparison"]],
      id = "comparison",
      color = hc_theme("bslib")$colors[[2L]]
    )
  })

  update_city <- function(id, city) {
    # Update only this city so another series redraw cannot cut its animation.
    views <- c(monthly = "line")
    views[paste0(id, "_sparkline")] <- "area"
    for (view in names(views)) {
      highchartProxy(view, session) |>
        hcpxy_update_series(id = id, name = city) |>
        hcpxy_set_data(
          views[[view]],
          city_data(city),
          hcaes(x = month, y = temp_mean),
          id = id,
          redraw = TRUE,
          animation = list(duration = 400)
        )
    }
  }
  observeEvent(
    input$city,
    update_city("primary", input$city),
    ignoreInit = TRUE
  )
  observeEvent(
    input$comparison,
    update_city("comparison", input$comparison),
    ignoreInit = TRUE
  )

  output$primary_city <- renderText(input$city)
  output$comparison_city <- renderText(input$comparison)
  output$primary_mean <- renderText({
    sprintf("%.1f °C", annual_means[[input$city]])
  })
  output$comparison_mean <- renderText({
    sprintf("%.1f °C", annual_means[[input$comparison]])
  })
}

shinyApp(ui, server)
