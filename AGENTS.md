# Working on highcharter

Follow the [mAI principles](https://github.com/jbkunst/mai-principles).

Before making any changes, read the [development guide](dev/readme.md) and
follow the sections relevant to the task. This is required for package and
Highcharts updates as well as maintenance scripts, examples and the website.
The guide covers versioning, NEWS, each `dev/` directory and the build steps.

- Start with the smallest end-to-end example. Reuse the R helpers, htmlwidgets and the bundled Highcharts modules before introducing another dependency.
- When an `hchart()` method draws multiple lines that can be compared at the
  same x value, use `hc_tooltip(shared = TRUE, table = TRUE)` so each series
  gets a row. Count the data series being compared, not interval or annotation layers.
- For questions and reviews, inspect the relevant code and recommend one concrete approach with its main trade-off. Implement when requested. Keep commits, pushes and releases within the scope the maintainer has authorized.
- Keep code readable. Explain changes to the maintenance workflow in the developer README and user-visible package behavior in NEWS. Keep website layouts, gallery edits and documentation build details out of NEWS.
- Format R code with Air using the root `air.toml`. Run `air format .` and `air format --check .`; preserve the exclusions for generated files and local artifacts. See the [formatting guide](dev/readme.md#format-r-code).
- Format R code in vignettes with `Rscript dev/format-vignettes.R` and verify it with `Rscript dev/format-vignettes.R --check`.
- Use the base R pipe `|>` in website examples, including article code in `vignettes/` and runnable apps in `pkgdown/shiny/`.
- Prefer `hchart(data, type = ..., mapping = ...)` for data-frame examples when
  possible. Use explicit chart construction when the example teaches that API
  or needs series-specific setup.
- Treat `vignettes/from-data-to-charts.Rmd` as the source of truth for the
  homepage grid's data, R chart definitions, captions, themes and states. Start
  every change to the homepage charts in that article, then regenerate and
  review both the article and homepage. Keep its explanation in sync when
  changing playback or layout. The grid adapter extracts the article with
  `knitr::purl()`; do not introduce a second data or chart recipe in `dev/`.
- Before pushing, fetch the remote and inspect incoming commits, outgoing
  commits and local changes so the working branch stays synchronized.
- Match validation to the change. Run an R example for an R helper. For rendering, keyboard navigation or resize, also exercise the output in a browser. For an issue, try its reproducible example and report what was observed.
- When adding a theme with a new font family, decide whether to bundle its Latin subset for offline use. Record the choice in the theme change. Add a monospace companion only when a theme uses it. See the [theme maintenance guide](dev/readme.md#maintain-theme-presets).
- Place each new public help topic in the `_pkgdown.yml` section where a user would look for it. Reuse an existing selector when it fits and run `pkgdown::check_pkgdown()` after updating the documentation.

## Licensing

Keep the licensing notice visible when changing the README, package metadata,
R help, or bundled JavaScript. In the README (the pkgdown homepage), keep
`Licensing` immediately after `Where to start`. The README, `DESCRIPTION` and
`?highcharter` must distinguish the MIT-licensed R wrapper from the Highcharts
JavaScript library used to render every chart. Keep the links to Highsoft's
commercial and personal/educational terms in the README and package help.
Preserve upstream copyright and license notices when rebuilding the bundles.

## Highcharts updates

Keep the R package and JavaScript library versions distinct:

- **highcharter (R): `0.MAJOR.MINOR.REVISION`. Always retain the leading `0`**
  in `DESCRIPTION` and the `NEWS.md` release heading. For example, `0.13.1.0`.
- **Highcharts JS: `MAJOR.MINOR.PATCH`, without highcharter's leading `0`.**
  Record its exact version in the npm manifests, widget dependencies and the
  `Bundled Highcharts JS` line in NEWS. For example, `13.1.1`.
- Take `MAJOR.MINOR` from Highcharts JS. The R revision is independent of the
  JavaScript patch; start it at zero when adopting a new `MAJOR.MINOR` line.
- In NEWS for `0.13.1.0`, clarify that the existing highcharter migration
  guide from the `0.12.6.x` line remains valid. Describe Highcharts JS 13
  adjustments as compatibility notes; this bundle update introduces no
  additional R API migration.

Follow the [package versioning rule and NEWS format](dev/readme.md#package-versioning) when preparing a highcharter release.
Use the [bundle update instructions](dev/readme.md#update-highcharts) when adopting a Highcharts release.
Every Highcharts JS update, including a patch, also requires
[regenerating the R API](dev/readme.md#generate-the-highcharts-r-api).
Generate `hc_<option>()` for each public top-level chart configuration option
in the pinned Highcharts API. Pass nested options through their parent helper.
Document deliberate exceptions in the generator and review additions, renames
and removals before completing the update.
Edit the module selection in `dev/highcharts-bundle/entry.js` and regenerate the compiled JavaScript.
The [bundle guide](dev/highcharts-bundle/README.md) covers the build and the mixed-widget grid.
