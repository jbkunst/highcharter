# Convert an object to list with identical structure

Each row becomes one list of values, including rows with missing values.

## Usage

``` r
list_parse(data, keep_names = TRUE)
```

## Arguments

- data:

  A data frame with one row per point.

- keep_names:

  Keep column names in each row list.

## Examples

``` r
list_parse(head(cars))
#> [[1]]
#> [[1]]$speed
#> [1] 4
#> 
#> [[1]]$dist
#> [1] 2
#> 
#> 
#> [[2]]
#> [[2]]$speed
#> [1] 4
#> 
#> [[2]]$dist
#> [1] 10
#> 
#> 
#> [[3]]
#> [[3]]$speed
#> [1] 7
#> 
#> [[3]]$dist
#> [1] 4
#> 
#> 
#> [[4]]
#> [[4]]$speed
#> [1] 7
#> 
#> [[4]]$dist
#> [1] 22
#> 
#> 
#> [[5]]
#> [[5]]$speed
#> [1] 8
#> 
#> [[5]]$dist
#> [1] 16
#> 
#> 
#> [[6]]
#> [[6]]$speed
#> [1] 9
#> 
#> [[6]]$dist
#> [1] 10
#> 
#> 
list_parse(head(cars), keep_names = FALSE)
#> [[1]]
#> [[1]][[1]]
#> [1] 4
#> 
#> [[1]][[2]]
#> [1] 2
#> 
#> 
#> [[2]]
#> [[2]][[1]]
#> [1] 4
#> 
#> [[2]][[2]]
#> [1] 10
#> 
#> 
#> [[3]]
#> [[3]][[1]]
#> [1] 7
#> 
#> [[3]][[2]]
#> [1] 4
#> 
#> 
#> [[4]]
#> [[4]][[1]]
#> [1] 7
#> 
#> [[4]][[2]]
#> [1] 22
#> 
#> 
#> [[5]]
#> [[5]][[1]]
#> [1] 8
#> 
#> [[5]][[2]]
#> [1] 16
#> 
#> 
#> [[6]]
#> [[6]][[1]]
#> [1] 9
#> 
#> [[6]][[2]]
#> [1] 10
#> 
#> 
```
