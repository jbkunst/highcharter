# Compare merge heights and native treegraph layouts.
# From the checkout, first run pkgload::load_all(".").
library(highcharter)
hc_set_theme("hcrt")

# The same nine bird families as the hchart article.
data("bird.families", package = "ape")
birds <- ape::keep.tip(
  bird.families,
  c(
    "Rheidae",
    "Casuariidae",
    "Struthionidae",
    "Phasianidae",
    "Numididae",
    "Odontophoridae",
    "Anhimidae",
    "Dendrocygnidae",
    "Anatidae"
  )
)
fit <- as.hclust(birds)
heights <- hchart(fit, dataLabels = list(rotation = -45, y = 35)) |>
  hc_title(text = "Dendrogram: merge heights") |>
  hc_chart(marginBottom = 100)
tree <- hchart(fit, type = "treegraph") |>
  hc_title(text = "Dendrogram: native treegraph") |>
  hc_subtitle(text = "Spacing represents tree depth, not merge height")

dendrogram_comparison <- htmltools::browsable(htmltools::tagList(
  htmltools::tags$meta(
    name = "viewport",
    content = "width=device-width, initial-scale=1"
  ),
  htmltools::tags$style(
    ".layout-comparison { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 1rem; }
     .layout-comparison > div { min-width: 0; }
     @media (max-width: 800px) { .layout-comparison { grid-template-columns: 1fr; } }"
  ),
  htmltools::tags$section(
    htmltools::tags$button(
      "Change branches",
      type = "button",
      class = "btn btn-outline-primary btn-sm",
      onclick = "
        const panel = this.closest('section');
        const chart = Highcharts.charts.find(c => c && panel.contains(c.renderTo));
        const series = chart.series[0], styles = ['orthogonal', 'curved', 'straight'];
        const next = (styles.indexOf(series.options.link.type) + 1) % styles.length;
        series.update({ link: { type: styles[next] } });
      "
    ),
    htmltools::div(class = "layout-comparison", heights, tree)
  )
))

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(dendrogram_comparison)
}
dendrogram_comparison
