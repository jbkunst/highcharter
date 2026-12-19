# Spell out the energy unit when screen readers announce each point.
highcharts_demo() |>
  hc_accessibility(
    point = list(valueDecimals = 1, valueSuffix = " terawatt-hours")
  )
