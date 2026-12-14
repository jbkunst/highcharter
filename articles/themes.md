# Chart themes

## Predefined themes

Apply a preset to one chart with
[`hc_add_theme()`](https://jkunst.com/highcharter/reference/hc_add_theme.md).
Use
[`hc_set_theme()`](https://jkunst.com/highcharter/reference/hc_theme.md)
only when you want it to become the default for subsequent widgets. The
gallery below uses the same monthly sales example at the same size.

``` r

library(highcharter)

sales_chart <- function(...) {
  highchart(height = 260, ...) |>
    hc_title(text = "Monthly sales") |>
    hc_xAxis(categories = c("Jan", "Feb", "Mar", "Apr", "May", "Jun")) |>
    hc_yAxis(title = list(text = "Units")) |>
    hc_add_series(name = "North", data = c(14, 17, 15, 21, 23, 24)) |>
    hc_add_series(name = "South", data = c(12, 14, 16, 17, 17, 20))
}

sales_chart() |> hc_add_theme("carbon")
```

### The collection

Compare the current highcharter presets first, then the other
adaptations. The three presets taken from Highcharts close the
collection.

- [datawrapper](#tab-7687-1)
- [carbon](#tab-7687-2)
- [cloudscape](#tab-7687-3)
- [smpl](#tab-7687-4)
- [hcrt](#tab-7687-5)
- [tufte](#tab-7687-6)
- [economist](#tab-7687-7)
- [ft](#tab-7687-8)
- [538](#tab-7687-9)
- [alone](#tab-7687-10)
- [bloom](#tab-7687-11)
- [bslib](#tab-7687-12)
- [chalk](#tab-7687-13)
- [db](#tab-7687-14)
- [elementary](#tab-7687-15)
- [ffx](#tab-7687-16)
- [flat](#tab-7687-17)
- [flatdark](#tab-7687-18)
- [ggplot2](#tab-7687-19)
- [google](#tab-7687-20)
- [handdrawn](#tab-7687-21)
- [monokai](#tab-7687-22)
- [sparkline](#tab-7687-23)
- [superheroes](#tab-7687-24)
- [void](#tab-7687-25)
- [darkunica](#tab-7687-26)
- [gridlight](#tab-7687-27)
- [sandsignika](#tab-7687-28)

Use
[`hc_themes()`](https://jkunst.com/highcharter/reference/hc_theme.md) to
list the available preset names.

The FT adaptation uses its web paper color and categorical line palette.
Its separate bar palette applies to bars and columns with
`colorByPoint = TRUE`. For several bar series, pass
`hc_theme("ft")$plotOptions$bar$colors` to
[`hc_colors()`](https://jkunst.com/highcharter/reference/hc_colors.md).
The Economist adaptation uses dark and light blue as its first two
series. It explicitly uses Arial; this is a historical approximation.
The Economist’s current typography is a custom [A2-TYPE
design](https://a2-type.co.uk/custom), which is not bundled here. To try
an offline condensed alternative with the existing assets, use
`hc_theme("economist", chart = list(style = list(fontFamily = "Roboto Condensed")))`.
This changes the text’s proportions; it does not reproduce the
proprietary face. Carbon uses IBM’s categorical sequence and blue
sequential scale for maps and heatmaps. The editorial presets are
highcharter adaptations. [FT chart
colors](https://ft-interactive.github.io/g-chartcolour/) · [The
Economist on chart
colors](https://education.economist.com/blog/interviews/tips-for-visualising-data-like-the-economist)
· [IBM Carbon
palettes](https://www.carbondesignsystem.com/building-blocks/data-visualization/color-palettes).

For a Carbon map of changes around zero, use a symmetric range and set
the neutral color at the midpoint. Reversing the signs would reverse the
interpretation of the two ends of this scale.

``` r

change_theme <- hc_theme(
  "carbon",
  colorAxis = list(
    min = -10,
    max = 10,
    stops = list(list(0, "#491D8B"), list(0.5, "#FFFFFF"), list(1, "#004144"))
  )
)
```

Use `hc_set_theme("cloudscape")` for the light AWS Cloudscape chart
palette. The ten series colors follow the order in its Highcharts
components. The preset also uses Open Sans, a transparent background and
rounded columns. Like the Carbon preset, this adaptation draws gridlines
on both axes and uses circles wherever a series displays point markers.
[Cloudscape chart
colors](https://cloudscape.design/foundation/visual-foundation/data-vis-colors/)
· [Cloudscape chart
styles](https://github.com/cloudscape-design/chart-components/blob/31ed24741b10928d1638245c725c1a0d155b29a4/src/internal/chart-styles.ts).

The `538` and `bloom` presets preserve highcharter’s historical
FiveThirtyEight and Bloomberg Graphics palettes. The `darkunica`,
`gridlight` and `sandsignika` presets follow the themes shipped with
Highcharts 12.6.0.

Tufte uses a gray palette, the Cardo font and small y-axis ticks,
leaving the plotting area open.

All previews use the same widget height, including `void` and
`sparkline`. The preset can simplify chart furniture and margins; the
chart or its container controls the height. The bundled textures work
offline.

## Inherit a Shiny app’s theme

The `bslib` preset makes a chart inherit a Bootstrap 5.3 app’s visual
theme. Apply `hc_add_theme("bslib")` to a widget, or set
`hc_set_theme("bslib")` once at app startup. The preset reads the CSS
variables supplied by
[`bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html):

- Chart text uses the app’s base font and text color. The transparent
  chart background lets the surrounding page or card show through.
- The first series uses the app’s primary color. Additional series keep
  the preset’s categorical colors;
  [`hc_colors()`](https://jkunst.com/highcharter/reference/hc_colors.md)
  can replace the palette.
- Major gridlines appear on both axes, using a subtle mix of the app’s
  text and background colors that adapts to light and dark themes.
- Line and spline series hide point markers. Titles, subtitles, axes,
  legends, data labels and default tooltip values use regular text
  weight.

Explicit chart options take precedence: show markers, hide gridlines,
make a title bold or supply your own tooltip format without changing the
preset.

Changing the app theme updates Bootstrap’s CSS variables. The existing
widgets read those variables without rerunning
[`renderHighchart()`](https://jkunst.com/highcharter/reference/renderHighchart.md)
or replacing the charts: their data, zoom and legend state remain in
place.
[`bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html)
supplies the values, whether you configure them in R or through
`_brand.yml`.

Compare monthly temperatures from `city_weather`, then switch app themes
to see the same charts inherit different colors and typefaces. The
[Shiny
walkthrough](https://jkunst.com/highcharter/articles/shiny.html#themes-with-bslib)
explains the demo’s controls and connected views. Its [value box
recipe](https://jkunst.com/highcharter/articles/shiny.html#value-boxes-with-sparklines)
shows how to recreate the summary and sparkline. [Open App themes in a
new tab](https://jkunst.com/highcharter/live/theme/index.html).

View the app source

``` r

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
  hchart(
    city_data(city),
    type = "area",
    mapping = hcaes(x = month, y = temp_mean),
    id = id,
    name = city
  ) |>
    hc_add_theme(hc_theme_merge(hc_theme("bslib"), hc_theme("sparkline"))) |>
    hc_colors(color) |>
    hc_chart(animation = list(duration = 400)) |>
    # Linked hover defaults to a crosshair unless explicitly disabled.
    hc_xAxis(categories = month.abb, crosshair = FALSE) |>
    hc_yAxis(min = temperature_range[1], max = temperature_range[2]) |>
    hc_plotOptions(
      area = list(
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
```

If the project uses a `_brand.yml`, put the same choices there and use
`theme = bs_theme(version = 5, brand = TRUE)`. The chart takes the
values that bslib applies to the page; it does not need a separate copy
of the brand palette or typography. A standalone HTML widget uses the
preset’s fallback colors and system font.

``` yaml
color:
  primary: "#783356"
typography:
  base: Georgia
```

In a multi-user Shiny app, apply per-user choices with
`hc_add_theme("bslib")` inside
[`renderHighchart()`](https://jkunst.com/highcharter/reference/renderHighchart.md).
The setter changes an R process option shared by its sessions.

### Sparklines in tables and value boxes

Use `sparkline` for a compact trend without axes, a crosshair or a
legend. Apply `bslib` first for the surrounding Bootstrap colors and
typography, then `sparkline` for the compact layout. This value box uses
the widget directly, without a Shiny server.

``` r

temperatures <- subset(city_weather, city == "Santiago")
monthly <- aggregate(
  temp_mean ~ month,
  transform(temperatures, month = as.integer(format(date, "%m")) - 1L),
  mean
)

spark <- hchart(
  monthly,
  type = "line",
  mapping = hcaes(x = month, y = temp_mean),
  name = "Santiago"
) |>
  hc_add_theme(hc_theme_merge(hc_theme("bslib"), hc_theme("sparkline"))) |>
  hc_colors("currentColor") |>
  hc_xAxis(categories = month.abb) |>
  hc_tooltip(
    pointFormat = "{point.category}: {point.y:.1f} °C",
    style = list(
      color = "currentColor",
      textOutline = "5px var(--bs-primary)"
    )
  )

htmltools::div(
  style = "max-width: 24rem;",
  bslib::value_box(
    title = "Santiago",
    value = sprintf("%.1f °C", mean(temperatures$temp_mean)),
    "Mean temperature in 2025",
    showcase = spark,
    showcase_layout = bslib::showcase_bottom(
      height = "70px",
      max_height = "70px"
    ),
    theme = "primary",
    height = "210px",
    fill = FALSE
  )
)
```

Santiago

15.9 °C

Mean temperature in 2025

The box sets the sparkline height. On a neutral surface, the default
primary series color is enough. The chart still controls date labels,
units and the scale. See the [Shiny
recipe](https://jkunst.com/highcharter/articles/shiny.html#value-boxes-with-sparklines)
for the same layout with
[`highchartOutput()`](https://jkunst.com/highcharter/reference/highchartOutput.md).
Use `void` for a full-size chart that should simply have no axes.

## Create a theme in R

A theme accepts the same option names as Highcharts. Start from scratch
or override specific fields of a preset. For example, changing the
colors below preserves Carbon’s typography, background and gridlines.

``` r

team <- hc_theme(
  colors = c("#005F73", "#CA6702"),
  title = list(align = "left"),
  chart = list(backgroundColor = "transparent")
)

team_carbon <- hc_theme("carbon", colors = team$colors)
hc_set_theme(team_carbon)
sales_chart()
```

Use `hc_theme_merge(hc_theme("carbon"), team)` to reuse all of the
options in `team`. Nested fields merge by name. A supplied array
replaces the previous array, so a two-color palette stays two colors
long.

### Fonts: bundled, system and web

Use a bundled family such as IBM Plex Sans or Roboto by name to keep the
chart portable. To keep Carbon’s other options but use the device’s
interface font, override `chart.style.fontFamily`. A system font needs
no font downloads.

``` r

carbon_system <- hc_theme(
  "carbon",
  chart = list(style = list(fontFamily = "system-ui, sans-serif"))
)

sales_chart(theme = carbon_system)
```

Carbon’s title, axis labels and legend inherit this font. Other presets
can set fonts on individual elements. For example, to change the title
in `hcrt`, also set
`title = list(style = list(fontFamily = "system-ui, sans-serif"))`. The
bundled theme fonts include the Latin subset, including Spanish accents.
For other scripts the browser can use an installed font, or you can
request a family explicitly with `sass::font_google("Noto Sans KR")`.

#### Use an external font

Set `fontFamily` to a CSS family name to use a font supplied by the page
or device. To bring a font with the theme, use
[`sass::font_google()`](https://rstudio.github.io/sass/reference/font_face.html).
The same theme works with
[`hc_add_theme()`](https://jkunst.com/highcharter/reference/hc_add_theme.md)
and
[`hc_set_theme()`](https://jkunst.com/highcharter/reference/hc_theme.md).

**Use a font supplied by the viewer or page.** With a plain family name,
the browser uses Noto Sans where available and `sans-serif` elsewhere.

``` r

team <- hc_theme(
  chart = list(style = list(fontFamily = "Noto Sans, sans-serif"))
)
sales_chart() |>
  hc_add_theme(team)
```

**Include Noto Sans with the chart.** With the default `local = TRUE`,
preparing the font requires an internet connection on the first
download. The exported chart can then use the included files offline.

``` r

team <- hc_theme(
  chart = list(
    style = list(fontFamily = sass::font_google("Noto Sans"))
  )
)
sales_chart() |>
  hc_add_theme(team)
```

**Load Noto Sans from Google when the chart opens.** With
`local = FALSE`, the viewer needs a connection to Google Fonts. This
example sets the custom theme for subsequent charts.

``` r

team <- hc_theme(
  chart = list(
    style = list(fontFamily = sass::font_google("Noto Sans", local = FALSE))
  )
)
hc_set_theme(team)
sales_chart()
```

## Migrate an existing script

Replace `hc_theme_ft()` with `hc_theme("ft")`. A previous call to
`options(highcharter.theme = hc_theme_ft())` becomes
`hc_set_theme("ft")`. Replace `hc_theme("null")` with `hc_theme("void")`
and `hc_theme("sparkline_vb")` with `hc_theme("sparkline")`. The compact
preset does not apply a fixed white gradient or tooltip outline.

The collection contains 28 presets, including `db` (Dotabuff), `ffx`
(Firefox), `elementary` (elementary OS) and `google` (Google Books Ngram
Viewer). To reproduce the former `tufte2` style on a column chart, add
an x-axis baseline and draw white gridlines over the columns.

``` r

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
```
