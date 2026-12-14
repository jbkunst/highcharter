# Highcharts 13.1.1 validation

Validated on December 13, 2026, with R 4.6.2 on Windows 11 and Chrome
158.0.8127.108. The initial local checks ran with R package version 13.1.0;
the version was subsequently corrected to 0.13.1.0 in metadata and documentation only.
The tested R implementation and JavaScript bundles are unchanged.
`npm view highcharts dist-tags version --json` returned `latest: 13.1.1`, matching the
[official download page](https://www.highcharts.com/download/).

The original working tree was clean at `eec8e8a3`. The update preserves the
R API and the separate Highcharts licensing notices. NEWS records the
changes from 12.6.2 and migration details. The review covered the official
[13.0.0](https://changelog.highcharts.com/highcharts/13.0.0/),
[13.0.1](https://changelog.highcharts.com/highcharts/13.0.1/),
[13.0.2](https://changelog.highcharts.com/highcharts/13.0.2/),
[13.1.0](https://changelog.highcharts.com/highcharts/13.1.0/) and
[13.1.1](https://changelog.highcharts.com/highcharts/13.1.1/) release notes,
including the Stock upgrade notes. The standalone navigator option rename
does not affect the package's embedded Stock navigator.

## Completed

| Check | Result |
| --- | --- |
| Repository update command | `npm.cmd --prefix dev/highcharts-bundle run update -- 13.1.1` rebuilt the base bundle, Stock Tools addon, toolbar assets and widget YAML dependencies. |
| Reproducible build | `npm ci` followed by `npm run build`; a further build produced identical SHA-256 hashes for both JS bundles. npm reported zero vulnerabilities. |
| Missing-module regression | Before adding `data-sorting`, the highest value did not sort first. The same browser test now passes on base-only and mixed Stock Tools pages, including `setData()`. |
| Package check | `R CMD check --no-manual` on the built source archive: **Status: OK**, zero errors, warnings or notes. Examples, spelling and vignette rebuild passed. testthat: **1120 passed, 0 failed, 0 warnings, 0 skipped**. |
| Browser regression suite | `Rscript tests/browser/highcharts-bundle.R dev/highcharts-bundle/preview/v13` passed on both pages without uncaught JavaScript errors. |
| Stock Tools | Toolbar and indicator popup open; SMA computes values; ordinary Stock widgets stay separate; self-contained HTML includes its icons. |
| Gauges and polar charts | Render and resize; relative and pixel solid-gauge radii behave as documented. The packaged solid-gauge example renders with an inner/outer radius ratio of 0.6. |
| HTML labels and linked widgets | Multiline labels render and hide/show; shared HTML tooltips, crosshairs, zoom/reset and legend visibility propagate within `hc_connect()` groups only. |
| Accessibility | Accessibility objects and ARIA markup present; actual Chrome Tab/Right events focus a chart and advance to the next point. |
| Export | SVG content and CSV data verified; PNG files downloaded, checked for valid signatures and visually inspected. Stock Tools SVG and HTML-label SVG content also verified. Export-menu color checks pass on plain pages and Bootstrap light/dark modes. |
| Existing browser fixtures | `stock-tools.R`, `stock-tools-inline.R`, `language.R` and `export-menu.R` assertions passed. Tooltip-chart assertions passed with the pre-existing audio exception described below. |
| Bundle gallery and sizing | All **71** expected series types registered and instantiated. `tests/browser/sizing.R` passed browser/Viewer sizing, hidden panes, container resizing and mixed widgets. |
| Formatting | `air format .`, `air format --check .`, `Rscript dev/format-vignettes.R` and its `--check` mode passed; all 178 R chunks in 20 vignettes checked. `git diff --check` passed. |

The first package-check attempt stopped for missing suggested packages
`C50`, `CausalImpact`, `covr` and `igraphdata`. These and their dependencies
were installed in the ignored preview library before the successful check.
The source archive was built from current Git-tracked files plus non-ignored
new files in a temporary directory: Windows `R CMD build` otherwise copies
the large local `revdep` artifacts before applying `.Rbuildignore`.
No local artifacts were removed.

## Published site and CI review

The [pkgdown workflow](https://github.com/jbkunst/highcharter/actions/runs/49183319424)
successfully built webR, generated the site and deployed commit `7412a5b6`.
The published homepage and NEWS show highcharter **0.13.1.0**, and the browser
reports Highcharts **13.1.1**. `pkgdown::check_pkgdown()` found no problems.

* The homepage and standalone grid passed `test-home-grid.R` at 1280 and
  390 pixels: 179 initially visible scatter points, four stages, South America
  focus, country tooltips, percent stacks, shared HTML tables, full iframe
  height, matching article data and keyboard-operated code disclosures.
  Two stale expectations were corrected to follow the canonical article:
  country names appear in tooltips, and the recipe reads the packaged WDI
  extract instead of calling the World Bank API.
* NEWS links to the existing migration guide and the Highcharts 13 compatibility
  notes resolve. The licensing section follows Where to start on the homepage.
  Homepage and NEWS screenshots were reviewed.
* Published Stock, accessibility, connected-charts and chart-types articles
  rendered 6, 3, 4 and 57 charts respectively, without uncaught JavaScript
  exceptions, failed HTTP responses or horizontal page overflow. Stock Tools
  opened its indicator popup, calculated SMA values and generated SVG.
* The published Stock Shiny app loaded Highcharts 13.1.1 through webR. Explore
  April changed 53 weekly closes to 21 daily closes through the proxy while
  preserving the chart and navigator; All restored the weekly series.

The [R check workflow](https://github.com/jbkunst/highcharter/actions/runs/49183319410)
also passed for **0.13.1.0** on Linux with R 4.1.3 using
`--no-manual --as-cran`: no errors or warnings, **2 NOTEs**. The notes concern
unavailable suggested packages (`xgboost`, `CausalImpact`) and installed size
(9.7 MB). testthat reported **1114 passed, 1 skipped**; the skipped test needs
`xgboost`. This is separate from the complete local check above.

The site build retains the documented Pandoc warnings for iframe content in
the text export. Shinylive also warns that the deliberately pinned 0.10.12
assets fall outside its current default 0.11 series; the asset pin matches
the workflow's webR 0.6.0 image.

## Remaining coverage and known issue

* PDF manual generation was not run: `pdflatex` is unavailable, hence
  `--no-manual`. No CRAN submission or new tag was made.
* Screen-reader listening, Firefox/Safari, physical touch devices, client-side
  PDF export and remote export-server operation were not tested. PNG, SVG
  and CSV coverage does not imply those paths passed.
* `tests/browser/tooltip-charts.R` creates and destroys miniature charts
  rapidly. Its assertions pass, but Chrome reports six unhandled
  `InvalidStateError: AudioContext is closed` rejections from sonification.
  Replacing only the base JS with the committed 12.6.2 bundle reproduces the
  same six errors; this is pre-existing and remains outside this upgrade.

Generated HTML, screenshots, downloaded PNGs, the source archive and full R
check logs remain under the ignored `dev/highcharts-bundle/preview/` directory.
