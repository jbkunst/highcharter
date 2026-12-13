# Build the Highcharts bundle

From this directory, run:

```sh
npm ci
npm run build
```

Commit the generated base bundle and `inst/htmlwidgets/lib/stock-tools/`
with the build sources.
Installing or using the R package does not require Node.js.

`entry.js` selects the official chart and feature modules. Stock, Maps and Gantt extend
the same Highcharts instance as standard charts. Keep Boost last among the module imports.
`build.mjs` also creates the optional Stock Tools addon from the official indicators,
advanced annotations and toolbar assets. Third-party plugins remain separate.
The base imports include `data-sorting`, which Highcharts v13 separated from
core. Both ordinary widgets and Stock Tools use that same module instance.

For a Highcharts release upgrade, use the [maintainer command](../readme.md#update-highcharts)
from the repository root. The build updates all widget YAML versions automatically.

To exercise the installed R package, run `Rscript dev/R/build-bundle-gallery.R` from
the repository root and open `dev/highcharts-bundle/preview/bundle-gallery.html`.
The gallery covers the shared data shapes,
specialized series, Stock Tools and mixed widgets. Use Tab and the arrow keys on the first
chart to check keyboard navigation.

For a compact mixed-widget preview, run `Rscript preview-grid.R` from this
directory and open `preview/index.html`.

The Stock Tools bundle captures its own Highcharts defaults after its modules
load. The Stock Tools widget restores those defaults before applying the theme
and chart options. The base widgets continue to use the base bundle defaults
when both widget types appear on the same page.
Run `Rscript tests/browser/stock-tools.R /tmp/stock-tools.html` with the
package installed to check the toolbar alongside an ordinary Stock chart.

Run `Rscript tests/browser/highcharts-bundle.R dev/highcharts-bundle/preview/v13`
from the repository root with the updated package installed. It uses chromote
and Chrome to check base-only and mixed Stock Tools pages: data sorting before
and after updates, gauges and polar resize, HTML labels, keyboard navigation,
local SVG/PNG and CSV export, and `hc_connect()` hover, zoom and legend events.
The generated pages and screenshots remain in the ignored preview directory.
See the [13.1.1 validation record](validation-13.1.1.md) for the completed
checks and remaining coverage from this upgrade.
