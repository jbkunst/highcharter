library(highcharter)
hc_set_theme("hcrt")

locales <- c(
  "Spanish (Chile)" = "es-CL",
  "French" = "fr-FR",
  "Portuguese (Brazil)" = "pt-BR",
  "Norwegian (Bokmal)" = "nb-NO",
  "Simplified Chinese" = "zh-CN",
  "Japanese" = "ja-JP"
)
old <- options("highcharter.lang")
charts <- lapply(names(locales), function(language) {
  hc_set_language(locales[[language]])
  highchart(type = "stock") |>
    hc_add_series(head(AirPassengers, 36), name = "Passengers") |>
    # Raise the chart's stacking context while its export menu is open.
    hc_chart(
      events = list(
        exportMenuShown = JS(
          "function () { this.container.style.zIndex = '1'; }"
        ),
        exportMenuHidden = JS(
          "function () { this.container.style.zIndex = '0'; }"
        )
      )
    ) |>
    hc_title(text = language) |>
    # Permit one-month ranges with monthly observations.
    hc_xAxis(crosshair = TRUE, minRange = 28 * 86400000) |>
    hc_yAxis(title = list(text = NULL)) |>
    hc_legend(enabled = FALSE) |>
    hc_navigator(enabled = FALSE) |>
    hc_scrollbar(enabled = FALSE) |>
    hc_rangeSelector(enabled = TRUE, selected = 5) |>
    hc_tooltip(
      xDateFormat = "%[B] %Y",
      valueDecimals = 0,
      outside = TRUE,
      split = FALSE
    ) |>
    hc_exporting(enabled = TRUE) |>
    hc_connect("chart-language", sync = c("hover", "zoom")) |>
    hc_size(height = 380)
})
options(old)

language_grid <- htmltools::browsable(htmltools::tagList(
  htmltools::tags$meta(
    name = "viewport",
    content = "width=device-width, initial-scale=1"
  ),
  htmltools::tags$style(
    ".chart-language-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 1rem; }
     .chart-language-grid > div { min-width: 0; }
     @media (max-width: 575px) { .chart-language-grid { grid-template-columns: 1fr; } }"
  ),
  htmltools::div(class = "chart-language-grid", charts),
  htmltools::tags$p(
    "Japanese interface labels are AI-generated translations, not human-reviewed. Localized dates use the browser's Intl formatting."
  )
))

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(language_grid)
}
language_grid
