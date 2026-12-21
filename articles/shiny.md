# Shiny applications

Run the examples below or browse the [Shiny
gallery](https://jkunst.com/highcharter/articles/shiny-gallery.md). Most
apps have their own folder under [`pkgdown/shiny/` on
GitHub](https://github.com/jbkunst/highcharter/tree/main/pkgdown/shiny).
App themes uses the installed
[`inst/examples/theme/`](https://github.com/jbkunst/highcharter/tree/main/inst/examples/theme)
example, shared with the [Themes
article](https://jkunst.com/highcharter/articles/themes.html#inherit-a-shiny-apps-theme).
The first launch downloads R and its dependencies. The apps use the
highcharter version documented here.

## Basics

Move the slider to choose an eruption duration for Old Faithful. The
chart highlights eruptions within half a minute of that duration and
reports their median wait until the next eruption. The UI contains
`highchartOutput("eruptions")` and
[`renderHighchart()`](https://jkunst.com/highcharter/reference/renderHighchart.md)
reads `input$duration` to update the chart.

[Open the app in its own
tab](https://jkunst.com/highcharter/live/basic/index.md) · [View app.R
on
GitHub](https://github.com/jbkunst/highcharter/blob/main/pkgdown/shiny/basic/app.R)

## Themes with bslib

Use `hc_set_theme("bslib")` once at app startup to match charts to a
Bootstrap 5.3 app. The preset reads the page’s colors and base font for
titles, axes, legends and tooltips. The first series uses the primary
color; use
[`hc_colors()`](https://jkunst.com/highcharter/reference/hc_colors.md)
to supply your own palette. A transparent chart background lets the
surrounding page or card show through.

``` r

library(shiny)
library(bslib)
library(highcharter)

hc_set_theme("bslib")

ui <- page_fluid(
  theme = bs_theme(version = 5),
  input_dark_mode(),
  highchartOutput("passengers")
)

server <- function(input, output, session) {
  output$passengers <- renderHighchart({
    hchart(AirPassengers) |>
      hc_exporting(enabled = TRUE)
  })
}

shinyApp(ui, server)
```

Switching color mode updates the CSS colors without rebuilding the chart
or sending a proxy update. By default, export menu buttons are
transparent at rest. When the page supplies Bootstrap color variables,
the icon and its hover/open background follow those variables even
without the bslib preset. Without them, the button uses Highcharts
colors. Explicit button styles in
[`hc_navigation()`](https://jkunst.com/highcharter/reference/hc_navigation.md)
or
[`hc_exporting()`](https://jkunst.com/highcharter/reference/hc_exporting.md)
override these defaults.

[`hc_set_theme()`](https://jkunst.com/highcharter/reference/hc_theme.md)
changes an R process option shared by sessions. For a per-session
preset, apply `hc_add_theme(hc_theme("bslib"))` inside
[`renderHighchart()`](https://jkunst.com/highcharter/reference/renderHighchart.md)
instead, as in the App themes demo below.

Compare temperatures in Santiago and Tokyo, or choose Berlin and
Nairobi, using the packaged `city_weather` data. Each value box shows a
city’s mean temperature in 2025, with twelve monthly averages in a
sparkline below. A single line chart compares the same monthly values.
Selecting a city animates its existing line and matching sparkline
through Shiny proxies.

Switch between four app themes while the charts keep their data and
legend state.
[`hc_connect()`](https://jkunst.com/highcharter/reference/hc_connect.md)
shares the hovered month between the line chart and sparklines; each
legend item controls its matching city in all three views. The colors
and fonts come from
[`bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html),
which can also read `_brand.yml`. The [Themes
article](https://jkunst.com/highcharter/articles/themes.html#inherit-a-shiny-apps-theme)
shows this same app and its complete source.

[Open the app in its own
tab](https://jkunst.com/highcharter/live/theme/index.md) · [View app.R
on
GitHub](https://github.com/jbkunst/highcharter/blob/main/inst/examples/theme/app.R)

## Value boxes with sparklines

The value boxes above combine a summary with the monthly pattern behind
it. Use bslib’s
[`value_box()`](https://rstudio.github.io/bslib/reference/value_box.html)
with
[`highchartOutput()`](https://jkunst.com/highcharter/reference/highchartOutput.md)
as its `showcase`.
[`showcase_bottom()`](https://rstudio.github.io/bslib/reference/showcase.html)
reserves a strip at the bottom for the chart; matching its height to the
output keeps the sparkline below the text.

This complete app recreates the primary-colored box for Santiago:

``` r

library(shiny)
library(bslib)
library(highcharter)

temperatures <- subset(city_weather, city == "Santiago")
monthly <- aggregate(
  temp_mean ~ month,
  transform(temperatures, month = as.integer(format(date, "%m")) - 1L),
  mean
)
ui <- page_fluid(
  theme = bs_theme(version = 5, primary = "#365CF5"),
  value_box(
    title = span(class = "fw-normal", "Santiago"),
    value = span(
      class = "fw-normal",
      sprintf("%.1f °C", mean(temperatures$temp_mean))
    ),
    p(class = "fw-normal", "Mean temperature in 2025"),
    showcase = highchartOutput("temperature", height = "70px"),
    showcase_layout = showcase_bottom(height = "70px", max_height = "70px"),
    theme = "primary",
    height = "210px",
    fill = FALSE
  )
)

server <- function(input, output, session) {
  output$temperature <- renderHighchart({
    hchart(
      monthly,
      type = "area",
      mapping = hcaes(x = month, y = temp_mean),
      name = "Santiago"
    ) |>
      hc_add_theme("sparkline") |>
      hc_colors("currentColor") |>
      hc_xAxis(categories = month.abb) |>
      hc_tooltip(pointFormat = "{point.category}: {point.y:.1f} °C")
  })
}

shinyApp(ui, server)
```

Hover over the area to read the month and temperature. The `sparkline`
preset hides the axes and point markers.
`hc_xAxis(categories = month.abb)` supplies the month names for the
tooltip, and `hc_colors("currentColor")` matches the area to the box’s
text color.

For several comparable boxes, set the same `min` and `max` in
[`hc_yAxis()`](https://jkunst.com/highcharter/reference/hc_yAxis.md). To
connect a box to a larger chart, give its series the same `id` and add
`hc_connect("weather", sync = c("hover", "legend"))` to both widgets.
Set `hc_xAxis(crosshair = FALSE)` on the sparkline to share hover
without drawing the larger chart’s guide line in the card. Use
`textOutput(..., inline = TRUE)` and
[`renderText()`](https://rdrr.io/pkg/shiny/man/renderPrint.html) for a
summary that updates when the selected city changes, as in the complete
dashboard above.

## Proxies

The [original proxy
playground](https://github.com/jbkunst/highcharter-shiny/tree/master/02-proxy-functions)
inspired these three examples. Each tab creates its chart once, then
uses
[`highchartProxy()`](https://jkunst.com/highcharter/reference/highchartProxy.md)
to change the chart already on screen.

- **Series.** Compare monthly temperatures in Santiago and Tokyo. Toggle
  Tokyo to add or remove its series. Switch from daily means to daily
  highs to replace the data by series ID with
  [`hcpxy_set_data()`](https://jkunst.com/highcharter/reference/hcpxy_set_data.md).
  A single
  [`hcpxy_redraw()`](https://jkunst.com/highcharter/reference/hcpxy_redraw.md)
  displays both changes. Try the same comparison on polar axes.
- **Points.** Add or remove a month of observed air traffic. Turn on the
  dashed forecast to repeat the last twelve observations one year ahead.
  The forecast moves with the observations, even when you switch to
  columns.
- **Layout.** Rearrange the same 592 students into a grid, semicircle or
  circle.
  [`hcpxy_update_series()`](https://jkunst.com/highcharter/reference/hcpxy_update_series.md)
  changes the item layout while preserving the counts.

[Open the app in its own
tab](https://jkunst.com/highcharter/live/proxy/index.md) · [View app.R
on
GitHub](https://github.com/jbkunst/highcharter/blob/main/pkgdown/shiny/proxy/app.R)

To switch from weekly to daily Stock prices when the visible date range
narrows, [run the Stock proxy
app](https://jkunst.com/highcharter/live/stock/index.md) or [read the
Stock
walkthrough](https://jkunst.com/highcharter/articles/stock.html#update-a-series-and-its-visible-range-in-shiny).

### Update several charts with one input

The [dashboard redesign
app](https://jkunst.com/highcharter/live/dashboard-redesign/index.md)
draws four views of quarterly UK gas consumption. Select **Label data
directly** to compare names at the ends of lines, values on bars and
shares inside the pie. Each widget reports when it is ready. Its
observer then sends the selected design classes to that widget, keeping
the current data and plot in place.

``` r

# Inside the observer for one chart in the dashboard
req(input[[paste0(chart_id, "_ready")]])
highchartProxy(chart_id, session) |>
  hcpxy_update(
    chart = list(
      className = paste(c("gas-design", input$edits), collapse = " ")
    )
  )
```

[View the complete
app.R](https://github.com/jbkunst/highcharter/blob/main/pkgdown/shiny/dashboard-redesign/app.R).
The design checklist draws on [Darkhorse’s animated
redesigns](https://obumbratta.com/naked-data) and the [React Graph
Gallery line chart
remake](https://www.react-graph-gallery.com/example/line-chart-design-improvement).

## Events

Gain ranges from −12 dB (cut) to +12 dB (boost), with 0 dB neutral.
Hover over a band, click it, then drag the arrow at its top and release
it. Each event has its own readout. The `drag` and `mouseOver` values
refresh at most once every 150 ms. The `drop` value shows the final gain
as soon as you release the band.

[Open the app in its own
tab](https://jkunst.com/highcharter/live/events/index.md) · [View app.R
on
GitHub](https://github.com/jbkunst/highcharter/blob/main/pkgdown/shiny/events/app.R)

Point clicks arrive automatically at `input$eq_point_click`. Register
`mouseOver`, `drag` and `drop` with
[`hc_add_event_point()`](https://jkunst.com/highcharter/reference/hc_add_event_point.md)
to receive their inputs too. For example,
`input$eq_point_mouseOver$pointid` identifies the band under the pointer
and `input$eq_point_drag$y` gives its gain during a drag.

## Linked views

Each dot counts one penguin with recorded bill length and depth. The
species have different sample sizes: 151 Adelie, 68 Chinstrap and 123
Gentoo. Two birds without bill measurements are omitted from both views.
With `colorByPoint = TRUE`, each species gets its own color. Pause over
a species for 200 ms or click it for an immediate selection. A Shiny
proxy updates the detail’s points, color and title. Both panels have the
same size and aligned plotting areas; the detail axes stay fixed for
comparison.

[Open the app in its own
tab](https://jkunst.com/highcharter/live/linked/index.md) · [View app.R
on
GitHub](https://github.com/jbkunst/highcharter/blob/main/pkgdown/shiny/linked/app.R)

To run an example from a local checkout, load the package and open the
app directory:

``` r

pkgload::load_all()
shiny::runApp("pkgdown/shiny/events")
```

The [original Shiny
examples](https://github.com/jbkunst/highcharter-shiny) also include a
[population explorer with linked
views](https://github.com/jbkunst/highcharter-shiny/tree/master/08-idb-viz).
