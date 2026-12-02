# server.R -- what the app does
# Kansas NCLEX Pass-Rate Explorer (DATA 824 Final Project)

shinyServer(function(input, output, session) {

  # ---- 2. Statewide trend ---------------------------------------------------
  trend_data <- reactive(benchmarks %>% filter(exam == input$trend_exam))

  output$trend_plot <- renderPlot(plot_trend(input$trend_exam, input$trend_ngn))

  output$trend_hover_text <- renderUI({
    h <- input$trend_hover
    if (is.null(h)) return(helpText("Hover over a point for its exact value."))
    pt <- nearPoints(trend_data(), h, xvar = "year", yvar = "pass_rate",
                     threshold = 15, maxpoints = 1)
    if (nrow(pt) == 0) return(helpText("Hover over a point for its exact value."))
    strong(sprintf("%s, %d: %.2f%%", pt$group, pt$year, pt$pass_rate))
  })

  output$trend_table <- renderTable({
    trend_data() %>%
      pivot_wider(names_from = group, values_from = pass_rate) %>%
      transmute(Year = as.character(year),
                `Gap (pts)` = sprintf("%+.2f", Kansas - National),
                Kansas = sprintf("%.2f%%", Kansas),
                National = sprintf("%.2f%%", National)) %>%
      select(Year, Kansas, National, `Gap (pts)`)
  }, striped = TRUE)

  # ---- 3. Program spread ----------------------------------------------------
  spread_data <- reactive({
    req(input$spread_types)
    reported %>% filter(type %in% input$spread_types)
  })

  output$spread_plot <- renderPlot(
    plot_spread(input$spread_types, input$spread_threshold, input$spread_points))

  output$spread_summary <- renderUI({
    s <- spread_data() %>%
      mutate(era = factor(if_else(year >= NGN_YEAR, "NGN era (2023-25)", "Pre-NGN (2021-22)"),
                          levels = c("Pre-NGN (2021-22)", "NGN era (2023-25)"))) %>%
      group_by(type, era) %>%
      summarise(pct = mean(pass_rate < input$spread_threshold), .groups = "drop")
    tags$ul(lapply(seq_len(nrow(s)), function(i)
      tags$li(sprintf("%s, %s: %.0f%% of program-years below %d%%",
                      s$type[i], as.character(s$era[i]), 100 * s$pct[i], input$spread_threshold))))
  })

  # ---- 4. Heat map ----------------------------------------------------------
  output$heat_plot <- renderPlot(
    plot_heat(input$heat_type, input$heat_threshold, input$heat_sort))

  # ---- 5. Compare programs --------------------------------------------------
  cmp_data <- reactive({
    req(input$cmp_programs)
    programs %>% filter(label %in% input$cmp_programs) %>%
      mutate(label = factor(label, levels = input$cmp_programs))
  })

  output$cmp_plot <- renderPlot({ req(input$cmp_programs); plot_compare(input$cmp_programs) })

  output$cmp_table <- renderDT({
    cmp_data() %>%
      mutate(value = ifelse(is.na(pass_rate), status, sprintf("%.2f", pass_rate))) %>%
      select(Program = label, year, value) %>%
      pivot_wider(names_from = year, values_from = value) %>%
      datatable(rownames = FALSE, options = list(dom = "t"))
  })

  # ---- 6. Partner scorecard -------------------------------------------------
  sc_data <- reactive({
    req(input$sc_types)
    scorecard(input$sc_threshold, input$sc_types)
  })

  output$sc_plot <- renderPlot({ req(input$sc_types); plot_scorecard(input$sc_threshold, input$sc_types) })

  sc_table <- reactive({
    sc_data() %>%
      transmute(Program = program, Type = type,
                `Pre-NGN avg (2021-22)` = round(pre_ngn, 1),
                `NGN avg (2023-25)` = round(ngn, 1),
                `Change (pts)` = round(change, 1),
                `2025 rate` = round(rate_2025, 1),
                `Lowest NGN year` = round(lowest_ngn, 1),
                Status = status)
  })

  output$sc_table <- renderDT(
    datatable(sc_table(), rownames = FALSE, filter = "top",
              options = list(pageLength = 15, order = list(list(3, "desc"))))
  )

  output$sc_download <- downloadHandler(
    filename = function() paste0("nclex_partner_scorecard_", input$sc_threshold, ".csv"),
    content  = function(file) write_csv(sc_table(), file)
  )
})
