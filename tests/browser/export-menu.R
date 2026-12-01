# Rscript tests/browser/export-menu.R /tmp/export-menu
# Open both generated pages; switch color mode, hover/open the menu and Tab
# through the chart. The bslib page keeps the same charts in both color modes.
library(highcharter)
library(htmltools)

destination <- commandArgs(trailingOnly = TRUE)[[1L]]
dir.create(destination, recursive = TRUE, showWarnings = FALSE)

# The same assertions run on load and after a live Bootstrap mode change.
checks <- tags$script(HTML(
  "
window.addEventListener('load', function () {
  function check() {
    const expected = {
      plain: ['rgba(0, 0, 0, 0)', 'rgb(102, 102, 102)'],
      custom: ['rgb(255, 228, 181)', 'rgb(160, 32, 240)'],
      override: ['rgb(255, 255, 0)', 'rgb(0, 128, 0)']
    };
    document.querySelectorAll('.highchart').forEach(el => {
      const box = el.querySelector('.highcharts-button-box');
      const symbol = el.querySelector('.highcharts-button-symbol');
      const probe = document.createElement('span');
      probe.style.color = 'var(--bs-body-color)';
      el.append(probe);
      const colors = expected[el.id] || [
        'rgba(0, 0, 0, 0)', getComputedStyle(probe).color
      ];
      probe.remove();
      if (getComputedStyle(box).fill !== colors[0] ||
          getComputedStyle(symbol).stroke !== colors[1] ||
          getComputedStyle(symbol).fill !== colors[1]) {
        document.body.dataset.exportMenuTest = 'failed';
        throw Error('Unexpected export button colors: ' + el.id);
      }
    });
    document.body.dataset.exportMenuTest = 'passed';
  }
  check();
  new MutationObserver(check).observe(document.documentElement, {
    attributes: true, attributeFilter: ['data-bs-theme']
  });
});
"
))

chart <- function(id, theme = getOption("highcharter.theme")) {
  highchart(elementId = id, theme = theme, height = 280) |>
    hc_add_series(data = c(1, 3, 2), name = "Observations") |>
    hc_exporting(enabled = TRUE) |>
    hc_title(text = id)
}

save_html(
  tagList(
    tags$style("body { background: #f1f3f5; max-width: 800px; }"),
    chart("plain"),
    chart(
      "custom",
      hc_theme(
        navigation = list(
          buttonOptions = list(
            symbolStroke = "#a020f0",
            symbolFill = "#a020f0",
            theme = list(fill = "#ffe4b5")
          )
        )
      )
    ),
    chart("override") |>
      hc_exporting(
        buttons = list(
          contextButton = list(
            symbolStroke = "#008000",
            symbolFill = "#008000",
            theme = list(fill = "#ffff00")
          )
        )
      ),
    checks
  ),
  file.path(destination, "plain.html")
)

save_html(
  bslib::page_fluid(
    theme = bslib::bs_theme(version = 5),
    title = "Export menu color modes",
    bslib::input_dark_mode(mode = "light"),
    chart("bootstrap-default"),
    chart("bootstrap-preset", hc_theme("bslib")),
    checks
  ),
  file.path(destination, "bslib.html")
)
