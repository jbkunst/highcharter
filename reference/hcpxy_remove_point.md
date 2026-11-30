# Remove point to a series of a higchartProxy object

Remove point to a series of a higchartProxy object

## Usage

``` r
hcpxy_remove_point(proxy, series_id = NULL, point_index = NULL, redraw = TRUE)
```

## Arguments

- proxy:

  A `higchartProxy` object.

- series_id:

  ID of the series containing the point.

- point_index:

  Zero-based index of the point to remove.

- redraw:

  Whether to redraw the chart after the point is added. When adding more
  than one point, it is highly recommended that the redraw option be set
  to false, and instead Highcharts.Chart#redraw is explicitly called
  after the adding of points is finished. Otherwise, the chart will
  redraw after adding each point.
