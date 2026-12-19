# Simulated monthly electricity generation

One illustrative year of hydro, wind and solar generation. Each source
follows a seasonal curve. The values do not represent a particular
country.

## Usage

``` r
monthly_generation
```

## Format

A data frame with 36 rows and three columns:

- month:

  Month number, from 1 (January) to 12 (December).

- source:

  Generation source, a factor with levels Hydro, Wind and Solar.

- twh:

  Electricity generated during the month, in terawatt-hours.

## See also

[`highcharts_demo()`](https://jkunst.com/highcharter/reference/highcharts_demo.md)
