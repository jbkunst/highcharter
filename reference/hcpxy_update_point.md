# Update options series in a higchartProxy object

Update options series in a higchartProxy object

## Usage

``` r
hcpxy_update_point(proxy, series_id = NULL, point_index = NULL, ...)
```

## Arguments

- proxy:

  A `higchartProxy` object.

- series_id:

  ID of the series containing the point.

- point_index:

  Zero-based indices of the points to update.

- ...:

  Arguments defined in
  <https://api.highcharts.com/class-reference/Highcharts.Point>. The
  arguments will be the same for each series. So if you want update data
  it is used this function sequentially for each point
