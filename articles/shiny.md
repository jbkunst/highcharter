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

Switch between four app themes while the charts keep their data, zoom
and legend state. Scenario and Reference each have an area sparkline
below their total, containing only that series.
[`hc_connect()`](https://jkunst.com/highcharter/reference/hc_connect.md)
shares the day and X zoom with Daily activity; each legend item controls
its matching series in the charts and value boxes. The colors and fonts
come from
[`bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html),
which can also read `_brand.yml`. The [Themes
article](https://jkunst.com/highcharter/articles/themes.html#inherit-a-shiny-apps-theme)
shows this same app and its complete source.

[Open the app in its own
tab](https://jkunst.com/highcharter/live/theme/index.md) · [View app.R
on
GitHub](https://github.com/jbkunst/highcharter/blob/main/inst/examples/theme/app.R)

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
