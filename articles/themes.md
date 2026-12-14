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

Choose a preset below; every theme uses the same sales data. The main
presets come first, followed by the other adaptations and compact
themes. The three presets taken from Highcharts close the collection.

- [carbon](#tab-7303-1)
- [smpl](#tab-7303-2)
- [hcrt](#tab-7303-3)
- [tufte](#tab-7303-4)
- [datawrapper](#tab-7303-5)
- [economist](#tab-7303-6)
- [ft](#tab-7303-7)
- [538](#tab-7303-8)
- [alone](#tab-7303-9)
- [bloom](#tab-7303-10)
- [bslib](#tab-7303-11)
- [chalk](#tab-7303-12)
- [cloudscape](#tab-7303-13)
- [db](#tab-7303-14)
- [elementary](#tab-7303-15)
- [ffx](#tab-7303-16)
- [flat](#tab-7303-17)
- [flatdark](#tab-7303-18)
- [ggplot2](#tab-7303-19)
- [google](#tab-7303-20)
- [handdrawn](#tab-7303-21)
- [monokai](#tab-7303-22)
- [null](#tab-7303-23)
- [sparkline_vb](#tab-7303-24)
- [sparkline](#tab-7303-25)
- [superheroes](#tab-7303-26)
- [darkunica](#tab-7303-27)
- [gridlight](#tab-7303-28)
- [sandsignika](#tab-7303-29)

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

The remaining presets use the same sales data, except for the compact
single-series sparkline examples. The white area in `sparkline_vb` is
shown on a teal value-box background. The chalkboard, paper and sand
textures are embedded in the widgets and work offline.

## An editorial Datawrapper-inspired preset

`hc_add_theme("datawrapper")` uses a white background, the packaged
Latin Roboto font, a thin x-axis baseline and a quiet horizontal grid.
The y-axis numbers sit inside the left of the panel, just above their
own gridline (`align = "left"`, `x = 4`, `y = -4`,
`reserveSpace = FALSE`). This also applies to a single chart at desktop
widths.

The petrol blue, red and orange are inspired by the reference [area
chart](https://www.datawrapper.de/docs/how-to-create-an-area-chart).
They are not an official universal Datawrapper palette. The preset
leaves scales, stacking, missing observations, legends and annotations
to the chart.

The runnable recipe is installed at `examples/themes/datawrapper.R`.
These views use the same real data, series color, range and dimensions
to compare `smpl` with `datawrapper`:

``` r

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
```

- [smpl](#tab-6877-1)
- [datawrapper](#tab-6877-2)

The stacked-area example uses the three distinct occupant groups in
[`datasets::Seatbelts`](https://rdrr.io/r/datasets/UKDriverDeaths.html),
restricted to 1979–1984. A zero baseline, opaque fills and thin white
separators belong to this example. Dark direct labels work on all three
fills at wider sizes; a narrow chart uses the legend instead. The small
amount of left x-axis padding keeps the filled areas clear of the inside
y-axis labels without changing the ticks or the observations.

``` r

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
```

### Right-hand axes and horizontal bars

The inside-left placement is intended for a vertical left y-axis. For a
right-hand axis or an inverted bar chart, clear its three position
options and reserve space for the usual outward labels. Explicit chart
options override the preset:

``` r

datawrapper_line |>
  hc_yAxis(
    opposite = TRUE,
    labels = list(align = NULL, x = NULL, y = NULL, reserveSpace = TRUE)
  )
```

For a bar chart use the same `labels` override without
`opposite = TRUE`. Highcharts then chooses the alignment and distance
for the horizontal axis.

## Migrate an existing script

Replace `hc_theme_ft()` with `hc_theme("ft")`. A previous call to
`options(highcharter.theme = hc_theme_ft())` becomes
`hc_set_theme("ft")`. The collection contains 29 presets, including `db`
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
