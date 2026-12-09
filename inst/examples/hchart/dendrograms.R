# Compare merge heights and native treegraph layouts.
# From the checkout, first run pkgload::load_all(".").
library(highcharter)

## ---- dendrogram-data ----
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

## ---- dendrogram-heights ----
heights <- hchart(fit, dataLabels = list(rotation = -45, y = 35)) |>
  hc_title(text = "Dendrogram: merge heights") |>
  hc_chart(marginBottom = 100)

## ---- dendrogram-tree ----
tree <- hchart(fit, type = "treegraph") |>
  hc_title(text = "Dendrogram: native treegraph") |>
  hc_subtitle(text = "Spacing represents tree depth, not merge height")

## ---- dendrogram-preview ----
dendrogram_heights <- htmltools::tags$section(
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
  heights
)

dendrogram_comparison <- htmltools::browsable(htmltools::tagList(
  htmltools::tags$meta(
    name = "viewport",
    content = "width=device-width, initial-scale=1"
  ),
  dendrogram_heights,
  tree
))

if (interactive() && !isTRUE(getOption("knitr.in.progress"))) {
  print(dendrogram_comparison)
}
dendrogram_comparison
