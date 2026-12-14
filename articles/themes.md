# Chart themes

## Start from a clean R session

Start each example in a fresh R session with
[`library(highcharter)`](https://jkunst.com/highcharter/). They all plot
stopping distance against speed using
[`datasets::cars`](https://rdrr.io/r/datasets/cars.html), which ships
with R.

**Default.** Omitting the theme uses the package default in a fresh
session.

``` r

hchart(datasets::cars, "scatter", hcaes(x = speed, y = dist))
```

**Preset for one chart.** Carbon supplies its colors, grid and IBM Plex
Sans.

``` r

hchart(datasets::cars, "scatter", hcaes(x = speed, y = dist)) |>
  hc_add_theme(theme = "carbon")
```

**Preset for subsequent charts.** Set the theme before creating the
first widget. A later call to
[`hc_set_theme()`](https://jkunst.com/highcharter/reference/hc_theme.md)
affects charts created after it.

``` r

hc_set_theme("carbon")
hchart(datasets::cars, "scatter", hcaes(x = speed, y = dist))
```

**Custom theme with a bundled font.** Select IBM Plex Sans by name even
when starting from an empty theme.

``` r

team <- hc_theme(
  colors = c("#005F73", "#CA6702"),
  chart = list(style = list(fontFamily = "IBM Plex Sans, sans-serif"))
)
hchart(datasets::cars, "scatter", hcaes(x = speed, y = dist)) |>
  hc_add_theme(team)
```

**System font.** Keep Carbon’s colors and let the operating system
choose the typeface. Each viewer sees their own system font.

``` r

team <- hc_theme("carbon", chart = list(style = list(fontFamily = "system-ui")))
hchart(datasets::cars, "scatter", hcaes(x = speed, y = dist)) |>
  hc_add_theme(team)
```

### Use an external font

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
hchart(datasets::cars, "scatter", hcaes(x = speed, y = dist)) |>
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
hchart(datasets::cars, "scatter", hcaes(x = speed, y = dist)) |>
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
hchart(datasets::cars, "scatter", hcaes(x = speed, y = dist))
```

## Choose a theme

The following gallery uses monthly sales for two regions. Set a default
at the top of the script. Each widget captures it when you create the
chart.

``` r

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
```

To change a single chart, pass a theme to `highchart(theme = ...)` when
constructing it, or apply one to an existing widget.

``` r

sales_chart() |> hc_add_theme(theme = "economist")
```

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

## Use system fonts with a preset

To keep Carbon’s palette and gridlines while using the device’s
interface font, override `chart.style.fontFamily`. A system font needs
no web font files.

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

Switch app themes below to see the same charts inherit different colors
and typefaces. The [Shiny
walkthrough](https://jkunst.com/highcharter/articles/shiny.html#themes-with-bslib)
explains the demo’s controls and connected views. [Open App themes in a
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

## Sparklines

Use `sparkline` for a compact chart without titles, axis labels or a
legend. Its tooltip shows a single value and stays within the chart at
either edge. `sparkline_vb` inherits these defaults and adds hidden
axes, a white area gradient and a wider tooltip outline for a colored
value box. Both names share the same base definition.

The outlined tooltip can also be reused with another series color, as in
the Shiny example above:

``` r

compact_theme <- hc_theme(
  "sparkline",
  tooltip = hc_theme("sparkline_vb")$tooltip
)
```

When combining it with `bslib`, match the tooltip text and outline to
its container’s text and background colors. Explicit chart options still
take precedence over the compact preset.

## The collection

Choose a preset below; every theme uses the same sales data.

- [538](#tab-3687-1)
- [alone](#tab-3687-2)
- [bloom](#tab-3687-3)
- [bslib](#tab-3687-4)
- [carbon](#tab-3687-5)
- [chalk](#tab-3687-6)
- [cloudscape](#tab-3687-7)
- [darkunica](#tab-3687-8)
- [db](#tab-3687-9)
- [economist](#tab-3687-10)
- [elementary](#tab-3687-11)
- [ffx](#tab-3687-12)
- [flat](#tab-3687-13)
- [flatdark](#tab-3687-14)
- [ft](#tab-3687-15)
- [ggplot2](#tab-3687-16)
- [google](#tab-3687-17)
- [gridlight](#tab-3687-18)
- [handdrawn](#tab-3687-19)
- [hcrt](#tab-3687-20)
- [monokai](#tab-3687-21)
- [null](#tab-3687-22)
- [sandsignika](#tab-3687-23)
- [smpl](#tab-3687-24)
- [sparkline_vb](#tab-3687-25)
- [sparkline](#tab-3687-26)
- [superheroes](#tab-3687-27)
- [tufte](#tab-3687-28)

Use
[`hc_themes()`](https://jkunst.com/highcharter/reference/hc_theme.md) to
list the available preset names.

The FT adaptation uses its web paper color and categorical line palette.
Its separate bar palette applies to bars and columns with
`colorByPoint = TRUE`. For several bar series, pass
`hc_theme("ft")$plotOptions$bar$colors` to
[`hc_colors()`](https://jkunst.com/highcharter/reference/hc_colors.md).
The Economist adaptation uses dark and light blue as its first two
series. Carbon uses IBM’s categorical sequence and blue sequential scale
for maps and heatmaps. The editorial presets are highcharter
adaptations. [FT chart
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

The remaining presets use the same sales data, except for the compact
single-series sparkline examples. The white area in `sparkline_vb` is
shown on a teal value-box background. The chalkboard, paper and sand
textures are embedded in the widgets and work offline.

## Migrate an existing script

Replace `hc_theme_ft()` with `hc_theme("ft")`. A previous call to
`options(highcharter.theme = hc_theme_ft())` becomes
`hc_set_theme("ft")`. The collection contains 28 presets, including `db`
(Dotabuff), `ffx` (Firefox), `elementary` (elementary OS) and `google`
(Google Books Ngram Viewer). To reproduce the former `tufte2` style on a
column chart, add an x-axis baseline and draw white gridlines over the
columns.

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
