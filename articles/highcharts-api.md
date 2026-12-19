# Highcharts API

## Translate Highcharts options to R

For the complete walkthrough with Palmer penguins, JavaScript objects
and nested R lists, see [JavaScript API
Basics](https://jkunst.com/highcharter/articles/highchartsjs-api-basics.md).

Tom Bishop’s legend example shows how to read the Highcharts API from R.
Start with one simulated year of hydro, wind and solar generation. Hover
over a month to compare the three sources in terawatt-hours (TWh). The
examples below use the same chart or summarize its data,
`monthly_generation`.

``` r

library(highcharter)

generation <- highcharter::monthly_generation
hc <- highcharts_demo()
hc
```

Place the source names next to the ends of their curves so readers can
identify them where they read the December values. In R, the top-level
option becomes
[`hc_legend()`](https://jkunst.com/highcharter/reference/hc_legend.md)
and the nested title object becomes a named list. [Highcharts legend
options](https://api.highcharts.com/highcharts/legend).

``` js
legend: {
  layout: 'proximate', align: 'right',
  title: { text: 'Source' }
}
```

``` r

hc |>
  hc_legend(
    layout = "proximate",
    align = "right",
    title = list(text = "Source")
  )
```

## Chart layout and type

Drag across June to September to inspect the two crossings between solar
and wind. Use **Reset zoom** to return to the full year.

``` r

hc |>
  hc_chart(zooming = list(type = "x")) |>
  hc_xAxis(minRange = 2)
```

To read the combined monthly total and each source’s contribution, see
the [stacked columns in the plot options
example](https://jkunst.com/highcharter/reference/hc_plotOptions.html#ref-examples).

## Title, subtitle, caption and credits

Use the title to pose a question, the subtitle to identify the simulated
data, and the caption to point out the months that answer the question.
The credits link to the dataset so readers can explore the numbers
themselves.

``` r

hc |>
  hc_title(text = "When does solar generation overtake wind?") |>
  hc_subtitle(text = "Simulated monthly electricity generation in TWh") |>
  hc_caption(
    text = "Solar generation exceeds wind generation in July and August.",
    align = "left"
  ) |>
  hc_credits(
    text = "Simulated data: highcharter",
    href = "https://jkunst.com/highcharter/reference/monthly_generation.html",
    enabled = TRUE
  )
```

## Axes, ticks and plot bands

For a quarterly review, label the four quarter ends while keeping all
twelve monthly observations available to hover. March is at position 2
because Highcharts numbers categories from zero.

``` r

hc |>
  hc_xAxis(
    tickPositions = c(2, 5, 8, 11),
    title = list(text = "Quarter ends")
  )
```

The dashed `plotLines` marker sits between June and July. Month
positions start at zero, so the boundary is at 5.5. Bold **Jul** marks
the first month when solar generation exceeds wind. The shaded
`plotBands` interval marks 180–210 TWh, where the wind and solar curves
cross.

``` r

hc |>
  hc_xAxis(
    labels = list(
      format = "{#if (eq value 'Jul')}<b>{value}</b>{else}{value}{/if}"
    ),
    plotLines = list(
      list(
        label = list(text = "Second half of the year"),
        color = "#526472",
        dashStyle = "Dash",
        width = 2,
        value = 5.5,
        zIndex = 1
      )
    )
  ) |>
  hc_yAxis(
    plotBands = list(
      list(
        from = 180,
        to = 210,
        color = "rgba(53, 183, 121, 0.12)",
        label = list(text = "180–210 TWh", align = "left")
      )
    )
  )
```

## Category order

Sum the twelve months for each source, then sort the totals from highest
to lowest.
[`hchart()`](https://jkunst.com/highcharter/reference/hchart.md) uses
that order for the columns.

``` r

annual <- sort(xtabs(twh ~ source, generation), decreasing = TRUE)
hchart(annual, name = "Annual generation") |>
  hc_yAxis(title = list(text = "Generation (TWh)")) |>
  hc_tooltip(valueSuffix = " TWh")
```

For another common adjustment, see [Keep other series visible on
hover](#keep-other-series-visible-on-hover).

For a layout with several pairs of axes, see [Multiple
axes](https://jkunst.com/highcharter/articles/multiple-axes.md).

## Legend & tooltip

Hover over July and then September. The crosshair marks the month and
the tooltip ranks the three sources by generation. Solar ranks above
wind in July; wind ranks above solar in September.

``` r

hc |>
  hc_xAxis(crosshair = TRUE) |>
  hc_tooltip(table = TRUE, sort = TRUE)
```

For a chart inside the tooltip, see [Charts inside
tooltips](https://jkunst.com/highcharter/articles/showcase.html#charts-inside-tooltips).

### HTML table legend

An external table can show December generation and the monthly minimum
and maximum for each source. Each button uses the series ID from
[`highcharts_demo()`](https://jkunst.com/highcharter/reference/highcharts_demo.md).
`hc_legend(enabled = FALSE)` hides the built-in legend. HTML supplies
the table and buttons, CSS styles their visible state, and the click
handler calls the native `series.setVisible()` toggle.

``` r

values <- split(generation$twh, generation$source)

tags <- htmltools::tags
toggle <- "const panel = this.closest('section');
  const chart = Highcharts.charts.find(c => c && panel.contains(c.renderTo));
  const series = chart.get(this.dataset.series);
  series.setVisible();
  this.setAttribute('aria-pressed', String(series.visible));"

tags$section(
  hc |> hc_legend(enabled = FALSE),
  tags$style(".source-legend button[aria-pressed=false] { opacity: 0.55; }"),
  tags$table(
    class = "source-legend",
    tags$caption("Monthly generation (TWh)"),
    tags$thead(tags$tr(lapply(c("Source", "December", "Min", "Max"), tags$th))),
    tags$tbody(lapply(names(values), function(source) {
      x <- values[[source]]
      tags$tr(
        tags$th(tags$button(
          source,
          type = "button",
          `data-series` = source,
          `aria-pressed` = "true",
          onclick = toggle
        )),
        tags$td(tail(x, 1)),
        tags$td(min(x)),
        tags$td(max(x))
      )
    }))
  )
)
```

| Source | December | Min | Max |
|--------|----------|-----|-----|
| Hydro  | 344      | 323 | 407 |
| Wind   | 256      | 184 | 280 |
| Solar  | 71.8     | 62  | 208 |

Monthly generation (TWh) {.table .source-legend}

To link legends, tooltips or zoom across separate widgets, use
highcharter’s
[`hc_connect()`](https://jkunst.com/highcharter/reference/hc_connect.md)
helper. The [Connected
charts](https://jkunst.com/highcharter/articles/connected-charts.md)
article links monthly generation, quarterly columns and an annual pie
through their legends.

## Save an SVG from R

To include the generation chart in a report, save the widget to a
temporary HTML file and let a local Chrome or Chromium render it. This
example uses the `chromote` package. The resulting SVG scales to print
size and can be opened on its own.

``` r

save_chart_svg <- function(chart, path) {
  page <- tempfile(fileext = ".html")
  htmlwidgets::saveWidget(chart, page, selfcontained = FALSE)

  browser <- chromote::ChromoteSession$new()
  on.exit(browser$close())
  file_path <- normalizePath(page, winslash = "/")
  browser$go_to(paste0("file:///", sub("^/", "", file_path)))
  svg <- browser$Runtime$evaluate(
    "Highcharts.charts.find(Boolean).exporting.getSVG()",
    returnByValue = TRUE
  )
  if (!is.null(svg$exceptionDetails)) {
    stop(svg$result$description)
  }
  writeLines(enc2utf8(svg$result$value), path, useBytes = TRUE)
}

save_chart_svg(highcharts_demo(), "monthly-generation.svg")
```

## Keep other series visible on hover

Move the pointer over a source to inspect it. An inactive opacity of one
keeps the other sources visible at full strength for comparison.

``` r

hc |> hc_plotOptions(series = list(states = list(inactive = list(opacity = 1))))
```

## Responsive layout

On a wide chart, the legend sits beside the curves. At 500 px or less,
it moves below the plot to give the months more room. Readers can still
toggle any source.

``` r

hc |>
  hc_legend(layout = "proximate", align = "right") |>
  hc_responsive(
    rules = list(list(
      condition = list(maxWidth = 500),
      chartOptions = list(
        legend = list(
          layout = "horizontal",
          align = "center",
          verticalAlign = "bottom"
        )
      )
    ))
  )
```
