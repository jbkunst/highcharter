library(shiny)
library(bslib)
library(highcharter)


gas <- datasets::UKgas
years <- unique(floor(as.numeric(time(gas))))
quarters <- c("Jan-Mar", "Apr-Jun", "Jul-Sep", "Oct-Dec")
quarter_colors <- c(
  "Jan-Mar" = "#a44420",
  "Apr-Jun" = "#537c67",
  "Jul-Sep" = "#22679b",
  "Oct-Dec" = "#836799"
)

# UKgas is measured in millions of therms; use billions in every view.
usage <- matrix(as.numeric(gas) / 1000, ncol = 4, byrow = TRUE)
annual <- rowSums(usage)
latest <- tail(usage, 1)[1, ]
peak <- which.max(latest)
last_year <- max(years)

chart_base <- function(title, takeaway, caption) {
  heading <- list(fontSize = "17px", fontWeight = "600")
  highchart() |>
    hc_chart(
      plotBorderWidth = 0,
      marginTop = 60,
      animation = FALSE,
      events = list(
        load = htmlwidgets::JS(
          "function () { Shiny.setInputValue(this.renderTo.id + '_ready', true, {priority:'event'}); }"
        )
      )
    ) |>
    hc_title(
      text = title,
      align = "left",
      floating = TRUE,
      verticalAlign = "top",
      y = 16,
      style = heading
    ) |>
    hc_subtitle(
      text = takeaway,
      align = "left",
      floating = TRUE,
      verticalAlign = "top",
      y = 16,
      style = heading
    ) |>
    hc_legend(itemStyle = list(fontSize = "14px")) |>
    hc_caption(text = caption, align = "left") |>
    hc_plotOptions(
      series = list(
        animation = FALSE,
        states = list(inactive = list(enabled = FALSE))
      )
    )
}

time_axis <- function(chart) {
  chart |>
    hc_xAxis(
      min = min(years),
      max = last_year,
      tickPixelInterval = 80,
      allowDecimals = FALSE,
      gridLineWidth = 0,
      plotBands = list(list(
        from = last_year - 4.5,
        to = last_year + 0.5,
        className = "final-years",
        color = "rgba(70, 101, 148, 0.12)"
      ))
    ) |>
    hc_yAxis(min = 0, gridLineWidth = 1, title = list(text = "Billion therms"))
}

quarter_points <- lapply(seq_along(quarters), function(q) {
  list(
    name = quarters[q],
    y = latest[q],
    color = unname(quarter_colors[quarters[q]]),
    className = if (q == peak) "highlight" else "context"
  )
})

build_trend <- function() {
  chart <- chart_base(
    "UK gas use by quarter",
    sprintf(
      "%s use grew %.1f-fold, %d to %d",
      quarters[peak],
      latest[peak] / usage[1, peak],
      min(years),
      last_year
    ),
    sprintf(
      "%s use rose from %.2f to %.2f billion therms between %d and %d.",
      quarters[peak],
      usage[1, peak],
      latest[peak],
      min(years),
      last_year
    )
  ) |>
    time_axis() |>
    hc_chart(marginRight = 66) |>
    hc_tooltip(shared = TRUE, table = TRUE, valueDecimals = 2)
  for (q in seq_along(quarters)) {
    chart <- chart |>
      hc_add_series(
        type = "line",
        name = quarters[q],
        color = unname(quarter_colors[quarters[q]]),
        className = if (q == peak) "highlight" else "context",
        pointStart = min(years),
        data = usage[, q],
        marker = list(enabled = FALSE),
        dataLabels = list(
          enabled = TRUE,
          align = "left",
          x = 4,
          crop = FALSE,
          overflow = "allow",
          allowOverlap = TRUE,
          format = "{series.name}",
          filter = list(property = "x", operator = "==", value = last_year)
        )
      )
  }
  chart
}

build_totals <- function() {
  high <- which.max(annual)
  points <- lapply(seq_along(years), function(i) {
    list(
      x = years[i],
      y = annual[i],
      className = if (i == high) "highlight" else "context"
    )
  })
  chart_base(
    "Annual UK gas use",
    sprintf("Annual use peaked in %d", years[high]),
    sprintf(
      "Annual use reached %.2f billion therms in %d, %.1f times the %d total.",
      annual[high],
      years[high],
      annual[high] / annual[1],
      min(years)
    )
  ) |>
    time_axis() |>
    hc_add_series(
      name = "Annual use",
      type = "column",
      data = points,
      color = "#407989",
      showInLegend = FALSE,
      dataLabels = list(
        enabled = TRUE,
        format = "{y:.2f}",
        filter = list(property = "x", operator = "==", value = years[high])
      )
    ) |>
    hc_tooltip(valueDecimals = 2, valueSuffix = " billion therms")
}

build_ranking <- function() {
  runner_up <- order(latest, decreasing = TRUE)[2]
  chart_base(
    sprintf("Quarterly gas use in %d", last_year),
    sprintf("%s had the highest consumption", quarters[peak]),
    sprintf(
      "%s used %.0f%% more gas than %s, the next-highest quarter.",
      quarters[peak],
      100 * (latest[peak] / latest[runner_up] - 1),
      quarters[runner_up]
    )
  ) |>
    hc_xAxis(
      type = "category",
      labels = list(style = list(fontSize = "14px"))
    ) |>
    hc_yAxis(
      min = 0,
      gridLineWidth = 1,
      title = list(text = "Billion therms")
    ) |>
    hc_add_series(
      name = "Gas use",
      type = "bar",
      data = quarter_points[order(latest, decreasing = TRUE)],
      showInLegend = FALSE,
      dataLabels = list(enabled = TRUE, format = "{y:.2f}")
    ) |>
    hc_tooltip(valueDecimals = 2, valueSuffix = " billion therms")
}

build_share <- function() {
  chart_base(
    sprintf("Share of gas use in %d", last_year),
    sprintf(
      "%s accounted for %.0f%% of the year",
      quarters[peak],
      100 * latest[peak] / sum(latest)
    ),
    sprintf(
      "%s accounted for %.0f%% of gas use in %d, up from %.0f%% in %d.",
      quarters[peak],
      100 * latest[peak] / sum(latest),
      last_year,
      100 * usage[1, peak] / annual[1],
      min(years)
    )
  ) |>
    hc_chart(
      events = list(
        render = htmlwidgets::JS(
          "function () {
        const series = this.get('quarter-shares');
        const size = this.container.classList.contains('donut') ? '42%' : '0%';
        if (!series || series.options.innerSize === size) return;
        series.options.innerSize = size;
        series.isDirty = true;
        const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        this.redraw(reduced ? false : { duration: 420 });
      }"
        )
      )
    ) |>
    hc_add_series(
      id = "quarter-shares",
      type = "pie",
      name = "Gas use",
      data = quarter_points,
      size = "85%",
      innerSize = "0%",
      showInLegend = TRUE,
      dataLabels = list(
        enabled = TRUE,
        distance = -25,
        format = "{point.name}<br>{point.percentage:.0f}%"
      )
    ) |>
    hc_tooltip(pointFormat = "{point.percentage:.1f}% of annual use")
}

views <- list(
  trend = build_trend,
  totals = build_totals,
  ranking = build_ranking,
  share = build_share
)

design_steps <- c(
  "Soften gridlines" = "soft-grid",
  "Label data directly" = "direct",
  "Emphasize the key comparison" = "focused",
  "Improve the title" = "takeaway",
  "Shade a reference period" = "period",
  "Caption: Explain the comparison" = "caption",
  "Use a donut (pie only)" = "donut"
)

ui <- page_sidebar(
  theme = bs_theme(version = 5),
  fillable = TRUE,
  fillable_mobile = TRUE,
  window_title = "Dashboard redesign",
  sidebar = bslib::sidebar(
    title = "Dashboard redesign",
    width = 260,
    checkboxGroupInput("edits", "Design checklist", choices = design_steps),
    div(
      class = "d-flex gap-3",
      actionLink("select_all", "Select all"),
      actionLink("clear_all", "Clear all")
    ),
    tags$small(
      "Try one edit at a time, or select all to compare the full redesign with the original."
    )
  ),
  tags$head(tags$style(HTML(
    r"(
.chart-grid .highcharts-yaxis-grid .highcharts-grid-line {
  stroke: #bec7cd;
  transition: stroke 420ms ease;
}
.chart-grid .soft-grid .highcharts-yaxis-grid .highcharts-grid-line {
  stroke: #d5dce0;
}
.chart-grid .highcharts-legend,
.chart-grid .highcharts-data-labels,
.chart-grid .highcharts-series,
.chart-grid .highcharts-legend-item {
  transition: opacity 420ms ease;
}
.chart-grid .highcharts-data-labels { opacity: 0; }
.chart-grid .direct .highcharts-legend { opacity: 0; pointer-events: none; }
.chart-grid .direct .highcharts-data-labels { opacity: 1; }
.chart-grid .focused .context.highcharts-series,
.chart-grid .focused .context.highcharts-legend-item,
.chart-grid .focused.direct .context.highcharts-data-labels { opacity: .28; }
.chart-grid .highcharts-title,
.chart-grid .highcharts-subtitle,
.chart-grid .highcharts-caption,
.chart-grid .final-years { transition: opacity 420ms ease; }
.chart-grid .highcharts-subtitle,
.chart-grid .highcharts-caption,
.chart-grid .final-years,
.chart-grid .takeaway .highcharts-title { opacity: 0; }
.chart-grid .takeaway .highcharts-subtitle,
.chart-grid .caption .highcharts-caption,
.chart-grid .period .final-years { opacity: 1; }
.chart-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 340px), 1fr));
  grid-auto-rows: minmax(280px, 1fr);
  gap: .75rem;
  min-height: 0;
  overflow-y: auto;
}
.chart-grid > .card { min-width: 0; min-height: 0; }
@media (min-width: 1180px) {
  .chart-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
}
.chart-grid .highcharts-point { transition: opacity 420ms ease; }
.chart-grid .focused .highcharts-point.context { opacity: .28; }
@media (prefers-reduced-motion: reduce) {
  .chart-grid * { transition-duration: 0s !important; }
}
)"
  ))),
  div(
    class = "chart-grid html-fill-item",
    lapply(names(views), function(id) {
      card(
        class = "border-0 shadow-none",
        card_body(padding = 0, highchartOutput(id, height = "100%"))
      )
    })
  )
)

server <- function(input, output, session) {
  for (id in names(views)) {
    local({
      chart_id <- id
      output[[chart_id]] <- renderHighchart(views[[chart_id]]())
      observe({
        req(input[[paste0(chart_id, "_ready")]])
        highchartProxy(chart_id, session) |>
          hcpxy_update(
            chart = list(
              className = paste(c("gas-design", input$edits), collapse = " ")
            )
          )
      })
    })
  }

  observeEvent(input$select_all, {
    updateCheckboxGroupInput(session, "edits", selected = unname(design_steps))
  })

  observeEvent(input$clear_all, {
    updateCheckboxGroupInput(session, "edits", selected = character(0))
  })
}

shinyApp(ui, server)
