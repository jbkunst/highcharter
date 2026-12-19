#' Export chart options as JavaScript
#'
#' @param hc A \code{Highcharts object}.
#' @param filename Optional output path. A `.js` extension is appended unless the path
#'   already ends in `.js`, `.mjs` or `.cjs`.
#' @param as String to define how to save the configuration options.
#'   One of 'is', 'container', 'variable'.
#' @param name A variable used to put as name of the generated object if
#'   \code{as} is \code{'variable'} and the css/js selector if is \code{as} is
#'   container.
#' @return A single JavaScript string, returned invisibly when `filename` is `NULL`. With a path,
#'   the function writes the JavaScript to the file and returns invisible `NULL`.
#' @details If the receiving application requires JSON, use
#'   `jsonlite::validate(export_hc(hc, as = "is"))` to check the syntax of the
#'   exported options. JavaScript function callbacks make this check return
#'   `FALSE`. The check applies only to the exported text.
#'
#' @examples
#'
#' chart <- highcharts_demo()
#' jsonlite::validate(export_hc(chart)) # TRUE
#'
#' fn <- "function(){
#'   console.log('Category: ' + this.category);
#'   alert('Category: ' + this.category);
#' }"
#'
#' hc <- chart |>
#'   hc_plotOptions(
#'     series = list(
#'       cursor = "pointer",
#'       point = list(
#'         events = list(
#'           click = JS(fn)
#'         )
#'       )
#'     )
#'   )
#' hc
#'
#' js <- export_hc(hc)
#' jsonlite::validate(js) # FALSE: the click handler is a JavaScript function
#' export_hc(hc, tempfile(fileext = ".js"), as = "is")
#' export_hc(hc, tempfile(fileext = ".js"), as = "variable", name = "chartOptions")
#' export_hc(hc, tempfile(fileext = ".js"), as = "container", name = "#chart")
#'
#' @importFrom jsonlite toJSON
#' @importFrom utils head
#' @export
export_hc <- function(hc, filename = NULL, as = "is", name = NULL) {
  stopifnot(as %in% c("is", "container", "variable"))

  if (as != "is") {
    stopifnot(!is.null(name))
  }

  js <- .hc_options_js(hc$x$hc_opts, pretty = TRUE)

  if (as == "container") {
    js <- sprintf("$(function(){\n\t$('%s').highcharts(\n%s\n);\n});", name, js)
  } else if (as == "variable") {
    js <- sprintf("var %s = %s;", name, js)
  }

  if (is.null(filename)) {
    return(invisible(as.character(js)))
  }

  if (!any(endsWith(filename, c(".js", ".mjs", ".cjs")))) {
    filename <- paste0(filename, ".js")
  }

  writeLines(js, filename)
}

#' @name hc_exporting
#' @seealso [Save an SVG from R](https://jkunst.com/highcharter/articles/highcharts-api.html#save-an-svg-from-r)
#'   for scripted export with headless Chrome.
NULL

# Keep explicit JS() expressions executable while quoting ordinary R strings.
.hc_options_js <- function(options, pretty = FALSE) {
  options <- rapply(
    options,
    function(x) structure(as.character(x), class = "json"),
    classes = "JS_EVAL",
    how = "replace"
  )
  toJSON(
    options,
    pretty = pretty,
    auto_unbox = TRUE,
    json_verbatim = TRUE,
    force = TRUE,
    null = "null",
    na = "null"
  )
}
