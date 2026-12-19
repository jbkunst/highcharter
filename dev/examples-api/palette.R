# Keep hydro blue, wind green and solar gold in both light and dark mode.
# Clear the theme's fixed series colors so the browser can switch palettes.
highcharts_demo() |>
  hc_add_theme(hc_theme()) |>
  hc_palette(
    light = list(colors = c("#21618C", "#11765D", "#986400")),
    dark = list(colors = c("#79C6F5", "#76D7AB", "#FFD166"))
  )
