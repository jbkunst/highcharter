# Rscript tests/browser/themes.R /tmp/themes.html (with highcharter installed)
library(highcharter)
library(htmltools)

destination <- commandArgs(trailingOnly = TRUE)[[1]]

hc_set_theme("bloom")
series <- list(list(data = c(1, 3, 2)))
charts <- tagList(
  highchart(elementId = "bloom") |> hc_add_series(data = c(1, 3, 2)),
  highchart(
    elementId = "axes",
    hc_opts = list(
      series = series,
      yAxis = list(list(), list(opposite = FALSE))
    )
  ),
  highchart(elementId = "other", theme = hc_theme("ft")) |>
    hc_add_series(data = c(1, 3, 2))
)
charts <- tagList(
  charts,
  lapply(c("hcrt", "smpl", "carbon", "cloudscape"), function(name) {
    tagList(
      highchart(theme = hc_theme(name), elementId = paste0(name, "-points")) |>
        hc_chart(type = "scatter") |>
        hc_add_series(data = c(1, 3, 2)) |>
        hc_add_series(data = c(2, 1, 3)),
      highchart(theme = hc_theme(name), elementId = paste0(name, "-cells")) |>
        hc_add_series(
          type = "heatmap",
          data = list(list(0, 0, 1), list(1, 0, 2))
        )
    )
  })
)

# Read the same real-data recipe used by the Themes article.
examples <- new.env(parent = globalenv())
sys.source(
  system.file("examples", "themes", "datawrapper.R", package = "highcharter"),
  envir = examples
)
right_axis <- examples$datawrapper_line |>
  hc_yAxis(
    opposite = TRUE,
    labels = list(align = NULL, x = NULL, y = NULL, reserveSpace = TRUE)
  )
occupants <- aggregate(casualties ~ occupants, examples$seatbelts, sum)
inverted_bars <- hchart(occupants, "bar", hcaes(occupants, casualties)) |>
  hc_add_theme("datawrapper") |>
  hc_title(text = "Road casualties by seat") |>
  hc_subtitle(text = "People killed or seriously injured · 1979–1984 total") |>
  hc_xAxis(title = list(text = "")) |>
  hc_yAxis(
    title = list(text = ""),
    labels = list(align = NULL, x = NULL, y = NULL, reserveSpace = TRUE)
  ) |>
  hc_size(height = 360) |>
  hc_legend(enabled = FALSE)

variants <- c(
  examples$datawrapper_examples,
  list(right = right_axis, bars = inverted_bars)
)
previews <- list()
axis_cases <- list()
for (width in c(760, 360)) {
  for (name in names(variants)) {
    chart <- variants[[name]]
    chart$elementId <- paste0("dw-", name, "-", width)
    panel <- tags$section(
      style = paste0("width:", width, "px; max-width:100%; margin-bottom:24px"),
      tags$h2(paste(name, "—", width, "px")),
      chart
    )
    if (name %in% c("right", "bars")) {
      axis_cases <- tagList(axis_cases, panel)
    } else {
      previews <- tagList(previews, panel)
    }
  }
}
explicit <- highchart(theme = "datawrapper", elementId = "dw-explicit") |>
  hc_add_series(data = c(-5, 6, 2)) |>
  hc_xAxis(gridLineWidth = 1) |>
  hc_yAxis(
    min = -10,
    max = 10,
    gridLineColor = "#AABBCC",
    labels = list(align = "right", x = -12, y = 3, reserveSpace = TRUE)
  )
neighbor <- highchart(theme = "smpl", elementId = "dw-neighbor") |>
  hc_add_series(data = c(1, 3, 2))

compact_chart <- function(id, height, type) {
  highchart(elementId = id, height = height, theme = "sparkline") |>
    hc_add_series(type = type, data = as.numeric(tail(AirPassengers, 12))) |>
    hc_xAxis(categories = month.abb)
}

compact_fixtures <- function(
  mode,
  background,
  foreground,
  primary,
  on_primary
) {
  tagList(
    tags$table(
      style = paste0(
        "--bs-body-bg:",
        background,
        ";--bs-body-color:",
        foreground,
        ";--bs-primary:",
        primary,
        ";background:",
        background,
        ";color:",
        foreground
      ),
      tags$tr(tags$td(
        style = "width:240px",
        compact_chart(
          paste0(mode, "-cell"),
          30,
          "line"
        )
      ))
    ),
    lapply(c("area", "column"), function(type) {
      tags$div(
        class = "bslib-value-box",
        style = paste0(
          "width:240px;--bs-primary:",
          primary,
          ";background:var(--bs-primary);color:",
          on_primary
        ),
        tags$div(
          class = "value-box-showcase",
          compact_chart(paste0(mode, "-", type), 70, type)
        )
      )
    })
  )
}
charts <- tagList(
  charts,
  compact_fixtures("light", "#ffffff", "#212529", "#365CF5", "#ffffff"),
  compact_fixtures("dark", "#181B24", "#E8EAF0", "#C98245", "#181B24"),
  lapply(c("area", "areaspline"), function(type) {
    highchart(
      elementId = paste0("spark-numeric-", type),
      height = 70,
      theme = "sparkline"
    ) |>
      hc_add_series(type = type, data = c(4, 6, 9, 12, 8, 5))
  }),
  highchart(elementId = "spark-dates", height = 70, theme = "sparkline") |>
    hc_add_series(
      type = "area",
      data = c(4, 6, 9, 12, 8, 5),
      pointStart = datetime_to_timestamp(as.Date("2025-01-01")),
      pointInterval = 86400000
    ) |>
    hc_xAxis(type = "datetime"),
  compact_chart("spark-explicit", 70, "area") |>
    hc_chart(marginBottom = 4) |>
    hc_xAxis(categories = NULL, minPadding = 0.1, maxPadding = 0.1) |>
    hc_plotOptions(
      area = list(pointPlacement = "between", fillOpacity = 0.6)
    ) |>
    hc_tooltip(
      pointFormat = "{point.key}: {point.y} thousand",
      style = list(color = "#AA0033", textOutline = "none")
    )
)
checks <- tags$script(HTML(
  "
window.addEventListener('load', function() {
  function sides(id) {
    return HighcharterWidget.getChart(id).yAxis.map(axis => axis.side).join(',');
  }
  if (sides('bloom') !== '1' || sides('axes') !== '1,3' || sides('other') !== '3') {
    throw new Error('Incorrect axis position from theme or chart options');
  }
  ['hcrt', 'smpl', 'carbon', 'cloudscape'].forEach(name => {
    const scatter = HighcharterWidget.getChart(name + '-points');
    const heatmap = HighcharterWidget.getChart(name + '-cells');
    // Check the resolved symbol, including the native heatmap default.
    if (!scatter.series.every(series => series.symbol === 'circle') ||
        heatmap.series[0].symbol !== 'rect') {
      throw new Error(name + ': circles must not override rectangular heatmap cells');
    }
  });
  ['light-cell', 'light-area', 'light-column',
    'dark-cell', 'dark-area', 'dark-column'].forEach(id => {
    const chart = HighcharterWidget.getChart(id);
    if (chart.axes.some(axis => axis.visible) ||
        chart.tooltip.options.outside || chart.tooltip.options.borderWidth ||
        chart.axes.some(axis => axis.options.crosshair)) {
      throw new Error(id + ': unexpected axes, crosshair or tooltip framing');
    }
    if (chart.plotTop + chart.plotHeight !== chart.chartHeight) {
      throw new Error(id + ': the plot must reach the bottom of its container');
    }
    if (chart.renderTo.closest('.value-box-showcase') &&
        getComputedStyle(chart.renderTo).marginBottom !== '0px') {
      throw new Error(id + ': the widget must fill its showcase without extra CSS');
    }
    const points = chart.series[0].points;
    [[points[0], 'Jan'], [points[points.length - 1], 'Dec']].forEach(([point, month]) => {
      chart.tooltip.refresh(point);
      const label = chart.container.querySelector('.highcharts-tooltip text');
      if (!label || !label.textContent.includes(String(point.y))) {
        throw new Error(id + ': missing default tooltip at ' + month);
      }
      const context = chart.renderTo.closest('.bslib-value-box, table');
      const outline = label.querySelector('.highcharts-text-outline');
      if (!outline || getComputedStyle(outline).stroke !== getComputedStyle(context).backgroundColor ||
          getComputedStyle(label).fill !== getComputedStyle(context).color) {
        throw new Error(id + ': tooltip must inherit text and match the background');
      }
      const bounds = label.getBoundingClientRect();
      const container = chart.container.getBoundingClientRect();
      const tolerance = 1;
      if (bounds.left < container.left - tolerance ||
          bounds.right > container.right + tolerance ||
          bounds.top < container.top - tolerance ||
          bounds.bottom > container.bottom + tolerance) {
        throw new Error(id + ': tooltip clipped at ' + month);
      }
    });
  });
  ['spark-numeric-area', 'spark-numeric-areaspline', 'spark-dates',
    'light-area', 'dark-area'].forEach(id => {
    const chart = HighcharterWidget.getChart(id);
    [460, 320].forEach(width => {
      chart.setSize(width, 70, false);
      const points = chart.series[0].points;
      if (Math.abs(points[0].plotX) > 0.01 ||
          Math.abs(points[points.length - 1].plotX - chart.plotWidth) > 0.01) {
        throw new Error(id + ': the area must reach both edges at ' + width + 'px');
      }
      [points[0], points[points.length - 1]].forEach(point => {
        chart.tooltip.refresh(point);
        const text = chart.tooltip.label.element.getBoundingClientRect();
        const bounds = chart.container.getBoundingClientRect();
        if (text.left < bounds.left - 1 || text.right > bounds.right + 1) {
          throw new Error(id + ': edge tooltip clipped at ' + width + 'px');
        }
      });
    });
  });
  const changed = HighcharterWidget.getChart('dark-area');
  const card = changed.renderTo.closest('.bslib-value-box');
  card.style.setProperty('--bs-primary', '#235678');
  changed.tooltip.refresh(changed.series[0].points[4]);
  if (getComputedStyle(changed.tooltip.label.element.querySelector('.highcharts-text-outline')).stroke !==
      getComputedStyle(card).backgroundColor) {
    throw new Error('Sparkline outline did not follow the changed card background');
  }
  const custom = HighcharterWidget.getChart('spark-explicit');
  custom.tooltip.refresh(custom.series[0].points[0]);
  const label = custom.tooltip.label.element.querySelector('text');
  if (!label.textContent.includes('0: 417 thousand') ||
      label.querySelector('.highcharts-text-outline') ||
      getComputedStyle(label).fill !== 'rgb(170, 0, 51)' ||
      custom.marginBottom !== 4 || custom.series[0].options.pointPlacement !== 'between' ||
      custom.series[0].options.fillOpacity !== 0.6 ||
      custom.series[0].points[0].plotX <= 0 || custom.xAxis[0].options.minPadding !== 0.1 ||
      custom.xAxis[0].options.maxPadding !== 0.1) {
    throw new Error('Explicit sparkline chart options must override the preset');
  }
  document.body.dataset.status = 'passed';
});
"
))

datawrapper_checks <- tags$script(HTML(
  "
window.addEventListener('load', async function() {
  try {
    await document.fonts.ready;
    const chart = id => HighcharterWidget.getChart(id);
    const assert = (condition, message) => {
      if (!condition) throw new Error(message);
    };
    for (const width of [760, 360]) {
      for (const name of ['datawrapper', 'area']) {
        const c = chart('dw-' + name + '-' + width);
        const axis = c.yAxis[0];
        assert(c.chartWidth === width, name + ': incorrect preview width');
        assert(axis.options.labels.x === 4 && axis.options.labels.y === -4,
          name + ': incorrect inside label offsets');
        for (const position of axis.tickPositions) {
          const tick = axis.ticks[position];
          if (!tick.label || !tick.gridLine) continue;
          const label = tick.label.element.getBoundingClientRect();
          const grid = tick.gridLine.element.getBoundingClientRect();
          const box = c.renderTo.getBoundingClientRect();
          assert(label.top >= box.top && label.right <= box.right,
            name + ': clipped axis label');
          const subtitle = c.subtitle.element.getBoundingClientRect();
          assert(label.top >= subtitle.bottom + 2,
            name + ': the top tick must leave room below the subtitle');
          assert(label.bottom <= grid.top && grid.top - label.bottom < 9,
            name + ': the number must sit just above its own gridline');
          if (name === 'area') {
            const firstX = box.left + c.plotLeft + c.series[0].points[0].plotX;
            assert(label.right + 4 < firstX,
              'The filled area must not cover the inside axis labels');
          } else {
            assert(!c.series[0].points.some(point => {
              const x = box.left + c.plotLeft + point.plotX;
              const y = box.top + c.plotTop + point.plotY;
              return x >= label.left - 2 && x <= label.right + 2 &&
                y >= label.top - 2 && y <= label.bottom + 2;
            }), 'The line must remain clear of the inside labels');
          }
        }
        assert(c.xAxis[0].options.gridLineWidth === 0,
          name + ': vertical grid should be absent');
        assert(getComputedStyle(c.container).fontFamily.includes('Roboto'),
          name + ': Roboto was not applied');
        for (const index of [0, c.series[0].points.length - 1]) {
          const points = c.series.map(series => series.points[index]);
          c.tooltip.refresh(name === 'area' ? points : points[0]);
          await new Promise(resolve => requestAnimationFrame(resolve));
          const tooltip = c.tooltip.label.element.getBoundingClientRect();
          const box = c.renderTo.getBoundingClientRect();
          assert(tooltip.left >= box.left && tooltip.right <= box.right &&
            tooltip.top >= box.top && tooltip.bottom <= box.bottom,
            name + ': tooltip was clipped at an edge');
          if (name === 'area') {
            const table = c.tooltip.label.text.element;
            assert(table.querySelectorAll('tr').length === 3,
              'The shared tooltip must show all three occupant groups');
          }
          c.tooltip.hide(0);
        }
      }
      const before = chart('dw-smpl-' + width);
      const after = chart('dw-datawrapper-' + width);
      assert(before.yAxis[0].min === after.yAxis[0].min &&
        before.yAxis[0].max === after.yAxis[0].max &&
        before.xAxis[0].min === after.xAxis[0].min &&
        before.xAxis[0].max === after.xAxis[0].max &&
        before.series[0].color === after.series[0].color,
        'Line comparison must keep its range and series color');
      assert(JSON.stringify(before.series[0].options.data) ===
        JSON.stringify(after.series[0].options.data), 'Comparison data changed');
      const right = chart('dw-right-' + width).yAxis[0];
      const bars = chart('dw-bars-' + width).yAxis[0];
      assert(right.side === 1 && right.labelAlign === 'left',
        'Right-axis override should restore outward labels');
      assert(bars.horiz && bars.labelAlign === 'center',
        'Inverted bars should restore horizontal-axis labels');
      for (const axis of [right, bars]) {
        const box = axis.chart.renderTo.getBoundingClientRect();
        for (const tick of Object.values(axis.ticks)) {
          if (!tick.label) continue;
          const label = tick.label.element.getBoundingClientRect();
          assert(label.left >= box.left && label.right <= box.right &&
            label.top >= box.top && label.bottom <= box.bottom,
            'An outward axis label was clipped');
        }
      }
      const area = chart('dw-area-' + width);
      assert(area.legend.options.enabled === (width === 360),
        'Only the narrow area example needs a legend');
      if (width === 760) {
        assert(area.series.every(series => series.labelBySeries),
          'All three areas should have direct labels on the wide chart');
      }
    }
    const explicit = chart('dw-explicit');
    assert(explicit.yAxis[0].min === -10 &&
      explicit.yAxis[0].options.labels.x === -12 &&
      explicit.yAxis[0].options.gridLineColor === '#AABBCC' &&
      explicit.xAxis[0].options.gridLineWidth === 1,
      'Explicit chart options must override the preset');
    assert(chart('dw-neighbor').xAxis[0].options.gridLineWidth === 1,
      'The preset must not leak into the next chart');
    document.body.dataset.datawrapperTest = 'passed';
  } catch (error) {
    document.body.dataset.datawrapperTest = 'failed';
    document.body.dataset.datawrapperError = error.message;
    throw error;
  }
});
"
))
style <- tags$style(
  "body { margin: 0; font-family: sans-serif; } h2 { margin: 12px; }
  .value-box-showcase .html-widget { margin-bottom: 16px; }"
)
save_html(
  tagList(
    style,
    previews,
    axis_cases,
    explicit,
    neighbor,
    charts,
    checks,
    datawrapper_checks
  ),
  destination
)
save_html(
  tagList(style, previews),
  file.path(dirname(destination), "datawrapper-preview.html")
)
