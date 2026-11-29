library(shiny)
library(highcharter)

hc_set_theme("carbon")
penguins <- subset(
  palmerpenguins::penguins,
  complete.cases(bill_length_mm, bill_depth_mm)
)
species <- as.data.frame(table(penguins$species))
names(species) <- c("species", "n")
colors <- setNames(
  hc_theme("carbon")$colors[seq_len(nrow(species))],
  species$species
)
penguin_points <- hcaes(
  x = bill_length_mm,
  y = bill_depth_mm,
  id = paste0("penguin-", seq_along(bill_length_mm))
)

ui <- fluidPage(
  theme = bslib::bs_theme(
    version = 5,
    bg = "#FFFFFF",
    fg = "#161616",
    primary = "#6929C4"
  ),
  style = "max-width: 60rem;",
  tags$main(
    p(
      "Each dot represents one penguin with recorded bill measurements.",
      "Hover or click a species to explore its bill length and depth."
    ),
    fluidRow(
      column(
        6,
        div(
          class = "mx-auto",
          style = "max-width: 24rem;",
          highchartOutput("overview", height = "295px")
        )
      ),
      column(
        6,
        div(
          class = "mx-auto",
          style = "max-width: 24rem;",
          highchartOutput("detail", height = "295px")
        )
      )
    )
  )
)

server <- function(input, output, session) {
  output$overview <- renderHighchart({
    hchart(
      species,
      "dotplot",
      hcaes(x = species, y = n, id = species),
      name = "Penguins",
      colorByPoint = TRUE,
      slotsPerBar = 6,
      itemPadding = 0.1,
      cursor = "pointer"
    ) |>
      hc_chart(inverted = TRUE, margin = c(40, 15, 55, 95)) |>
      hc_title(text = "Penguins by species") |>
      hc_colors(unname(colors)) |>
      hc_xAxis(
        title = list(text = NULL),
        labels = list(style = list(textOverflow = "none"))
      ) |>
      hc_legend(enabled = FALSE) |>
      hc_yAxis(min = 0, title = list(text = "Penguins")) |>
      hc_tooltip(distance = 28, valueDecimals = 0, valueSuffix = " penguins") |>
      hc_add_event_point(event = "mouseOver")
  })

  initial <- as.character(species$species[1])
  requested <- reactiveVal(initial)
  selected <- reactiveVal(initial)
  settled <- debounce(requested, 200)
  observeEvent(settled(), selected(settled()), ignoreInit = TRUE)
  observeEvent(
    input$overview_point_mouseOver,
    requested(input$overview_point_mouseOver$pointid)
  )
  observeEvent(input$overview_point_click, {
    group <- input$overview_point_click$pointid
    requested(group)
    selected(group)
  })

  output$detail <- renderHighchart({
    hchart(
      subset(penguins, species == initial),
      "scatter",
      penguin_points,
      id = "penguins",
      name = initial,
      color = colors[[initial]],
      marker = list(radius = 3, states = list(hover = list(radiusPlus = 0)))
    ) |>
      hc_chart(margin = c(40, 15, 55, 95)) |>
      hc_legend(enabled = FALSE) |>
      hc_title(text = initial) |>
      hc_xAxis(min = 30, max = 60, title = list(text = "Bill length (mm)")) |>
      hc_yAxis(min = 12, max = 23, title = list(text = "Bill depth (mm)"))
  })
  observeEvent(
    selected(),
    {
      group <- selected()
      highchartProxy("detail", session) |>
        hcpxy_update(
          title = list(text = group),
          series = list(list(
            id = "penguins",
            name = group,
            color = colors[[group]]
          ))
        ) |>
        hcpxy_set_data(
          "scatter",
          subset(penguins, species == group),
          penguin_points,
          id = "penguins",
          redraw = TRUE,
          animation = list(duration = 450)
        )
    },
    ignoreInit = TRUE
  )
}

shinyApp(ui, server)
